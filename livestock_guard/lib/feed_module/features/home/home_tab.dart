import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../core/strings.dart';
import '../../core/ui.dart';
import '../feed/animals_tab.dart';
import '../feed/feed_constants.dart';
import '../feed/feed_form_screen.dart';
import '../feed/feed_item.dart';
import '../feed/feed_needs.dart';
import '../feed/feed_plan_screen.dart';
import '../feed/feed_store.dart';
import '../feed/feed_text.dart';
import '../feed/stock_setup_screen.dart';
import '../feed/store_view.dart';
import '../feed/widgets/buy_sheet.dart';
import '../feed/widgets/picture.dart';
import '../feed/widgets/stock_check.dart';

/// "Today": first how much is in stock and how much is needed today, then every
/// feed with its own numbers, then the buttons for animals and stock. The page
/// looks the same on the first day, only with zeros.
class HomeTab extends StatelessWidget {
  final VoidCallback openAnimals;
  final VoidCallback openStock;
  const HomeTab({super.key, required this.openAnimals, required this.openStock});

  @override
  Widget build(BuildContext context) => StoreView(
        builder: (context, store) {
          final low = store.lowFeeds.any((f) => f.dailyUse > 0);
          final need = FeedNeeds.farm(store.herd);
          return PageBody(children: [
            const StoreProblem(),
            _summary(store, need),
            _feeds(context, store, need),
            _actions(context, store),
            if (store.dailyKg > 0)
              Panel(
                onTap: () => openScreen<void>(context, const FeedPlanScreen()),
                child: Row(children: [
                  Expanded(child: Text(S.t('todays_feed'), style: Theme.of(context).textTheme.titleMedium)),
                  const Icon(Icons.chevron_right, color: AppColors.primary),
                ]),
              ),
            // The weekly question waits while something must be bought.
            if (!low && store.toCheck != null)
              StockCheckCard(key: ValueKey(store.toCheck!.id), item: store.toCheck!),
          ]);
        },
      );

  /// The two numbers a farmer opens the app for.
  Widget _summary(FeedStore store, Map<String, double> need) {
    final now = DateTime.now();
    final stock = store.feeds.fold<double>(0, (sum, f) => sum + f.stockNow(now) * f.kgPerUnit);
    final today = store.dailyKg > 0 ? store.dailyKg : need.values.fold<double>(0, (sum, kg) => sum + kg);
    return Panel(
      color: AppColors.mist,
      child: Row(children: [
        Expanded(child: _number(Icons.inventory_2_outlined, S.t('stock_now'), stock)),
        const SizedBox(width: 12),
        Expanded(child: _number(Icons.today, S.t('need_today'), today)),
      ]),
    );
  }

  Widget _number(IconData icon, String label, double kg) => Column(children: [
        Icon(icon, color: AppColors.primary, size: 28),
        const SizedBox(height: 4),
        Text(label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.primaryDark)),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(fmtQty(kg, 'kg'),
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: AppColors.primary)),
        ),
      ]);

  Widget _feeds(BuildContext context, FeedStore store, Map<String, double> need) {
    final now = DateTime.now();
    final feeds = store.feeds; // lowest first
    final longest = feeds.fold<int>(kTargetDays, (m, f) => (f.daysLeft(now) ?? 0) > m ? f.daysLeft(now)! : m);
    return Panel(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(S.t('each_feed'), style: Theme.of(context).textTheme.titleMedium),
        if (feeds.isEmpty)
          for (final k in FeedNeeds.kinds) _emptyRow(context, k, need[k] ?? 0)
        else
          for (final f in feeds) _row(context, f, now, longest),
      ]),
    );
  }

  /// "In stock: 8 bags (400 kg)" and "Needed today: 26 kg"
  Widget _lines(BuildContext context, String name, String stock, String today) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(name, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
          Text('${S.t('in_stock')}: $stock', style: Theme.of(context).textTheme.bodySmall),
          Text('${S.t('need_today')}: $today', style: Theme.of(context).textTheme.bodySmall),
        ],
      );

  /// Before any stock is written: the usual feeds, with nothing in stock.
  Widget _emptyRow(BuildContext context, String kind, double kg) => Padding(
        padding: const EdgeInsets.only(top: 14),
        child: Row(children: [
          Picture(kind, size: 52),
          const SizedBox(width: 10),
          Expanded(child: _lines(context, S.t(kind), fmtQty(0, 'kg'), fmtQty(kg, 'kg'))),
        ]),
      );

  Widget _actions(BuildContext context, FeedStore store) {
    final noAnimals = store.herd.isEmpty;
    final noStock = store.feeds.isEmpty || store.dailyKg <= 0;
    final count = store.herd.fold<int>(0, (sum, g) => sum + g.count);
    return Column(children: [
      _action(
        context,
        icon: Icons.pets,
        title: S.t(noAnimals ? 'add_animals' : 'my_animals'),
        text: noAnimals ? S.t('start_animals_text') : S.f('n_animals', {'n': count}),
        next: noAnimals,
        onTap: noAnimals ? () => showAnimalPage(context) : openAnimals,
      ),
      _action(
        context,
        icon: Icons.add_shopping_cart,
        title: S.t('add_stock'),
        text: S.t('start_stock_text'),
        next: !noAnimals && noStock,
        onTap: () {
          if (!noStock) return openStock();
          // The setup page lists what the animals need, so it needs animals.
          openScreen<Object?>(context, noAnimals ? const FeedFormScreen() : const StockSetupScreen());
        },
      ),
    ]);
  }

  /// [next] is the step that is still missing; it stands out in colour.
  Widget _action(BuildContext context,
      {required IconData icon,
      required String title,
      required String text,
      required bool next,
      required VoidCallback onTap}) {
    final color = next ? Colors.white : AppColors.primary;
    return Panel(
      color: next ? AppColors.primary : null,
      onTap: onTap,
      child: Row(children: [
        Icon(icon, color: color, size: 30),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: color)),
            Text(text, style: TextStyle(fontSize: 14, color: next ? Colors.white : AppColors.muted)),
          ]),
        ),
        Icon(Icons.chevron_right, color: color),
      ]),
    );
  }

  Widget _row(BuildContext context, FeedItem f, DateTime now, int longest) {
    final days = f.daysLeft(now);
    final low = f.isLow(now);
    final color = low ? AppColors.riskText : AppColors.healthyText;
    final row = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [
        Picture(f.kind, size: 52),
        const SizedBox(width: 10),
        Expanded(child: _lines(context, f.name, fmtStock(f, now), days == null ? '-' : fmtQty(f.dailyKg, 'kg'))),
        if (low) ...[Icon(Icons.warning_amber_rounded, color: color, size: 20), const SizedBox(width: 4)],
        if (days != null)
          Text(low ? fmtLeft(days) : S.f('n_days', {'d': days}),
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: color)),
      ]),
      if (days != null) ...[const SizedBox(height: 6), BarLine(days / longest, color: color)],
      if (low) ...[
        const SizedBox(height: 10),
        FilledButton.icon(
          onPressed: () => showBuySheet(context, f),
          icon: const Icon(Icons.add_shopping_cart),
          label: Text(S.t('bought_btn')),
        ),
      ],
    ]);
    if (!low) return Padding(padding: const EdgeInsets.only(top: 14), child: row);
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: AppColors.riskTint.withAlpha(90), borderRadius: BorderRadius.circular(14)),
      child: row,
    );
  }
}
