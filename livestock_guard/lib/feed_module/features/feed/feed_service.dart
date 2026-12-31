import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'farm_animals.dart';
import 'feed_item.dart';
import 'feed_needs.dart';
import 'feed_store.dart';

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

  /// The farm of the person who is logged in, asked from the server. Null: he
  /// has none yet. Throws without internet, so "no farm" is never a guess.
  Future<String?> findFarm() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) throw StateError('not logged in');
    const server = GetOptions(source: Source.server);
    final farms = await _db.collection('farms').where('ownerId', isEqualTo: uid).limit(1).get(server);
    return farms.docs.isEmpty ? null : farms.docs.first.id;
  }

  FirebaseFirestore get _db => FirebaseFirestore.instance;
  _Col get _items => _db.collection('feedItems');
  _Col get _purchases => _db.collection('feedPurchases');
  _Col get _usage => _db.collection('feedUsage');
  _Col get _herd => _db.collection('feedHerd');

  _Query _mine(_Col c) => c.where('farmId', isEqualTo: farmId);

  /// [sure] is false while a list comes only from this device: it can then be
  /// empty or old although the farm has more.
  Stream<({List<FeedItem> list, bool sure})> watchFeed() => _mine(_items)
      .snapshots(includeMetadataChanges: true)
      .map((s) => (list: s.docs.map(FeedItem.fromDoc).toList(), sure: !s.metadata.isFromCache));
  Stream<List<FeedEntry>> watchPurchases() =>
      _mine(_purchases).snapshots().map((s) => s.docs.map((d) => FeedEntry.fromDoc(d, true)).toList());
  Stream<List<FeedEntry>> watchUsage() =>
      _mine(_usage).snapshots().map((s) => s.docs.map((d) => FeedEntry.fromDoc(d, false)).toList());
  Stream<({List<MilkInfo> list, bool sure})> watchMilk() => _mine(_herd)
      .snapshots(includeMetadataChanges: true)
      .map((s) => (list: s.docs.map((d) => MilkInfo.fromMap(d.id, d.data())).toList(), sure: !s.metadata.isFromCache));

  /// The animals of the Animals page. This module never writes them.
  Stream<({List<FarmAnimal> list, bool sure})> watchAnimals() => _mine(_db.collection('animals'))
      .snapshots(includeMetadataChanges: true)
      .map((s) => (list: s.docs.map((d) => FarmAnimal.fromMap(d.data(), id: d.id)).toList(), sure: !s.metadata.isFromCache));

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
    required double bagKg,
    required double dailyUse,
    required double stock,
    bool fromField = false,
    double? needKg, // see FeedItem.needKg
    String like = '', // see FeedItem.like
    DateTime? addedOn, // null: the stock was not changed
  }) {
    final data = <String, dynamic>{
      'farmId': farmId,
      'name': name.trim(),
      'unit': unit,
      'kind': kind,
      'kgPerUnit': kgPerUnit,
      'bagKg': bagKg,
      'dailyUse': dailyUse,
      'warnDays': FeedStore.instance.warnDays,
      'lowStockLimit': dailyUse * FeedStore.instance.warnDays, // team rule: low when stock <= limit
      'currentStock': stock,
      'fromField': fromField,
      'stockDate': _at(DateTime.now()),
      'checkedDate': _at(DateTime.now()),
      'needKg': ?needKg,
      'like': like,
      if (addedOn != null) 'addedDate': _at(addedOn),
    };
    final batch = _db.batch();
    if (id == null) {
      batch.set(_items.doc(), data);
    } else {
      batch.update(_items.doc(id), data);
    }
    return _commit(batch);
  }

  /// Step 2 of the start: need and stock of all feeds together.
  Future<bool> saveSetup(List<FeedItem> items) {
    final batch = _db.batch();
    for (final f in items) {
      final data = <String, dynamic>{
        'farmId': farmId,
        'name': f.name,
        'unit': f.unit,
        'kind': f.kind,
        'kgPerUnit': f.kgPerUnit,
        'bagKg': f.bagKg,
        'currentStock': f.currentStock,
        'fromField': f.fromField,
        'dailyUse': f.dailyUse,
        'needKg': f.dailyKg, // worked out from the animals a moment ago
        'warnDays': f.warnDays,
        'lowStockLimit': f.dailyUse * f.warnDays,
        'stockDate': _at(DateTime.now()),
        'checkedDate': _at(DateTime.now()),
        if (f.addedDate != null) 'addedDate': _at(f.addedDate!),
      };
      if (f.id.isEmpty) {
        batch.set(_items.doc(), data);
      } else {
        batch.update(_items.doc(f.id), data);
      }
    }
    return _commit(batch);
  }

  /// Makes one feed of [same]: the stock and the daily amounts are added up, and
  /// the records move along. The one with the most stock stays. It asks the
  /// server for the records, so without internet nothing is changed.
  Future<bool> joinFeeds(List<FeedItem> same) async {
    final now = DateTime.now();
    double kgOf(FeedItem f) => f.stockNow(now) * f.kgPerUnit;
    final sorted = [...same]..sort((a, b) => kgOf(b).compareTo(kgOf(a)));
    final keep = sorted.first;
    final batch = _db.batch();
    for (final f in sorted) {
      final rate = f.kgPerUnit / keep.kgPerUnit; // the units of [f] in those of [keep]
      for (final e in f.eatenDays(now)) {
        batch.set(_usageOf(f.id, e.day), _usageData(keep.id, e.quantity * rate, e.day));
      }
      if (f.id == keep.id) continue;
      for (final col in [_purchases, _usage]) {
        final docs = await _mine(col).where('feedItemId', isEqualTo: f.id).get(const GetOptions(source: Source.server));
        for (final d in docs.docs) {
          final m = d.data();
          final quantity = m['quantity'], price = m['pricePerUnit'];
          batch.update(d.reference, {
            'feedItemId': keep.id,
            if (quantity is num) 'quantity': quantity * rate,
            if (price is num) 'pricePerUnit': price / rate,
          });
        }
      }
      batch.delete(_items.doc(f.id));
    }
    final daily = same.fold<double>(0, (total, f) => total + f.dailyKg) / keep.kgPerUnit;
    final added = [for (final f in same) ?f.addedDate]..sort();
    batch.update(_items.doc(keep.id), {
      'currentStock': same.fold<double>(0, (total, f) => total + kgOf(f)) / keep.kgPerUnit,
      'dailyUse': daily,
      'needKg': same.fold<double>(0, (total, f) => total + (f.needKg ?? f.dailyKg)),
      'lowStockLimit': daily * keep.warnDays,
      'stockDate': _at(now),
      'fromField': same.every((f) => f.fromField),
      if (added.isNotEmpty) 'addedDate': _at(added.last),
    });
    return _commit(batch);
  }

  Future<bool> deleteFeed(String id) => _commit(_db.batch()..delete(_items.doc(id)));

  /// The alert comes this many days before a feed is finished. For all feeds.
  Future<bool> setWarnDays(List<FeedItem> feeds, int days) {
    final batch = _db.batch();
    for (final f in feeds) {
      batch.update(_items.doc(f.id), {'warnDays': days, 'lowStockLimit': f.dailyUse * days});
    }
    return _commit(batch);
  }

  /// Weekly question, answer "yes".
  Future<bool> stockIsRight(String id) =>
      _commit(_db.batch()..update(_items.doc(id), {'checkedDate': _at(DateTime.now())}));

  /// Weekly question, answer "no": the farmer writes the real stock. [stock] is
  /// in units of the feed's own kgPerUnit.
  Future<bool> setStock(String id, double stock) {
    final now = _at(DateTime.now());
    return _commit(_db.batch()..update(_items.doc(id), {'currentStock': stock, 'stockDate': now, 'checkedDate': now}));
  }

  /// Fodder from the own field has no stock; what was written is removed.
  Future<bool> setFromField(FeedItem f, bool on) {
    final now = DateTime.now();
    final batch = _db.batch()
      ..update(_items.doc(f.id), {
        'fromField': on,
        'currentStock': 0,
        'stockDate': _at(now),
        'checkedDate': _at(now),
      });
    f.eatenDays(now).forEach((e) => batch.set(_usageOf(f.id, e.day), _usageData(f.id, e.quantity, e.day)));
    return _commit(batch);
  }

  /// New daily amounts for the whole farm. Feed id -> kg per day.
  Future<bool> setDaily(List<FeedItem> feeds, Map<String, double> kgPerDay) {
    final batch = _db.batch();
    final now = DateTime.now();
    final need = FeedStore.instance.needKg;
    for (final f in feeds) {
      final kg = kgPerDay[f.id];
      if (kg == null) continue;
      final daily = kg / f.kgPerUnit;
      batch.update(_items.doc(f.id), {
        'dailyUse': daily,
        'needKg': ?need[f.id],
        'lowStockLimit': daily * f.warnDays,
        'currentStock': f.stockNow(now), // past days still count the old amount
        'stockDate': _at(now),
      });
      f.eatenDays(now).forEach((e) => batch.set(_usageOf(f.id, e.day), _usageData(f.id, e.quantity, e.day)));
    }
    return _commit(batch);
  }

  /// The animals need [needKg] of this feed now: the daily amount follows. It
  /// reads the newest record first, so several phones never do it twice. The
  /// days before today still count the old amount.
  Future<void> follow(String feedId, double needKg) => _db.runTransaction<void>((t) async {
        final ref = _items.doc(feedId);
        final snap = await t.get(ref);
        if (!snap.exists) return;
        final f = FeedItem.fromDoc(snap);
        final before = f.needKg;
        if (before != null && (before - needKg).abs() < 0.05) return;
        final now = DateTime.now();
        final daily = followNeed(f.dailyKg, before, needKg) / f.kgPerUnit;
        t.update(ref, {
          'dailyUse': daily,
          'needKg': needKg,
          'lowStockLimit': daily * f.warnDays,
          'currentStock': f.stockNow(now),
          'stockDate': _at(now),
        });
        for (final e in f.eatenDays(now)) {
          t.set(_usageOf(feedId, e.day), _usageData(feedId, e.quantity, e.day));
        }
      });

  // ---------- Stock that goes down by itself ----------

  /// One record per feed per day, so two phones can never write a day twice.
  DocumentReference<Map<String, dynamic>> _usageOf(String feedId, DateTime d) =>
      _usage.doc('${feedId}_${d.year}-${d.month}-${d.day}');

  Map<String, dynamic> _usageData(String feedId, double q, DateTime d) =>
      {'farmId': farmId, 'feedItemId': feedId, 'quantity': q, 'date': _at(d)};

  /// Writes the finished days to Firestore. It reads the newest stock first,
  /// so it is safe when several phones are open. Offline it does nothing: the
  /// screen already shows the right stock and this is tried again later.
  /// With [eaten] false the days pass, but nothing is taken from the stock.
  Future<void> settle(String feedId, {bool eaten = true}) => _db.runTransaction<void>((t) async {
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
        if (!eaten) {
          t.update(ref, {'stockDate': _at(now)});
          return;
        }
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
  /// [unit] is what he bought it in; it can be another one than that of the stock.
  Future<bool> buy(FeedItem f, double bought, {required String unit, required double kgOfOne, double priceOfOne = 0, DateTime? date, String? id}) {
    final quantity = bought * kgOfOne / f.kgPerUnit;
    final now = DateTime.now();
    final eaten = f.currentStock - f.stockNow(now);
    final batch = _db.batch()
      ..update(_items.doc(f.id), {
        'currentStock': FieldValue.increment(quantity - eaten),
        'stockDate': _at(now),
        if (unit == f.unit) 'bagKg': kgOfOne,
      })
      ..set(_purchases.doc(id), {
        'farmId': farmId,
        'feedItemId': f.id,
        'quantity': quantity,
        'date': _at(date ?? now),
        'boughtQty': bought,
        'boughtKg': kgOfOne,
        'boughtUnit': unit,
        if (priceOfOne > 0) 'pricePerUnit': priceOfOne * bought / quantity,
      });
    f.eatenDays(now).forEach((e) => batch.set(_usageOf(f.id, e.day), _usageData(f.id, e.quantity, e.day)));
    return _commit(batch);
  }

  /// A name for the next purchase, so that it can be taken back.
  String newPurchaseId() => _purchases.doc().id;

  /// Takes back a purchase that was saved a moment ago.
  /// [f] is the feed as it was before, also its bag weight.
  Future<bool> undoPurchase(String id, FeedItem f, double bought, {required double kgOfOne}) => _commit(_db.batch()
    ..delete(_purchases.doc(id))
    ..update(_items.doc(f.id), {
      'currentStock': FieldValue.increment(-bought * kgOfOne / f.kgPerUnit),
      'bagKg': f.bagKg,
    }));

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

  /// How much milk one animal gives per day; 0 = none. One record per animal.
  /// The old record of the whole kind goes when all its animals are told.
  Future<bool> saveMilk(FarmAnimal animal, String type, double litres) {
    final store = FeedStore.instance;
    final now = DateTime.now();
    final batch = _db.batch()
      ..set(_herd.doc('${farmId}_${animal.id}'), {
        'farmId': farmId,
        'animalId': animal.id,
        'type': type,
        'milking': litres > 0 ? 1 : 0,
        'milkLitres': litres,
      });
    final allTold = store.animals
        .where((a) => a.canGiveMilk(now) && a.feedKind(now) == type && a.id != animal.id)
        .every((a) => MilkInfo.ofAnimal(a, store.milk) != null);
    if (allTold && store.animalsSure) {
      for (final m in store.milk) {
        if (m.animalId.isEmpty && m.type == type) batch.delete(_herd.doc(m.id));
      }
    }
    return _commit(batch);
  }
}
