import 'package:intl/intl.dart';
import '../../core/prefs.dart';
import '../../core/strings.dart';
import 'feed_constants.dart';
import 'feed_item.dart';
import 'feed_store.dart';

String fmtBig(num v) => NumberFormat('#,##0').format(v);

/// "28 kg", "14 bags". From 40 kg on "7 mann 4 kg", unless kg is chosen.
String fmtQty(double v, String unit) {
  if (unit == 'kg' && Prefs.mann.value && v.round() >= 40) {
    final kg = v.round();
    final rest = kg % 40;
    return S.line('${kg ~/ 40} ${S.t('mann')}${rest > 0 ? ' $rest ${S.t('kg')}' : ''}');
  }
  final n = v >= 1000 ? fmtBig(v) : fmtNum(v);
  // English: 1 bag, 12 bags.
  final many = S.lang.value == 'en' && n != '1' && const {'bag', 'bale', 'ton'}.contains(unit);
  return S.line('$n ${S.t(unit)}${many ? 's' : ''}');
}

/// The weight of one bag as the farmer knows it: that of the last bags he
/// bought or wrote down. The stock itself may be kept in bags of another weight.
double bagKgOf(FeedItem f) {
  if (f.unit != 'bag' && f.unit != 'bale') return f.kgPerUnit;
  if (f.bagKg > 0) return f.bagKg;
  final last = FeedStore.instance.lastPurchase(f.id);
  return last != null && last.boughtUnit == f.unit && last.boughtKg > 0 ? last.boughtKg : f.kgPerUnit;
}

/// False while the farmer has never told how heavy his bags are.
bool bagKnown(FeedItem f) {
  if ((f.unit != 'bag' && f.unit != 'bale') || f.bagKg > 0) return true;
  final last = FeedStore.instance.lastPurchase(f.id);
  // Bought in kg or mann: that says nothing about a bag.
  return last == null ? f.currentStock > 0 : last.boughtUnit.isEmpty || last.boughtUnit == f.unit;
}

/// Easy numbers for the farmer: 284 kg, 28 kg, 4.5 kg.
double easyKg(double kg) {
  if (kg <= 0) return 0;
  if (kg >= 10) return kg.roundToDouble();
  final half = (kg * 2).round() / 2;
  return half > 0 ? half : 0.5;
}

String fmtMoney(double v) => S.line('${S.t('rs')} ${fmtBig(v)}');

/// "5 days left" / "Finished"
String fmtLeft(int days) =>
    days <= 0 ? S.t('finished') : (days == 1 ? S.t('one_day_left') : S.f('left_days', {'d': days}));

/// Why a feed has no daily amount.
String noDailyText(FeedItem f) => S.t(FeedStore.instance.notNeeded(f) ? 'not_needed' : 'no_daily');

String fmtDate(DateTime d) {
  final now = DateTime.now();
  if (sameDay(d, now)) return S.line('${S.t('today')}, ${S.latin(DateFormat('h:mm a').format(d))}');
  if (sameDay(d, DateTime(now.year, now.month, now.day - 1))) return S.t('yesterday');
  return fmtDay(d);
}

/// "28 Dec 2026", also for today.
String fmtDay(DateTime d) => S.latin(DateFormat('d MMM yyyy').format(d));

/// "1,210 kg left. Buy 2,420 kg to last 15 days."
String buyAdvice(FeedItem f) {
  final now = DateTime.now();
  final known = bagKnown(f);
  final buy = f.buyAmount(now, kgOfOne: known ? bagKgOf(f) : 1);
  final left = fmtStock(f, now);
  if (buy <= 0) return S.f('stock_left', {'q': left});
  return S.f('buy_advice', {'q': left, 'b': fmtQty(buy, known ? f.unit : 'kg'), 'd': kTargetDays});
}

String fmtKg(double kg) => S.line('${kg >= 1000 ? fmtBig(kg) : fmtNum(kg)} ${S.t('kg')}');

/// "8 bags (400 kg)": for bags and bales the weight is always shown too.
String fmtAmount(double v, FeedItem f) =>
    f.unit == 'bag' || f.unit == 'bale' ? _weighed(v, f.unit, f.kgPerUnit) : fmtQty(v, f.unit);

String _weighed(double v, String unit, double kgOfOne) => S.line('${fmtQty(v, unit)} (${fmtKg(v * kgOfOne)})');

/// The stock, counted in the bags the farmer knows: 24 bags of 25 kg stay 24.
String fmtStock(FeedItem f, DateTime now) => fmtIn(f.stockNow(now), f, bagKgOf(f));

/// [v] units of the feed, counted in bags of [kgOfOne] kg.
String fmtIn(double v, FeedItem f, double kgOfOne) =>
    f.unit == 'bag' || f.unit == 'bale' ? _weighed(v * f.kgPerUnit / kgOfOne, f.unit, kgOfOne) : fmtQty(v, f.unit);

/// "5 bags × 40 kg = 200 kg", as the farmer wrote it.
String fmtBought(FeedEntry e, FeedItem f) {
  if (e.boughtQty <= 0) return fmtAmount(e.quantity, f);
  final q = fmtQty(e.boughtQty, e.boughtUnit);
  final weighed = e.boughtUnit == 'bag' || e.boughtUnit == 'bale';
  return weighed ? S.line('$q × ${fmtKg(e.boughtKg)} = ${fmtKg(e.boughtQty * e.boughtKg)}') : q;
}
