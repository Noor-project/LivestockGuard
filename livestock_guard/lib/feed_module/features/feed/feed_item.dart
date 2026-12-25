import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/strings.dart';
import 'feed_constants.dart';

typedef _Doc = DocumentSnapshot<Map<String, dynamic>>;

double _d(Object? v) => v is num ? v.toDouble() : 0;
int _i(Object? v) => v is num ? v.toInt() : 0;
String _s(Object? v) => v is String ? v : '';

/// Collection: feedItems
class FeedItem {
  final String id;

  /// The name as it was saved. Screens use [name].
  final String savedName;
  final String unit;
  final double currentStock;

  // Extra fields (old records work without them).
  final double dailyUse; // in the feed's own unit, whole farm
  final int warnDays; // alert when this many days are left
  final String kind; // key from kFeedCatalog, or ''
  final double kgPerUnit;

  /// The day [currentStock] belongs to.
  final DateTime? stockDate;

  /// Last time the farmer looked at the real stock.
  final DateTime? checkedDate;

  const FeedItem({
    required this.id,
    required String name,
    required this.unit,
    required this.currentStock,
    this.dailyUse = 0,
    this.warnDays = kDefaultWarnDays,
    this.kind = '',
    this.kgPerUnit = 1,
    this.stockDate,
    this.checkedDate,
  }) : savedName = name;

  /// Ready-made feeds are shown in the chosen language, whatever language they
  /// were saved in. A name the farmer wrote himself never changes.
  String get name => S.all(kind).contains(savedName) ? S.t(kind) : savedName;

  FeedKind? get feedKind => feedKindOf(kind);
  double get dailyKg => dailyUse * kgPerUnit;

  /// Days that have ended since the stock was last brought up to date.
  int daysPassed(DateTime now) {
    if (stockDate == null || dailyUse <= 0) return 0;
    final n = daysBetween(stockDate!, now);
    return n > 0 ? n : 0;
  }

  /// The stock goes down by itself: one daily amount for every day that has
  /// ended. The farmer does not have to press anything.
  double stockNow(DateTime now) {
    final s = currentStock - daysPassed(now) * dailyUse;
    return s > 0 ? s : 0;
  }

  /// What was eaten on each of those days, for the record.
  List<({DateTime day, double quantity})> eatenDays(DateTime now) {
    final out = <({DateTime day, double quantity})>[];
    final start = stockDate;
    if (start == null) return out;
    var left = currentStock > 0 ? currentStock : 0.0;
    for (var i = 0; i < daysPassed(now) && left > 0; i++) {
      final q = left < dailyUse ? left : dailyUse;
      left -= q;
      out.add((day: DateTime(start.year, start.month, start.day + i, 12), quantity: q));
    }
    return out;
  }

  /// Whole days the stock will last. Null if the daily amount is not set.
  /// The small number keeps 4.9999999 days from showing as 4.
  int? daysLeft(DateTime now) => dailyUse > 0 ? (stockNow(now) / dailyUse + 0.0001).floor() : null;

  /// Time for the weekly "is this right?" question.
  bool needsCheck(DateTime now) =>
      dailyUse > 0 &&
      stockNow(now) > 0 &&
      (checkedDate == null || daysBetween(checkedDate!, now) >= kCheckEveryDays);

  bool isLow(DateTime now) {
    final d = daysLeft(now);
    return d == null ? currentStock <= 0 : d <= warnDays;
  }

  /// Stock and days after buying [q] units of [kgOfOne] kg each.
  ({double stock, int? days}) afterBuying(double q, double kgOfOne, DateTime now) {
    final stock = stockNow(now) + q * kgOfOne / kgPerUnit;
    return (stock: stock, days: dailyUse > 0 ? (stock / dailyUse + 0.0001).floor() : null);
  }

  /// Suggestion only: how much lasts kTargetDays. [kgOfOne] is for bags that
  /// weigh something else than the ones in stock.
  double buyAmount(DateTime now, {double? kgOfOne}) {
    final need = (dailyUse * kTargetDays - stockNow(now)) * kgPerUnit / (kgOfOne ?? kgPerUnit);
    if (need <= 0.0001) return 0;
    return unit == 'ton' ? (need * 10 - 0.001).ceilToDouble() / 10 : (need - 0.001).ceilToDouble();
  }

  factory FeedItem.fromDoc(_Doc d) {
    final m = d.data() ?? const <String, dynamic>{};
    final unit = _s(m['unit']).isEmpty ? 'kg' : _s(m['unit']);
    final kgPer = _d(m['kgPerUnit']);
    final kind = _s(m['kind']);
    final daily = _d(m['dailyUse']);
    final limit = _d(m['lowStockLimit']);
    var warn = _i(m['warnDays']);
    if (warn <= 0) warn = daily > 0 && limit > 0 ? (limit / daily).round() : kDefaultWarnDays;
    final date = m['stockDate'];
    final checked = m['checkedDate'];
    return FeedItem(
      id: d.id,
      name: _s(m['name']),
      unit: unit,
      currentStock: _d(m['currentStock']),
      dailyUse: daily,
      warnDays: warn.clamp(kMinWarnDays, kMaxWarnDays).toInt(),
      kind: kind.isNotEmpty ? kind : guessKind(_s(m['name'])),
      kgPerUnit: kgPer > 0 ? kgPer : (kKgPerUnit[unit] ?? 1),
      stockDate: date is Timestamp ? date.toDate() : null,
      checkedDate: checked is Timestamp ? checked.toDate() : null,
    );
  }

  /// Old records have no "kind": find it from the name.
  static String guessKind(String name) {
    final n = name.trim().toLowerCase();
    if (n.isEmpty) return '';
    for (final k in kFeedCatalog) {
      if (S.all(k.key).any((t) => t.toLowerCase() == n || t.toLowerCase().contains('($n)'))) return k.key;
    }
    return '';
  }
}

/// Collections: feedPurchases and feedUsage
class FeedEntry {
  final String id;
  final String feedItemId;
  final double quantity;
  final DateTime date;
  final bool isPurchase;
  final double pricePerUnit; // purchases only, 0 = not written

  // What the farmer wrote: "5 bags of 40 kg". Empty in old records.
  final double boughtQty;
  final double boughtKg;
  final String boughtUnit;
  const FeedEntry({
    required this.id,
    required this.feedItemId,
    required this.quantity,
    required this.date,
    required this.isPurchase,
    this.pricePerUnit = 0,
    this.boughtQty = 0,
    this.boughtKg = 0,
    this.boughtUnit = '',
  });

  /// The amount in the unit the feed has today, also if the farmer has
  /// changed the bag weight since then.
  double amountIn(FeedItem f) => boughtQty > 0 && boughtKg > 0 ? boughtQty * boughtKg / f.kgPerUnit : quantity;


  double get cost => quantity * pricePerUnit;

  factory FeedEntry.fromDoc(_Doc d, bool purchase) {
    final m = d.data() ?? const <String, dynamic>{};
    final ts = m['date'];
    return FeedEntry(
      id: d.id,
      feedItemId: _s(m['feedItemId']),
      quantity: _d(m['quantity']),
      date: ts is Timestamp ? ts.toDate() : DateTime.now(),
      isPurchase: purchase,
      pricePerUnit: _d(m['pricePerUnit']),
      boughtQty: _d(m['boughtQty']),
      boughtKg: _d(m['boughtKg']),
      boughtUnit: _s(m['boughtUnit']),
    );
  }
}

/// Collection: feedHerd. One row such as "5 Sahiwal cows, 10 litres each".
class HerdGroup {
  final String id;
  final String type;
  final int count;
  final double milkLitres; // one animal, per day
  const HerdGroup({this.id = '', required this.type, required this.count, this.milkLitres = 0});

  factory HerdGroup.fromDoc(_Doc d) {
    final m = d.data() ?? const <String, dynamic>{};
    return HerdGroup(id: d.id, type: _s(m['type']), count: _i(m['count']), milkLitres: _d(m['milkLitres']));
  }

  Map<String, dynamic> toMap(String farmId) => {'farmId': farmId, 'type': type, 'count': count, 'milkLitres': milkLitres};
}
