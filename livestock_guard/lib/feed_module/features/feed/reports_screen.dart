import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../core/strings.dart';
import '../../core/ui.dart';
import 'feed_constants.dart';
import 'feed_item.dart';
import 'feed_text.dart';
import 'store_view.dart';

/// Money spent this month, and what was given in the last 7 days.
class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});
  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  String? _feedId;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(S.t('reports'))),
        body: StoreView(builder: (context, store) {
          store.needUsage();
          final now = DateTime.now();
          final month = store.purchasesIn(now).toList();
          final total = store.costIn(now);
          final last = store.costIn(DateTime(now.year, now.month - 1));
          final unpriced = month.where((p) => p.pricePerUnit <= 0).length;
          final byFeed = <String, double>{};
          for (final p in month) {
            if (p.cost > 0) byFeed[p.feedItemId] = (byFeed[p.feedItemId] ?? 0) + p.cost;
          }
          final rows = byFeed.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
          final chosen = store.feedById(_feedId ?? '') ?? (store.feeds.isEmpty ? null : store.feeds.first);
          return PageBody(children: [
            Panel(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(S.t('month_cost'), style: Theme.of(context).textTheme.bodyMedium),
                Text(fmtMoney(total),
                    style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w800, color: AppColors.primary)),
                if (last > 0) Text('${S.t('last_month')}: ${fmtMoney(last)}', style: Theme.of(context).textTheme.bodySmall),
              ]),
            ),
            if (unpriced > 0) NoteBox(S.f('no_price_n', {'n': unpriced})),
            SectionTitle(S.t('cost_by_feed')),
            if (rows.isEmpty) Text(S.t('no_cost')),
            for (final e in rows)
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Expanded(
                      child: Text(store.feedById(e.key)?.name ?? S.t('removed_feed'),
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                    ),
                    Text(fmtMoney(e.value), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                  ]),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: e.value / total, minHeight: 12, color: AppColors.primary, backgroundColor: AppColors.mist),
                  ),
                ]),
              ),
            if (chosen != null) ...[
              SectionTitle(S.t('last_7')),
              Wrap(spacing: 8, runSpacing: 8, children: [
                for (final f in store.feeds)
                  PickChip(label: f.name, selected: f.id == chosen.id, onTap: () => setState(() => _feedId = f.id)),
              ]),
              const SizedBox(height: 14),
              Panel(child: _WeekBars(item: chosen, usage: store.usage)),
            ],
          ]);
        }),
      );
}

/// Seven bars in kg, with a line at the daily plan.
class _WeekBars extends StatelessWidget {
  final FeedItem item;
  final List<FeedEntry> usage;
  const _WeekBars({required this.item, required this.usage});

  static const _height = 140.0;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final days = [for (var i = 6; i >= 0; i--) DateTime(now.year, now.month, now.day - i)];
    final kg = [
      for (final d in days)
        usage.where((e) => e.feedItemId == item.id && sameDay(e.date, d)).fold<double>(0, (s, e) => s + e.quantity) * item.kgPerUnit,
    ];
    final plan = item.dailyKg;
    var top = plan;
    for (final v in kg) {
      if (v > top) top = v;
    }
    if (top <= 0) return Text(S.t('no_history'));
    final overLine = plan * 1.1;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        for (final v in kg)
          Expanded(
            child: Text(v > 0 ? fmtNum(v >= 10 ? v.round() : v) : '-',
                textAlign: TextAlign.center, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
          ),
      ]),
      const SizedBox(height: 6),
      SizedBox(
        height: _height,
        child: Stack(children: [
          Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            for (final v in kg)
              Expanded(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 5),
                  height: _height * v / top,
                  decoration: BoxDecoration(
                    color: plan > 0 && v > overLine ? AppColors.accent : AppColors.primary,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                  ),
                ),
              ),
          ]),
          if (plan > 0)
            Positioned(
              left: 0,
              right: 0,
              bottom: (_height * plan / top - 2).clamp(0.0, _height - 2).toDouble(),
              child: Container(height: 2, color: AppColors.charcoal),
            ),
        ]),
      ),
      const SizedBox(height: 6),
      Row(children: [
        for (final d in days)
          Expanded(child: Text(S.t('d${d.weekday}'), textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall)),
      ]),
      if (plan > 0) ...[
        const SizedBox(height: 10),
        Text(S.f('plan_line', {'q': fmtQty(plan, 'kg')}), style: Theme.of(context).textTheme.bodySmall),
      ],
    ]);
  }
}
