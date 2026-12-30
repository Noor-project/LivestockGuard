import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../core/strings.dart';
import '../../core/ui.dart';
import 'farm_animals.dart';
import 'feed_form_screen.dart';
import 'feed_item.dart';
import 'feed_service.dart';
import 'feed_store.dart';
import 'feed_text.dart';
import 'herd_tab.dart';
import 'store_view.dart';
import 'widgets/join_card.dart';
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
    if (!ok) return;
    store.keepAmounts();
    if (mounted) setState(() => _edit = null);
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
                action: FilledButton(onPressed: () => openAddAnimal(context), child: Text(S.t('add_animals'))),
              ),
            ]);
          }
          double kgOf(FeedItem f) => _edit?[f.id] ?? (nothingSet ? (suggested[f.id] ?? 0) : f.dailyKg);
          return PageBody(children: [
            const StoreProblem(),
            Text(S.t('plan_title'), style: Theme.of(context).textTheme.headlineSmall),
            Text(S.f('plan_sub', {'n': store.feeds.length}), style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 14),
            if (_edit == null) JoinCard(store),
            if (store.noRoughage) ...[
              NoteBox(S.t('no_rough'),
                  icon: Icons.warning_amber_rounded, color: context.colors.risk, background: context.colors.riskTint),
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
                    icon: Icons.autorenew, color: context.colors.good, background: context.colors.goodTint),
              const SizedBox(height: 10),
              // Shows them first; they count after "Save".
              if (!nothingSet && !store.followsNeed) ...[
                FilledButton(
                  onPressed: _busy
                      ? null
                      : () => setState(() => _edit = {for (final f in store.feeds) f.id: suggested[f.id] ?? f.dailyKg}),
                  child: Text(S.t('use_need')),
                ),
                const SizedBox(height: 10),
              ],
              OutlinedButton(
                onPressed: _busy ? null : () => setState(() => _edit = {for (final f in store.feeds) f.id: kgOf(f)}),
                child: Text(S.t('change_amount')),
              ),
              const SizedBox(height: 16),
              NoteBox(S.t('estimate')),
              if (store.tooYoung > 0) ...[
                const SizedBox(height: 12),
                NoteBox(S.f('too_young', {'n': store.tooYoung, 'm': FarmAnimal.milkFedMonths})),
              ],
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
              child: Text(f.name, style: Theme.of(context).textTheme.titleMedium),
            ),
            if (_edit == null)
              Text(fmtQty(kg, 'kg'),
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: context.colors.primary)),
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
}
