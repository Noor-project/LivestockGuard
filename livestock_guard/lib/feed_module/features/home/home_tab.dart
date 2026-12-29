import 'package:flutter/material.dart';
import '../../../theme/app_text.dart';
import '../../../widgets/app_card.dart';
import '../../core/app_colors.dart';
import '../../core/strings.dart';
import '../../core/ui.dart';
import '../feed/feed_constants.dart';
import '../feed/feed_form_screen.dart';
import '../feed/feed_item.dart';
import '../feed/feed_needs.dart';
import '../feed/feed_plan_screen.dart';
import '../feed/feed_store.dart';
import '../feed/feed_text.dart';
import '../feed/herd_tab.dart';
import '../feed/stock_setup_screen.dart';
import '../feed/store_view.dart';
import '../feed/widgets/buy_sheet.dart';
import '../feed/widgets/phone_alarm_panel.dart';
import '../feed/widgets/picture.dart';
import '../feed/widgets/stock_check.dart';

/// "Today": the stock, what is needed today, and how long each feed lasts.
/// Without animals the first thing on the page is "Add animals".
class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context) => StoreView(
        builder: (context, store) {
          final low = store.lowFeeds.any((f) => f.dailyUse > 0);
          return PageBody(children: [
            const StoreProblem(),
            const PhoneAlarmPanel(onlyWhenOff: true),
            if (store.animals.isEmpty) _addAnimals(context),
            const AmountsChanged(),
            _summary(context, store),
            // Only feeds the farmer has added himself.
            if (store.feeds.isNotEmpty) _feeds(context, store),
            // Gone once there is stock: the Stock tab does the rest.
            if (store.feeds.isEmpty || store.dailyKg <= 0) _stock(context, store),
            if (store.dailyKg > 0)
              Panel(
                onTap: () => openScreen<void>(context, const FeedPlanScreen()),
                child: Row(children: [
                  Expanded(child: Text(S.t('todays_feed'), style: Theme.of(context).textTheme.titleMedium)),
                  Icon(Icons.chevron_right, color: context.colors.primary),
                ]),
              ),
            // The weekly question waits while something must be bought.
            if (!low && store.toCheck != null)
              StockCheckCard(key: ValueKey(store.toCheck!.id), item: store.toCheck!),
          ]);
        },
      );

  /// Two numbers. Left out while both would be zero.
  Widget _summary(BuildContext context, FeedStore store) {
    final now = DateTime.now();
    final need = FeedNeeds.farm(store.herd).values.fold<double>(0, (sum, kg) => sum + kg);
    final stock = store.feeds.fold<double>(0, (sum, f) => sum + f.stockNow(now) * f.kgPerUnit);
    final today = store.dailyKg > 0 ? store.dailyKg : need;
    if (stock <= 0 && today <= 0) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: IntrinsicHeight(
        child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Expanded(child: _number(context, Icons.inventory_2_outlined, S.t('stock_now'), stock, warn: store.lowFeeds.isNotEmpty)),
          const SizedBox(width: 12),
          Expanded(child: _number(context, Icons.today, S.t('need_all'), today)),
        ]),
      ),
    );
  }

  /// A small card like the ones on the Home page.
  Widget _number(BuildContext context, IconData icon, String label, double kg, {bool warn = false}) {
    final scheme = Theme.of(context).colorScheme;
    return AppCard(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: warn ? context.colors.cautionTint : scheme.primaryContainer,
            child: Icon(icon, size: 18, color: warn ? context.colors.caution : scheme.onPrimaryContainer),
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(fmtQty(kg, 'kg'), style: AppText.statValue.copyWith(color: scheme.onSurface)),
          ),
          Text(label, style: AppText.caption.copyWith(color: scheme.onSurfaceVariant)),
        ]),
      ),
    );
  }

  Widget _feeds(BuildContext context, FeedStore store) {
    final now = DateTime.now();
    final feeds = store.feeds; // lowest first
    return Panel(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(S.t('each_feed'), style: Theme.of(context).textTheme.titleMedium),
        for (final f in feeds) _row(context, f, now),
      ]),
    );
  }

  Widget _row(BuildContext context, FeedItem f, DateTime now) {
    final days = f.daysLeft(now);
    final low = f.isLow(now);
    final color = context.colors.forStock(low: low, days: days, fine: context.colors.good);
    final small = Theme.of(context).textTheme.bodySmall;
    final row = Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Picture(f.kind, size: 52),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(f.name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
              Text(f.fromField ? S.t('from_field') : S.line('${S.t('in_stock')}: ${fmtStock(f, now)}'), style: small),
              if (f.dailyUse > 0) Text(S.line('${S.t('need_today')}: ${fmtQty(f.dailyKg, 'kg')}'), style: small),
            ]),
          ),
          if (low) ...[Icon(Icons.warning_amber_rounded, color: color, size: 20), const SizedBox(width: 4)],
          if (days != null)
            Text(low ? fmtLeft(days) : S.f('n_days', {'d': days}),
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: color)),
        ]),
        if (days != null) ...[const SizedBox(height: 6), BarLine((days / kFullDays).clamp(0, 1).toDouble(), color: color)],
        if (low)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(children: [
              Icon(Icons.add_shopping_cart, color: context.colors.primary, size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(S.t('bought_btn'),
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: context.colors.primary)),
              ),
              Icon(Icons.chevron_right, color: context.colors.primary),
            ]),
          ),
      ]),
    );
    // A tap anywhere on a low feed opens the form for what was bought.
    return low ? InkWell(onTap: () => showBuySheet(context, f), child: row) : row;
  }

  Widget _addAnimals(BuildContext context) =>
      _button(S.t('add_animals'), main: true, onTap: () => openAddAnimal(context));

  Widget _stock(BuildContext context, FeedStore store) => _button(
        S.t('add_stock'),
        main: store.animals.isNotEmpty,
        // The setup page lists what the animals need, so it needs animals.
        onTap: () =>
            openScreen<Object?>(context, store.herd.isEmpty ? const FeedFormScreen() : const StockSetupScreen()),
      );

  /// The same button as on the other tabs. [main] is the step to do first.
  Widget _button(String text, {required bool main, required VoidCallback onTap}) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: main
            ? FilledButton.icon(onPressed: onTap, icon: const Icon(Icons.add), label: Text(text))
            : OutlinedButton.icon(onPressed: onTap, icon: const Icon(Icons.add), label: Text(text)),
      );
}
