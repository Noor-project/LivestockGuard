import 'package:flutter/material.dart';
import '../../../core/app_colors.dart';
import '../../../core/strings.dart';
import '../../../core/ui.dart';
import '../feed_constants.dart';
import '../feed_text.dart';

/// "Date: 28 Dec 2026". A tap opens the calendar; a day in the future can not
/// be chosen.
class DateRow extends StatelessWidget {
  final DateTime date;
  final ValueChanged<DateTime> onChanged;
  const DateRow({super.key, required this.date, required this.onChanged});

  Future<void> _pick(BuildContext context) async {
    final now = DateTime.now();
    final first = DateTime(now.year - 2);
    final day = await showDatePicker(
      context: context,
      initialDate: date.isBefore(first) || date.isAfter(now) ? now : date,
      firstDate: first,
      lastDate: now,
    );
    if (day == null) return;
    // Today keeps its time, so the newest purchase stays on top.
    onChanged(sameDay(day, now) ? now : DateTime(day.year, day.month, day.day, 12));
  }

  @override
  Widget build(BuildContext context) => Panel(
        onTap: () => _pick(context),
        child: Row(children: [
          Icon(Icons.calendar_today_outlined, color: context.colors.primary),
          const SizedBox(width: 12),
          Expanded(child: Text(S.t('date'), style: Theme.of(context).textTheme.titleMedium)),
          Text(fmtDay(date),
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: context.colors.primary)),
          const SizedBox(width: 6),
          Icon(Icons.edit_outlined, size: 20, color: context.colors.primary),
        ]),
      );
}
