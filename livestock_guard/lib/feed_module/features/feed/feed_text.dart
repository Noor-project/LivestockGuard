import 'package:intl/intl.dart';
import '../../core/prefs.dart';
import '../../core/strings.dart';
import 'feed_constants.dart';
import 'feed_item.dart';

String fmtBig(num v) => NumberFormat('#,##0').format(v);

/// "28 kg", "14 bags". From 40 kg on "7 mann 4 kg", unless kg is chosen.
String fmtQty(double v, String unit) {
  if (unit == 'kg' && Prefs.mann.value && v.round() >= 40) {
    final kg = v.round();
    final rest = kg % 40;
    return '${kg ~/ 40} ${S.t('mann')}${rest > 0 ? ' $rest ${S.t('kg')}' : ''}';
  }
  return '${v >= 1000 ? fmtBig(v) : fmtNum(v)} ${S.t(unit)}';
}

/// Easy numbers for the farmer: 284 kg, 28 kg, 4.5 kg.
double easyKg(double kg) {
  if (kg <= 0) return 0;
  if (kg >= 10) return kg.roundToDouble();
  final half = (kg * 2).round() / 2;
  return half > 0 ? half : 0.5;
}

String fmtMoney(double v) => '${S.t('rs')} ${fmtBig(v)}';

/// "5 days left" / "Finished"
String fmtLeft(int days) => days <= 0 ? S.t('finished') : S.f('left_days', {'d': days});

String fmtDate(DateTime d) {
  final now = DateTime.now();
  if (sameDay(d, now)) return '${S.t('today')}, ${DateFormat('h:mm a').format(d)}';
  if (sameDay(d, DateTime(now.year, now.month, now.day - 1))) return S.t('yesterday');
  return DateFormat('d MMM yyyy').format(d);
}

/// "28 Dec 2026", also for today.
String fmtDay(DateTime d) => DateFormat('d MMM yyyy').format(d);

/// "1,210 kg left. Buy 2,420 kg to last 15 days."
String buyAdvice(FeedItem f) {
  final now = DateTime.now();
  final buy = f.buyAmount(now);
  final left = fmtStock(f, now);
  if (buy <= 0) return S.f('stock_left', {'q': left});
  return S.f('buy_advice', {'q': left, 'b': fmtQty(buy, f.unit), 'd': kTargetDays});
}

String fmtKg(double kg) => '${kg >= 1000 ? fmtBig(kg) : fmtNum(kg)} ${S.t('kg')}';

/// "8 bags (400 kg)": for bags and bales the weight is always shown too.
String fmtAmount(double v, FeedItem f) =>
    f.unit == 'bag' || f.unit == 'bale' ? '${fmtQty(v, f.unit)} (${fmtKg(v * f.kgPerUnit)})' : fmtQty(v, f.unit);

String fmtStock(FeedItem f, DateTime now) => fmtAmount(f.stockNow(now), f);

/// "5 bags × 40 kg = 200 kg", as the farmer wrote it.
String fmtBought(FeedEntry e, FeedItem f) {
  if (e.boughtQty <= 0) return fmtAmount(e.quantity, f);
  final q = fmtQty(e.boughtQty, e.boughtUnit);
  final weighed = e.boughtUnit == 'bag' || e.boughtUnit == 'bale';
  return weighed ? '$q × ${fmtNum(e.boughtKg)} ${S.t('kg')} = ${fmtKg(e.boughtQty * e.boughtKg)}' : q;
}
