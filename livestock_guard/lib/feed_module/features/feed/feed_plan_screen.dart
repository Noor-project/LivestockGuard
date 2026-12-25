import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../core/strings.dart';
import '../../core/ui.dart';
import 'animals_tab.dart';
import 'feed_constants.dart';
import 'feed_form_screen.dart';
import 'feed_item.dart';
import 'feed_needs.dart';
import 'feed_service.dart';
import 'feed_store.dart';
import 'feed_text.dart';
import 'milk_screen.dart';
import 'store_view.dart';
import 'widgets/need_list.dart';
import 'widgets/picture.dart';

/// Today's feed for the whole farm. The stock goes down by itself every day;
/// here the farmer only looks, or changes the amounts.
class FeedPlanScreen extends StatefulWidget {
  const FeedPlanScreen({super.key});
  @override
  State<FeedPlanScreen> createState() => _FeedPlanScreenState();
}

class _FeedPlanScreenState extends State<FeedPlanScreen> {
  bool _busy = false;
  Map<String, double>? _edit; // feed id -> kg, while the farmer changes amounts

  Future<bool> _run(Future<bool> Function() job) async {
    setState(() => _busy = true);
    final ok = await runSave(context, job);
    if (mounted) setState(() => _busy = false);
    return ok;
  }

  Future<void> _saveAmounts(FeedStore store, Map<String, double> kg) async {
    final ok = await _run(() => FeedService.instance.setDaily(store.feeds, kg));
    if (ok && mounted) setState(() => _edit = null);
  }

  void _step(String id, int direction) {
    final now = _edit![id] ?? 0;
    final by = now >= 100 ? 5.0 : (now >= 10 ? 1.0 : 0.5);
    final next = now + direction * by;
    setState(() => _edit![id] = next > 0 ? next : 0);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(S.t('todays_feed'))),
        body: StoreView(builder: (context, store) {
          if (store.feeds.isEmpty) {
            return PageBody(children: [
              const StoreProblem(),
              EmptyState(
                icon: Icons.grass,
                title: S.t('no_feed_title'),
                text: S.t('no_feed_text'),
                action: FilledButton(
                    onPressed: () => openScreen<void>(context, const FeedFormScreen()), child: Text(S.t('add_feed'))),
              ),
            ]);
          }
          final suggested = store.needKg;
          final nothingSet = store.feeds.every((f) => f.dailyUse <= 0);
          if (nothingSet && store.herd.isEmpty) {
            return PageBody(children: [
              const StoreProblem(),
              EmptyState(
                icon: Icons.pets,
                title: S.t('no_animals_title'),
                text: S.t('need_animals'),
                action: FilledButton(onPressed: () => showAnimalPage(context), child: Text(S.t('add_animals'))),
              ),
            ]);
          }
          double kgOf(FeedItem f) => _edit?[f.id] ?? (nothingSet ? (suggested[f.id] ?? 0) : f.dailyKg);
          final mix = store.mix;
          return PageBody(children: [
            const StoreProblem(),
            Text(S.t('plan_title'), style: Theme.of(context).textTheme.headlineSmall),
            Text(S.f('plan_sub', {'n': store.feeds.length}), style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 14),
            if (mix.noRoughage) ...[
              NoteBox(S.t('no_rough'),
                  icon: Icons.warning_amber_rounded, color: AppColors.riskText, background: AppColors.riskTint),
              const SizedBox(height: 14),
            ],
            for (final f in store.feeds) _row(context, f, kgOf(f)),
            if (_edit != null) ...[
              SaveButton(saving: _busy, onPressed: () => _saveAmounts(store, _edit!)),
              const SizedBox(height: 10),
              OutlinedButton(onPressed: _busy ? null : () => setState(() => _edit = null), child: Text(S.t('cancel'))),
            ] else ...[
              if (nothingSet)
                SaveButton(
                    saving: _busy,
                    label: S.t('use_amount'),
                    onPressed: suggested.isEmpty ? () => showNote(ScaffoldMessenger.of(context), S.t('no_rough'), bad: true)
                        : () => _saveAmounts(store, suggested))
              else
                NoteBox(S.t('auto_note'),
                    icon: Icons.autorenew, color: AppColors.healthyText, background: AppColors.healthyTint),
              const SizedBox(height: 10),
              OutlinedButton(
                onPressed: _busy ? null : () => setState(() => _edit = {for (final f in store.feeds) f.id: kgOf(f)}),
                child: Text(S.t('change_amount')),
              ),
              const SizedBox(height: 14),
              if (!nothingSet && store.hasBetterMix && mix.milkPossible > mix.milkNow + 1)
                Panel(
                  color: AppColors.healthyTint,
                  onTap: () => openScreen<void>(context, const MilkScreen()),
                  child: Row(children: [
                    const Icon(Icons.trending_up, color: AppColors.healthyText, size: 30),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text('${S.t('milk_title')}: ${S.f('up_to', {'n': fmtNum(mix.milkPossible)})}',
                          style: const TextStyle(color: AppColors.healthyText, fontSize: 17, fontWeight: FontWeight.w800)),
                    ),
                    const Icon(Icons.chevron_right, color: AppColors.healthyText),
                  ]),
                ),
              // The split is only right while the farm uses the worked out amounts.
              if (store.herd.isNotEmpty && (nothingSet || store.followsNeed)) _split(context, store),
              const SizedBox(height: 4),
              NoteBox(S.t('estimate')),
            ],
          ]);
        }),
      );

  Widget _row(BuildContext context, FeedItem f, double kg) => Panel(
        child: Column(children: [
          Row(children: [
            Picture(f.kind),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(f.name, style: Theme.of(context).textTheme.titleMedium),
                if (f.kind.isNotEmpty) Text(S.t('why_${f.kind}'), style: Theme.of(context).textTheme.bodySmall),
              ]),
            ),
            if (_edit == null)
              Text(fmtQty(kg, 'kg'),
                  style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800, color: AppColors.primary)),
          ]),
          if (_edit != null) ...[
            const SizedBox(height: 12),
            StepperRow(
              text: fmtQty(kg, 'kg'),
              onLess: kg > 0 ? () => _step(f.id, -1) : null,
              onMore: () => _step(f.id, 1),
            ),
          ],
        ]),
      );

  Widget _split(BuildContext context, FeedStore store) => Panel(
        padding: EdgeInsets.zero,
        child: ExpansionTile(
          shape: const Border(),
          leading: const Icon(Icons.pets, color: AppColors.primary),
          title: Text(S.t('one_gets'), style: Theme.of(context).textTheme.titleMedium),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final g in store.herd)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(S.t(animalName(g)), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                  Text([
                    for (final e in FeedNeeds.fit(FeedNeeds.one(g), {for (final f in store.feeds) f.kind}).entries)
                      '${S.t(e.key)} ${NeedList.text(e.value)}',
                  ].join(', ')),
                ]),
              ),
          ],
        ),
      );
}
