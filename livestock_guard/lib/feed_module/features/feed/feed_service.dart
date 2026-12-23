import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/strings.dart';
import 'feed_constants.dart';
import 'feed_item.dart';

class NotEnoughStock implements Exception {}

typedef _Col = CollectionReference<Map<String, dynamic>>;
typedef _Query = Query<Map<String, dynamic>>;

/// Everything that talks to Firestore. Screens read from FeedStore.
///
/// Every save is on the screen at once: Firestore keeps it on the device and
/// sends it in the background. A save returns false when an older one has been
/// waiting for a while, which means that there is no internet.
class FeedService {
  FeedService._();
  static final FeedService instance = FeedService._();

  /// Empty until FeedModule.init(farmId: ...) has been called.
  String farmId = '';

  FirebaseFirestore get _db => FirebaseFirestore.instance;
  _Col get _items => _db.collection('feedItems');
  _Col get _purchases => _db.collection('feedPurchases');
  _Col get _usage => _db.collection('feedUsage');
  _Col get _herd => _db.collection('feedHerd');

  _Query _mine(_Col c) => c.where('farmId', isEqualTo: farmId);

  Stream<List<FeedItem>> watchFeed() => _mine(_items).snapshots().map((s) => s.docs.map(FeedItem.fromDoc).toList());
  Stream<List<FeedEntry>> watchPurchases() =>
      _mine(_purchases).snapshots().map((s) => s.docs.map((d) => FeedEntry.fromDoc(d, true)).toList());
  Stream<List<FeedEntry>> watchUsage() =>
      _mine(_usage).snapshots().map((s) => s.docs.map((d) => FeedEntry.fromDoc(d, false)).toList());
  Stream<List<HerdGroup>> watchHerd() => _mine(_herd).snapshots().map((s) => s.docs.map(HerdGroup.fromDoc).toList());

  /// Called when the server refuses a save after the page has moved on.
  /// Firestore then puts the old value back by itself.
  void Function(Object error)? onLateError;

  int _waiting = 0;
  DateTime? _waitingSince;

  /// Waits only a moment for the server, so a button never feels stuck.
  Future<bool> _commit(WriteBatch batch) async {
    final since = _waitingSince;
    final offline = since != null && DateTime.now().difference(since) > const Duration(seconds: 6);
    if (_waiting++ == 0) _waitingSince = DateTime.now();
    var movedOn = false;
    final sent = batch.commit().then<void>((_) {}, onError: (Object e) {
      if (!movedOn) throw e;
      onLateError?.call(e);
    }).whenComplete(() {
      if (--_waiting == 0) _waitingSince = null;
    });
    try {
      await sent.timeout(const Duration(milliseconds: 300));
      return true;
    } on TimeoutException {
      movedOn = true;
      return !offline;
    }
  }

  Timestamp _at(DateTime d) => Timestamp.fromDate(d);

  // ---------- Feeds ----------

  /// Adds a feed, or updates it when [id] is given.
  Future<bool> saveFeed({
    String? id,
    required String name,
    required String unit,
    required String kind,
    required double kgPerUnit,
    required double dailyUse,
    required int warnDays,
    required double stock,
  }) {
    final data = <String, dynamic>{
      'farmId': farmId,
      'name': name.trim(),
      'unit': unit,
      'kind': kind,
      'kgPerUnit': kgPerUnit,
      'dailyUse': dailyUse,
      'warnDays': warnDays,
      'lowStockLimit': dailyUse * warnDays, // team rule: low when stock <= limit
      'currentStock': stock,
      'stockDate': _at(DateTime.now()),
      'checkedDate': _at(DateTime.now()),
    };
    final batch = _db.batch();
    if (id == null) {
      batch.set(_items.doc(), data);
    } else {
      batch.update(_items.doc(id), data);
    }
    return _commit(batch);
  }

  /// Step 2 of the start: need, stock and alert days of all feeds together.
  Future<bool> saveSetup(List<FeedItem> items) {
    final batch = _db.batch();
    for (final f in items) {
      final data = <String, dynamic>{
        'farmId': farmId,
        'name': f.name,
        'unit': f.unit,
        'kind': f.kind,
        'kgPerUnit': f.kgPerUnit,
        'currentStock': f.currentStock,
        'dailyUse': f.dailyUse,
        'warnDays': f.warnDays,
        'lowStockLimit': f.dailyUse * f.warnDays,
        'stockDate': _at(DateTime.now()),
        'checkedDate': _at(DateTime.now()),
      };
      if (f.id.isEmpty) {
        batch.set(_items.doc(), data);
      } else {
        batch.update(_items.doc(f.id), data);
      }
    }
    return _commit(batch);
  }

  Future<bool> deleteFeed(String id) => _commit(_db.batch()..delete(_items.doc(id)));

  /// Weekly question, answer "yes".
  Future<bool> stockIsRight(String id) =>
      _commit(_db.batch()..update(_items.doc(id), {'checkedDate': _at(DateTime.now())}));

  /// Weekly question, answer "no": the farmer writes the real stock.
  Future<bool> setStock(String id, double stock) {
    final now = _at(DateTime.now());
    return _commit(_db.batch()..update(_items.doc(id), {'currentStock': stock, 'stockDate': now, 'checkedDate': now}));
  }

  Future<bool> setWarnDays(FeedItem f, int days) =>
      _commit(_db.batch()..update(_items.doc(f.id), {'warnDays': days, 'lowStockLimit': f.dailyUse * days}));

  /// New daily amounts for the whole farm. Feed id -> kg per day.
  Future<bool> setDaily(List<FeedItem> feeds, Map<String, double> kgPerDay) {
    final batch = _db.batch();
    final now = DateTime.now();
    for (final f in feeds) {
      final kg = kgPerDay[f.id];
      if (kg == null) continue;
      final daily = kg / f.kgPerUnit;
      batch.update(_items.doc(f.id), {
        'dailyUse': daily,
        'lowStockLimit': daily * f.warnDays,
        'currentStock': f.stockNow(now), // past days still count the old amount
        'stockDate': _at(now),
      });
      f.eatenDays(now).forEach((e) => batch.set(_usageOf(f.id, e.day), _usageData(f.id, e.quantity, e.day)));
    }
    return _commit(batch);
  }

  // ---------- Stock that goes down by itself ----------

  /// One record per feed per day, so two phones can never write a day twice.
  DocumentReference<Map<String, dynamic>> _usageOf(String feedId, DateTime d) =>
      _usage.doc('${feedId}_${d.year}-${d.month}-${d.day}');

  Map<String, dynamic> _usageData(String feedId, double q, DateTime d) =>
      {'farmId': farmId, 'feedItemId': feedId, 'quantity': q, 'date': _at(d)};

  /// Writes the finished days to Firestore. It reads the newest stock first,
  /// so it is safe when several phones are open. Offline it does nothing: the
  /// screen already shows the right stock and this is tried again later.
  Future<void> settle(String feedId) => _db.runTransaction<void>((t) async {
        final ref = _items.doc(feedId);
        final snap = await t.get(ref);
        if (!snap.exists) return;
        final f = FeedItem.fromDoc(snap);
        final now = DateTime.now();
        if (f.dailyUse <= 0) return;
        if (f.stockDate == null) {
          t.update(ref, {'stockDate': _at(now)}); // old record: start counting today
          return;
        }
        if (f.daysPassed(now) <= 0) return;
        t.update(ref, {'currentStock': f.stockNow(now), 'stockDate': _at(now)});
        for (final e in f.eatenDays(now)) {
          t.set(_usageOf(feedId, e.day), _usageData(feedId, e.quantity, e.day));
        }
      });

  // ---------- Buy ----------

  /// Saves the purchase and moves currentStock in ONE batch, so the two always
  /// agree. increment() also works offline and with two phones at once.
  /// [bought] units of [kgOfOne] kg each, for example 5 bags of 40 kg. The
  /// stock keeps its own unit, so 5 bags of 40 kg add 4 bags of 50 kg.
  Future<bool> buy(FeedItem f, double bought, {required double kgOfOne, double priceOfOne = 0}) {
    final quantity = bought * kgOfOne / f.kgPerUnit;
    final now = DateTime.now();
    final eaten = f.currentStock - f.stockNow(now);
    final batch = _db.batch()
      ..update(_items.doc(f.id), {'currentStock': FieldValue.increment(quantity - eaten), 'stockDate': _at(now)})
      ..set(_purchases.doc(), {
        'farmId': farmId,
        'feedItemId': f.id,
        'quantity': quantity,
        'date': _at(now),
        'boughtQty': bought,
        'boughtKg': kgOfOne,
        'boughtUnit': f.unit,
        if (priceOfOne > 0) 'pricePerUnit': priceOfOne * bought / quantity,
      });
    f.eatenDays(now).forEach((e) => batch.set(_usageOf(f.id, e.day), _usageData(f.id, e.quantity, e.day)));
    return _commit(batch);
  }

  /// Removes a wrong record and puts the stock back.
  Future<bool> undoEntry(FeedItem f, FeedEntry e) {
    final q = e.amountIn(f);
    if (e.isPurchase && f.currentStock + 0.0001 < q) throw NotEnoughStock();
    final batch = _db.batch()
      ..delete((e.isPurchase ? _purchases : _usage).doc(e.id))
      ..update(_items.doc(f.id), {'currentStock': FieldValue.increment(e.isPurchase ? -q : q)});
    return _commit(batch);
  }

  // ---------- Animals ----------

  Future<bool> saveHerd(HerdGroup g) =>
      _commit(_db.batch()..set(g.id.isEmpty ? _herd.doc() : _herd.doc(g.id), g.toMap(farmId)));

  Future<bool> deleteHerd(String id) => _commit(_db.batch()..delete(_herd.doc(id)));

  // ---------- Sample data for a demo ----------

  Future<bool> addSample() {
    final batch = _db.batch();
    final now = DateTime.now();
    void add(_Col c, Map<String, dynamic> m, [String? id]) =>
        batch.set(id == null ? c.doc() : c.doc(id), {'farmId': farmId, 'demo': true, ...m});

    // key, unit, kg per unit, kg per day, days of stock, price per unit
    const feeds = [
      ('green_fodder', 'mann', 40.0, 284.0, 5, 480.0),
      ('wanda', 'bag', 50.0, 28.0, 14, 5000.0),
      ('wheat_straw', 'mann', 40.0, 21.0, 20, 800.0),
      ('cotton_cake', 'bag', 50.0, 4.5, 12, 5200.0),
    ];
    for (final (key, unit, kgPer, dailyKg, days, price) in feeds) {
      final ref = _items.doc();
      final daily = dailyKg / kgPer;
      add(_items, {
        'name': S.t(key), 'unit': unit, 'kind': key, 'kgPerUnit': kgPer,
        'currentStock': daily * days, 'dailyUse': daily,
        'warnDays': kDefaultWarnDays, 'lowStockLimit': daily * kDefaultWarnDays, 'stockDate': _at(now),
        if (key != 'wanda') 'checkedDate': _at(now), // so the demo shows the weekly question
      }, ref.id);
      add(_purchases, {
        'feedItemId': ref.id, 'quantity': (daily * 15).ceilToDouble(),
        'boughtQty': (daily * 15).ceilToDouble(), 'boughtKg': kgPer, 'boughtUnit': unit,
        'pricePerUnit': price, 'date': _at(now),
      });
      for (var i = 1; i <= 6; i++) {
        add(_usage, {
          'feedItemId': ref.id, 'quantity': daily, 'date': _at(DateTime(now.year, now.month, now.day - i, 7)),
        });
      }
    }
    add(_herd, {'type': 'sahiwal', 'count': 5, 'milkLitres': 10});
    add(_herd, {'type': 'nili_ravi', 'count': 2, 'milkLitres': 10});
    add(_herd, {'type': 'goat', 'count': 10, 'milkLitres': 0});
    return _commit(batch);
  }

  /// Removes only the records that addSample created.
  Future<bool> removeSample() async {
    final batch = _db.batch();
    final feedIds = <String>{};
    for (final c in [_items, _herd]) {
      final s = await _mine(c).where('demo', isEqualTo: true).get();
      for (final d in s.docs) {
        if (c.path == _items.path) feedIds.add(d.id);
        batch.delete(d.reference);
      }
    }
    // Records of the demo feeds, also the ones the app added day by day.
    for (final c in [_purchases, _usage]) {
      final s = await _mine(c).get();
      for (final d in s.docs) {
        if (d.data()['demo'] == true || feedIds.contains(d.data()['feedItemId'])) batch.delete(d.reference);
      }
    }
    return _commit(batch);
  }
}
