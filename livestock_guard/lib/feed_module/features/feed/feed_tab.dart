import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../core/strings.dart';
import '../../core/ui.dart';
import 'alerts_screen.dart';
import 'feed_detail_screen.dart';
import 'feed_form_screen.dart';
import 'feed_item.dart';
import 'feed_text.dart';
import 'reports_screen.dart';
import 'store_view.dart';
import 'widgets/buy_sheet.dart';
import 'widgets/last_buys.dart';
import 'widgets/picture.dart';

/// All feeds with stock, days left and one button: "I bought it".
class FeedTab extends StatelessWidget {
  const FeedTab({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        floatingActionButton: FloatingActionButton.extended(
          heroTag: null,
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          icon: const Icon(Icons.add),
          label: Text(S.t('add_feed'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          onPressed: () => openScreen<void>(context, const FeedFormScreen()),
        ),
        body: StoreView(
          builder: (context, store) => PageBody(bottom: 100, children: [
            const StoreProblem(),
            if (store.feeds.isEmpty)
              EmptyState(icon: Icons.grass, title: S.t('no_feed_title'), text: S.t('no_feed_text'))
            else ...[
              Row(children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => openScreen<void>(context, const AlertsScreen()),
                    icon: const Icon(Icons.notifications_outlined),
                    label: Text(S.t('alert_days')),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => openScreen<void>(context, const ReportsScreen()),
                    icon: const Icon(Icons.payments_outlined),
                    label: Text(S.t('reports')),
                  ),
                ),
              ]),
              const SizedBox(height: 14),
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
    return Panel(
      onTap: () => openScreen<void>(context, FeedDetailScreen(feedId: f.id)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Picture(f.kind, size: 72),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(f.name, style: Theme.of(context).textTheme.titleMedium),
              Text('${S.t('in_stock')}: ${fmtStock(f, now)}', style: Theme.of(context).textTheme.bodySmall),
            ]),
          ),
          const SizedBox(width: 8),
          if (low) const Icon(Icons.warning_amber_rounded, color: AppColors.riskText),
        ]),
        const SizedBox(height: 10),
        Text(days == null ? S.t('no_daily') : fmtLeft(days),
            style: TextStyle(
                fontSize: days == null ? 16 : 24,
                fontWeight: FontWeight.w800,
                color: low ? AppColors.riskText : AppColors.primary)),
        if (days != null)
          Text(S.f('daily_line', {'q': fmtQty(f.dailyKg, 'kg')}), style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () => showBuySheet(context, f),
            icon: const Icon(Icons.add_shopping_cart),
            label: Text(S.t('bought_btn')),
          ),
        ),
      ]),
    );
  }
}
