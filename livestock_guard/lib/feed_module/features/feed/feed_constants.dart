/// Change this to the real farmId after login exists.
const String kTestFarmId = 'test-farm';

/// Units a farmer can pick. (No litre, on purpose.)
const List<String> kUnits = ['kg', 'mann', 'bag', 'bale', 'ton'];

/// Weight of one unit in kg (bag and bale can be changed by the farmer).
const Map<String, double> kKgPerUnit = {'kg': 1, 'mann': 40, 'bag': 50, 'bale': 20, 'ton': 1000};

/// The alert comes when this many days of feed are left. Set here once, for
/// every feed of every farm.
const int kDefaultWarnDays = 5;

/// The phone alert comes every day at this hour until the feed is bought.
const int kAlertHour = 9;

/// The app asks once in this many days if the stock is right.
const int kCheckEveryDays = 7;

/// Suggestion: buy enough to last this many days.
const int kTargetDays = 15;

/// Facts about one feed. General estimates.
class FeedKind {
  final String key;
  final double dry; // dry part of the feed (green fodder is about 80% water)
  final bool rough; // fodder, silage and straw; the stomach needs these
  const FeedKind(this.key, this.dry, {this.rough = false});
}

const List<FeedKind> kFeedCatalog = [
  FeedKind('green_fodder', 0.20, rough: true),
  FeedKind('wanda', 0.90),
  FeedKind('wheat_straw', 0.90, rough: true),
  FeedKind('cotton_cake', 0.92),
  FeedKind('maize', 0.88),
  FeedKind('silage', 0.35, rough: true),
];

FeedKind? feedKindOf(String key) {
  for (final k in kFeedCatalog) {
    if (k.key == key) return k;
  }
  return null;
}

/// Reads what a farmer typed: "1,000", "2.5" and Urdu digits all work.
double parseNum(String text) {
  const urdu = '۰۱۲۳۴۵۶۷۸۹';
  const arabic = '٠١٢٣٤٥٦٧٨٩';
  var t = text.trim().replaceAll(',', '').replaceAll('٫', '.');
  for (var i = 0; i < 10; i++) {
    t = t.replaceAll(urdu[i], '$i').replaceAll(arabic[i], '$i');
  }
  final v = double.tryParse(t) ?? 0;
  return v.isFinite && v > 0 ? v : 0;
}

/// 2.5 -> "2.5", 39.2 -> "39", 1210 -> "1210"
String fmtNum(num v) {
  final d = v.toDouble();
  if (d.abs() >= 10) return d.round().toString();
  final t = d.toStringAsFixed(1);
  return t.endsWith('.0') ? t.substring(0, t.length - 2) : t;
}

DateTime dayOf(DateTime d) => DateTime(d.year, d.month, d.day);
bool sameDay(DateTime a, DateTime b) => dayOf(a) == dayOf(b);

/// Calendar days from [a] to [b]; safe when the clock changes.
int daysBetween(DateTime a, DateTime b) =>
    DateTime.utc(b.year, b.month, b.day).difference(DateTime.utc(a.year, a.month, a.day)).inDays;
