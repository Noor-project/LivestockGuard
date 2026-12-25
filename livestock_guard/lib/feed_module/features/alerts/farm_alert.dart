import '../../core/strings.dart';
import '../feed/alarm_plan.dart';
import '../feed/feed_constants.dart';
import '../feed/feed_item.dart';
import 'vaccine_record.dart';

/// One thing that needs attention today: a low feed or a due vaccination.
class FarmAlert {
  final bool isVaccine;

  /// Id of the record it is about, in feedItems or in vaccinations.
  final String sourceId;

  /// Days left. Below 0 only for a vaccination that is late.
  final int days;
  final DateTime dueDate;
  final FeedItem? feed;
  final String vaccineTitle;

  FarmAlert.feed(FeedItem f, DateTime now)
      : isVaccine = false,
        sourceId = f.id,
        days = f.daysLeft(now) ?? 0,
        dueDate = f.dailyUse > 0 ? emptyDay(f, now) : dayOf(f.stockDate ?? now),
        feed = f,
        vaccineTitle = '';

  /// [animal] is the name of the animal, or its tag.
  FarmAlert.vaccine(VaccineRecord r, String animal, DateTime now)
      : isVaccine = true,
        sourceId = r.id,
        days = daysBetween(now, r.nextDueDate!),
        dueDate = dayOf(r.nextDueDate!),
        feed = null,
        vaccineTitle = animal.isEmpty ? r.vaccineName : '$animal - ${r.vaccineName}';

  String get type => isVaccine ? 'vaccination' : 'feed';

  /// The alert is serious: nothing is left, or the day has come.
  bool get urgent => days <= 0;

  String title(String lang) {
    final f = feed;
    if (f == null) return vaccineTitle;
    final name = S.all(f.kind).contains(f.savedName) ? S.tIn(lang, f.kind) : f.savedName;
    return S.fIn(lang, 'stock_of', {'f': name});
  }

  String subtitle(String lang) {
    if (!isVaccine) {
      if (days <= 0) return S.tIn(lang, 'must_buy');
      return days == 1 ? S.tIn(lang, 'one_day_left') : S.fIn(lang, 'only_days_left', {'d': days});
    }
    if (days < -1) return S.fIn(lang, 'vac_late', {'d': -days});
    return switch (days) {
      -1 => S.tIn(lang, 'vac_late_one'),
      0 => S.tIn(lang, 'vac_today'),
      1 => S.tIn(lang, 'vac_tomorrow'),
      _ => S.fIn(lang, 'vac_in_days', {'d': days}),
    };
  }

  String chip(String lang) {
    if (!isVaccine) return S.tIn(lang, urgent ? 'finished' : 'low_stock');
    return S.tIn(lang, days < 0 ? 'vac_chip_late' : (days == 0 ? 'vac_chip_today' : 'vac_chip_soon'));
  }
}

/// Everything that needs attention, the most urgent first.
List<FarmAlert> buildAlerts({
  required List<FeedItem> feeds,
  required List<VaccineRecord> vaccines,
  required Map<String, String> animalNames,
  required DateTime now,
}) =>
    [
      for (final f in feeds)
        if (f.isLow(now)) FarmAlert.feed(f, now),
      for (final r in dueVaccines(vaccines, now)) FarmAlert.vaccine(r, animalNames[r.animalTag] ?? r.animalTag, now),
    ]..sort((a, b) => a.days.compareTo(b.days));
