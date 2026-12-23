import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../core/strings.dart';
import '../../core/ui.dart';
import 'feed_constants.dart';
import 'feed_form_screen.dart';
import 'feed_item.dart';
import 'feed_service.dart';
import 'feed_store.dart';
import 'feed_text.dart';
import 'widgets/bag_weight.dart';
import 'widgets/buy_sheet.dart';
import 'widgets/warn_days_stepper.dart';

/// One feed: stock, alert days and its record.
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
                  Text(days == null ? S.t('no_daily') : fmtLeft(days),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w800,
                          color: f.isLow(now) ? AppColors.riskText : AppColors.primary)),
                  Text(buyAdvice(f), textAlign: TextAlign.center),
                  if (hasOwnWeight(f.unit))
                    Text('1 ${S.t(f.unit)} = ${fmtNum(f.kgPerUnit)} ${S.t('kg')}',
                        textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: () => showBuySheet(context, f),
                    icon: const Icon(Icons.add_shopping_cart),
                    label: Text(S.t('bought_btn')),
                  ),
                ]),
              ),
              Panel(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(S.t('q_warn'), style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 12),
                  WarnDaysStepper(item: f),
                ]),
              ),
              SectionTitle(S.t('history')),
              if (history.isEmpty) Text(S.t('no_history')),
              for (final e in history.take(60))
                Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: SoftIcon(e.isPurchase ? Icons.add_shopping_cart : Icons.check,
                        color: e.isPurchase ? AppColors.healthyText : AppColors.primary,
                        background: e.isPurchase ? AppColors.healthyTint : AppColors.mist),
                    title: Text(
                        '${S.t(e.isPurchase ? 'bought_word' : 'given_word')}: '
                        '${e.isPurchase ? fmtBought(e, f) : fmtQty(e.quantity * f.kgPerUnit, 'kg')}',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                    subtitle: Text('${fmtDate(e.date)}${e.cost > 0 ? '  •  ${fmtMoney(e.cost)}' : ''}'),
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
