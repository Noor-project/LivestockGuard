import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../core/strings.dart';
import '../../core/ui.dart';
import 'feed_detail_screen.dart';
import 'feed_form_screen.dart';
import 'feed_item.dart';
import 'feed_store.dart';
import 'feed_text.dart';
import 'store_view.dart';
import 'widgets/buy_sheet.dart';
import 'widgets/field_switch.dart';
import 'widgets/last_buys.dart';
import 'widgets/picture.dart';

/// All feeds with stock, days left and one button: "I bought it".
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
            if (store.feeds.isEmpty)
              EmptyState(icon: Icons.grass, title: S.t('no_feed_title'), text: S.t('no_feed_text'))
            else ...[
              for (final f in store.feeds) _FeedCard(f),
              LastBuys(store),
              NoteBox('${S.t('auto_note')} ${S.t('stock_fix')}', icon: Icons.autorenew),
            ],
          ]),
        ),
      );
}

class _FeedCard extends StatelessWidget {
  final FeedItem f;
  const _FeedCard(this.f);

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final days = f.daysLeft(now);
    final low = f.isLow(now);
    final color = context.colors.forStock(low: low, days: days, fine: context.colors.primary);
    final added = FeedStore.instance.addedOn(f);
    return Panel(
      onTap: () => openScreen<void>(context, FeedDetailScreen(feedId: f.id)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Picture(f.kind, size: 56),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(f.name, style: Theme.of(context).textTheme.titleMedium),
              Text(f.fromField ? S.t('from_field') : S.line('${S.t('in_stock')}: ${fmtStock(f, now)}'),
                  style: Theme.of(context).textTheme.bodySmall),
              if (added != null && !f.fromField)
                Text(S.f('added_on', {'d': fmtDay(added)}), style: Theme.of(context).textTheme.bodySmall),
            ]),
          ),
          const SizedBox(width: 8),
          if (low) Icon(Icons.warning_amber_rounded, color: color),
        ]),
        const SizedBox(height: 10),
        Text(
            days != null
                ? fmtLeft(days)
                : (f.fromField && f.dailyUse > 0 ? S.f('daily_line', {'q': fmtQty(f.dailyKg, 'kg')}) : S.t('no_daily')),
            style: TextStyle(
                fontSize: days == null ? 15 : 20,
                fontWeight: FontWeight.w800,
                color: color)),
        if (days != null)
          Text(S.f('daily_line', {'q': fmtQty(f.dailyKg, 'kg')}), style: Theme.of(context).textTheme.bodySmall),
        if (f.canBeField) FieldLine(f),
        if (!f.fromField) ...[
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => showBuySheet(context, f),
              icon: const Icon(Icons.add_shopping_cart),
              label: Text(S.t('bought_btn')),
            ),
          ),
        ],
      ]),
    );
  }
}
