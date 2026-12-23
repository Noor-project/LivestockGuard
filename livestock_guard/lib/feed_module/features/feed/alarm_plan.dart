import 'dart:convert';
import '../../core/strings.dart';
import '../alerts/vaccine_record.dart';
import 'feed_constants.dart';
import 'feed_item.dart';

/// Turns the stock into the list of alarms the phone keeps: one per feed.
/// Each rings every day at kAlertHour, from the day only [FeedItem.warnDays]
/// days are left, until the farmer buys that feed.
///
/// [vaccines] are the ones still open. They ring from kVaccineWarnDays days
/// before the due date, every day, until the dose is recorded.
String buildAlarmPlan(
  List<FeedItem> feeds,
  DateTime now, {
  List<VaccineRecord> vaccines = const [],
  String Function(VaccineRecord r)? animalOf,
}) =>
    jsonEncode({
      'labels': {
        'channel': S.t('alerts'),
        'left': S.t('phone_left'),
        'last': S.t('phone_last'),
        'empty': S.t('phone_empty'),
        'test': S.t('test_title'),
      },
      'alarms': [
        for (final f in feeds)
          if (f.daysLeft(now) != null)
            {
              'id': f.id,
              'title': f.name,
              'hour': kAlertHour,
              'from': firstAlertDay(f, now).millisecondsSinceEpoch,
              'empty': emptyDay(f, now).millisecondsSinceEpoch,
            },
        for (final r in vaccines)
          {
            'id': 'vaccination_${r.id}',
            'title': '${animalOf?.call(r) ?? r.animalTag} - ${r.vaccineName}',
            'hour': kAlertHour,
            'from': DateTime(r.nextDueDate!.year, r.nextDueDate!.month, r.nextDueDate!.day - kVaccineWarnDays)
                .millisecondsSinceEpoch,
            'empty': dayOf(r.nextDueDate!).millisecondsSinceEpoch,
            'labels': {
              'left': S.t('phone_vac_left'),
              'last': S.t('phone_vac_last'),
              'empty': S.t('phone_vac_today'),
              'late': S.t('phone_vac_late'),
            },
          },
      ],
    });

DateTime firstAlertDay(FeedItem f, DateTime now) {
  final wait = f.daysLeft(now)! - f.warnDays;
  return DateTime(now.year, now.month, now.day + (wait > 0 ? wait : 0));
}

/// The day the stock is expected to finish.
DateTime emptyDay(FeedItem f, DateTime now) => DateTime(now.year, now.month, now.day + f.daysLeft(now)!);
