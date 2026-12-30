import 'package:flutter/material.dart';
import '../../../core/strings.dart';
import '../../../core/ui.dart';
import '../feed_item.dart';
import '../feed_service.dart';
import '../feed_text.dart';

/// "Does it come from your own field every day?" Fodder that is cut every
/// morning is never a stock, so it needs no counting and no alert.
class FieldSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;
  const FieldSwitch({super.key, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) => Panel(
        padding: EdgeInsets.zero,
        child: SwitchListTile(
          value: value,
          onChanged: onChanged,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          title: Text(S.t('q_field'), style: Theme.of(context).textTheme.titleMedium),
          subtitle: Text(S.t('field_hint'), style: Theme.of(context).textTheme.bodySmall),
        ),
      );
}

/// Saves "it comes from my own field". Stock that is written is removed then, so
/// it asks first. True when it was saved.
Future<bool> changeField(BuildContext context, FeedItem item, bool on) async {
  final now = DateTime.now();
  if (on && item.stockNow(now) > 0) {
    final ok = await confirm(context,
        title: S.t('from_field'), text: S.f('field_clear', {'q': fmtStock(item, now)}), yes: S.t('yes'));
    if (!ok || !context.mounted) return false;
  }
  return runSave(context, () => FeedService.instance.setFromField(item, on));
}

/// The same question on the page of a feed. It is saved at once.
class FieldLine extends StatelessWidget {
  final FeedItem item;
  const FieldLine(this.item, {super.key});

  @override
  Widget build(BuildContext context) => SwitchListTile(
        value: item.fromField,
        onChanged: (on) => changeField(context, item, on),
        contentPadding: EdgeInsets.zero,
        title: Text(S.t('q_field'), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
      );
}

/// Asks once when the stock would last longer than [kLongDays]: a typing
/// mistake such as 500 bags for 50 would keep the alert away for months.
Future<bool> amountIsRight(BuildContext context, {required String feed, required int? days}) async {
  if (days == null || days <= kLongDays) return true;
  return confirm(context,
      title: S.t('sure_q'), text: S.f('sure_text', {'f': feed, 'd': days}), yes: S.t('sure_yes'));
}

const int kLongDays = 180;
