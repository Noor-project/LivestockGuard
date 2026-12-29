import '../feed/feed_constants.dart';
import 'farm_alert.dart';

/// One record of the collection "reminders".
class ReminderRow {
  final String title;
  final DateTime? dueDate;
  final bool active;
  final bool isFeed;
  final String sourceId; // the feed or the vaccination it is about
  final DateTime? doneAt;
  const ReminderRow({
    required this.title,
    required this.dueDate,
    required this.active,
    this.isFeed = true,
    this.sourceId = '',
    this.doneAt,
  });
}

/// What is done, the newest first.
List<ReminderRow> doneRows(Iterable<ReminderRow> all, {int most = 20}) {
  final rows = all.where((r) => !r.active).toList()
    ..sort((a, b) => (b.doneAt ?? b.dueDate ?? DateTime(2000)).compareTo(a.doneAt ?? a.dueDate ?? DateTime(2000)));
  return rows.take(most).toList();
}

/// One reminder per feed and per vaccination, so it is never saved twice.
String reminderId(FarmAlert a) => '${a.type}_${a.sourceId}';

/// What has to be written so that "reminders" agrees with the alerts of today.
/// [feedsIn] and [vaccinesIn] tell which data has arrived: a reminder is closed
/// only when we really know that it is not needed any more.
({List<FarmAlert> open, List<String> close}) reminderChanges(
  Map<String, ReminderRow> saved,
  List<FarmAlert> alerts, {
  required bool feedsIn,
  required bool vaccinesIn,
}) {
  final needed = {for (final a in alerts) reminderId(a)};
  return (
    open: [
      for (final a in alerts)
        if (!_same(saved[reminderId(a)], a)) a,
    ],
    close: [
      for (final e in saved.entries)
        if (e.value.active && !needed.contains(e.key) && (e.key.startsWith('feed_') ? feedsIn : vaccinesIn)) e.key,
    ],
  );
}

bool _same(ReminderRow? r, FarmAlert a) =>
    r != null && r.active && r.title == a.title('en') && r.dueDate != null && sameDay(r.dueDate!, a.dueDate);
