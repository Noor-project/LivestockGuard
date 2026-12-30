import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../core/strings.dart';
import '../../core/ui.dart';
import 'feed_form_screen.dart';
import 'feed_item.dart';
import 'feed_service.dart';
import 'feed_store.dart';
import 'feed_text.dart';
import 'widgets/bag_weight.dart';
import 'widgets/buy_sheet.dart';
import 'widgets/field_switch.dart';

/// One feed: stock, daily amount, the day it was added and its record.
class FeedDetailScreen extends StatelessWidget {
  final String feedId;
  const FeedDetailScreen({super.key, required this.feedId});

  Future<void> _delete(BuildContext context) async {
    final ok = await confirm(context,
        title: S.t('delete_q'), text: S.t('delete_text'), yes: S.t('delete_word'), danger: true);
    if (!ok || !context.mounted) return;
    final done = await runSave(context, () => FeedService.instance.deleteFeed(feedId));
    if (done && context.mounted) Navigator.pop(context);
  }

  Future<void> _undo(BuildContext context, FeedItem f, FeedEntry e) async {
    if (e.isPurchase && f.currentStock + 0.0001 < e.amountIn(f)) {
      showNote(ScaffoldMessenger.of(context), S.t('undo_blocked'), bad: true);
      return;
    }
    final ok = await confirm(context,
        title: S.t('undo_q'), text: S.t('undo_text'), yes: S.t('delete_word'), danger: true);
    if (ok && context.mounted) await runSave(context, () => FeedService.instance.undoEntry(f, e));
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: FeedStore.instance,
        builder: (context, _) {
          final store = FeedStore.instance..needUsage();
          final f = store.feedById(feedId);
          if (f == null) return Scaffold(appBar: AppBar(), body: const SizedBox.shrink());
          final now = DateTime.now();
          final days = f.daysLeft(now);
          final added = f.fromField ? null : store.addedOn(f);
          final small = Theme.of(context).textTheme.bodySmall;
          final history = store.historyOf(feedId);
          return Scaffold(
            appBar: AppBar(title: Text(f.name), actions: [
              IconButton(
                tooltip: S.t('edit'),
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => openScreen<void>(context, FeedFormScreen(item: f)),
              ),
              IconButton(
                  tooltip: S.t('delete_word'), icon: const Icon(Icons.delete_outline), onPressed: () => _delete(context)),
            ]),
            body: PageBody(children: [
              Panel(
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Text(
                      f.fromField ? S.t('from_field') : (days == null ? noDailyText(f) : fmtLeft(days)),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: context.colors.forStock(low: f.isLow(now) && !store.notNeeded(f), days: days, fine: context.colors.primary))),
                  Text(f.fromField ? S.f('daily_line', {'q': fmtQty(f.dailyKg, 'kg')}) : buyAdvice(f),
                      textAlign: TextAlign.center),
                  if (!f.fromField && hasOwnWeight(f.unit) && bagKnown(f))
                    Text(S.line('1 ${S.t(f.unit)} = ${fmtKg(bagKgOf(f))}'),
                        textAlign: TextAlign.center, style: small),
                  if (!f.fromField && f.dailyUse > 0)
                    Text(S.f('daily_line', {'q': fmtQty(f.dailyKg, 'kg')}), textAlign: TextAlign.center, style: small),
                  if (added != null)
                    Text(S.f('added_on', {'d': fmtDay(added)}), textAlign: TextAlign.center, style: small),
                  if (!f.fromField) ...[
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: () => showBuySheet(context, f),
                      icon: const Icon(Icons.add_shopping_cart),
                      label: Text(S.t('bought_btn')),
                    ),
                  ],
                  if (!f.fromField && f.dailyUse <= 0) ...[
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: () => openScreen<void>(context, FeedFormScreen(item: f)),
                      icon: const Icon(Icons.edit_outlined),
                      label: Text(S.t('write_daily')),
                    ),
                  ],
                  if (f.canBeField) ...[const SizedBox(height: 8), FieldLine(f)],
                ]),
              ),
              SectionTitle(S.t('history')),
              if (history.isEmpty) Text(S.t('no_history')),
              for (final e in history.take(60))
                Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: SoftIcon(e.isPurchase ? Icons.add_shopping_cart : Icons.check,
                        color: e.isPurchase ? context.colors.good : context.colors.primary,
                        background: e.isPurchase ? context.colors.goodTint : context.colors.mist),
                    title: Text(
                        S.line('${S.t(e.isPurchase ? 'bought_word' : 'given_word')}: '
                            '${e.isPurchase ? fmtBought(e, f) : fmtQty(e.quantity * f.kgPerUnit, 'kg')}'),
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                    subtitle: Text(S.line('${fmtDate(e.date)}${e.cost > 0 ? '  •  ${fmtMoney(e.cost)}' : ''}')),
                    trailing: IconButton(
                      tooltip: S.t('delete_word'),
                      icon: const Icon(Icons.undo),
                      onPressed: () => _undo(context, f, e),
                    ),
                  ),
                ),
            ]),
          );
        },
      );
}
