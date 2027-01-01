import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../core/app_theme.dart';
import '../../core/strings.dart';
import '../../core/ui.dart';
import 'feed_detail_screen.dart';
import 'feed_form_screen.dart';
import 'feed_item.dart';
import 'feed_store.dart';
import 'feed_text.dart';
import 'store_view.dart';
import 'widgets/buy_sheet.dart';
import 'widgets/join_card.dart';
import 'widgets/picture.dart';

/// All feeds in one list: stock, days left and one button, "I bought it".
class FeedTab extends StatelessWidget {
  const FeedTab({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        // Its own strip under the list, so it never covers any text.
        bottomNavigationBar: Center(
          heightFactor: 1,
          child: Container(
            constraints: const BoxConstraints(maxWidth: 640),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            width: double.infinity,
            child: FilledButton.icon(
              icon: const Icon(Icons.add),
              label: Text(S.t('add_feed')),
              onPressed: () => openScreen<void>(context, const FeedFormScreen()),
            ),
          ),
        ),
        body: StoreView(
          builder: (context, store) => PageBody(children: [
            const StoreProblem(),
            JoinCard(store),
            if (store.feeds.isEmpty)
              EmptyState(icon: Icons.grass, title: S.t('no_feed_title'), text: S.t('no_feed_text'))
            else
              Panel(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Column(children: [
                  for (final (i, f) in store.feeds.indexed) ...[
                    if (i > 0) Divider(height: 1, indent: 16, endIndent: 16, color: context.colors.border),
                    FeedRow(f),
                  ],
                ]),
              ),
          ]),
        ),
      );
}

/// One feed in one short line. The feed that ends first is at the top. A tap
/// opens its own page with everything else.
class FeedRow extends StatelessWidget {
  final FeedItem f;

  /// Only to read: name, kg and days, no button and no tap.
  final bool plain;
  const FeedRow(this.f, {super.key, this.plain = false});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final days = f.daysLeft(now);
    final low = f.isLow(now) && !FeedStore.instance.notNeeded(f);
    final color = context.colors.forStock(low: low, days: days, fine: context.colors.good);
    final theme = Theme.of(context).textTheme;
    return InkWell(
      onTap: plain ? null : () => openScreen<void>(context, FeedDetailScreen(feedId: f.id)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(children: [
          Picture(f.kind, size: 48),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(f.name, style: theme.titleMedium),
              Text(f.fromField ? S.t('from_field') : (plain ? fmtKg(f.stockNow(now) * f.kgPerUnit) : fmtStock(f, now)), style: theme.bodySmall),
              if (!f.fromField)
                Row(children: [
                  if (low) ...[Icon(Icons.warning_amber_rounded, size: 18, color: color), const SizedBox(width: 4)],
                  Flexible(
                    child: Text(days != null ? fmtLeft(days) : noDailyText(f),
                        style: theme.titleMedium?.copyWith(color: color)),
                  ),
                ]),
            ]),
          ),
          if (!plain) const SizedBox(width: 8),
          if (plain)
            const SizedBox.shrink()
          else if (f.fromField)
            Icon(Icons.chevron_right, color: context.colors.primary)
          else
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(0, 44),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, fontFamilyFallback: kFeedFont),
              ),
              onPressed: () => showBuySheet(context, f),
              child: Text(S.t('bought_btn')),
            ),
        ]),
      ),
    );
  }
}
