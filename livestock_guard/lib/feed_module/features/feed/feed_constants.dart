/// Change this to the real farmId after login exists.
const String kTestFarmId = 'test-farm';

/// Units a farmer can pick. (No litre, on purpose.)
const List<String> kUnits = ['kg', 'mann', 'bag', 'bale', 'ton'];

/// Weight of one unit in kg (bag and bale can be changed by the farmer).
const Map<String, double> kKgPerUnit = {'kg': 1, 'mann': 40, 'bag': 50, 'bale': 20, 'ton': 1000};

/// "How many days before should the alert come?" The farmer changes it with - / +.
const int kDefaultWarnDays = 5;
const int kMinWarnDays = 1;
const int kMaxWarnDays = 30;

/// The phone alert comes every day at this hour until the feed is bought.
const int kAlertHour = 9;

/// The app asks once in this many days if the stock is right.
const int kCheckEveryDays = 7;

/// Suggestion: buy enough to last this many days.
const int kTargetDays = 15;

/// Facts about one feed, per kg of DRY feed. All values are general estimates.
class FeedKind {
  final String key;
  final double dry; // dry part of the feed (green fodder is about 80% water)
  final double energy; // MJ of energy
  final double protein; // grams of protein
  final int maxParts; // most it may be of a milk animal's feed, in 24ths
  final bool rough; // fodder, silage and straw; the stomach needs these
  const FeedKind(this.key, this.dry, this.energy, this.protein, this.maxParts, this.rough);
}

const List<FeedKind> kFeedCatalog = [
  FeedKind('green_fodder', 0.20, 9.0, 110, 20, true),
  FeedKind('wanda', 0.90, 11.0, 170, 9, false),
  FeedKind('wheat_straw', 0.90, 6.0, 35, 24, true),
  FeedKind('cotton_cake', 0.92, 10.0, 230, 4, false),
  FeedKind('maize', 0.88, 13.2, 90, 5, false),
  FeedKind('silage', 0.35, 10.3, 72, 20, true),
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
