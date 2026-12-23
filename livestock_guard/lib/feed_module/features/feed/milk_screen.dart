import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../core/strings.dart';
import '../../core/ui.dart';
import 'feed_constants.dart';
import 'feed_mix.dart';
import 'feed_service.dart';
import 'feed_store.dart';
import 'feed_text.dart';
import 'store_view.dart';

/// Which feed gives more milk, and what to change for the whole farm.
class MilkScreen extends StatefulWidget {
  const MilkScreen({super.key});
  @override
  State<MilkScreen> createState() => _MilkScreenState();
}

class _MilkScreenState extends State<MilkScreen> {
  bool _busy = false;

  Future<void> _use(FeedStore store) async {
    setState(() => _busy = true);
    await runSave(context, () => FeedService.instance.setDaily(store.feeds, store.suggestedKg));
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(S.t('milk_title'))),
        body: StoreView(builder: (context, store) {
          final mix = store.mix;
          final ready = mix.milkNow > 0 && mix.farmKg.isNotEmpty;
          final buy = store.bestToBuy;
          final better = store.hasBetterMix;
          // Never promise less than what the animals already give.
          final possible = mix.milkPossible > mix.milkNow ? mix.milkPossible : mix.milkNow;
          return PageBody(children: [
            const StoreProblem(),
            if (mix.noRoughage)
              NoteBox(S.t('no_rough'),
                  icon: Icons.warning_amber_rounded, color: AppColors.riskText, background: AppColors.riskTint)
            else if (!ready)
              NoteBox(S.t('need_milk'))
            else ...[
              Panel(
                child: Row(children: [
                  Expanded(child: _number(context, S.t('now'), S.f('n_litre', {'n': fmtNum(mix.milkNow)}), AppColors.charcoal)),
                  const Icon(Icons.arrow_forward, color: AppColors.healthyText, size: 32),
                  const SizedBox(width: 12),
                  Expanded(
                      child: _number(context, S.t('possible'), S.f('up_to', {'n': fmtNum(possible)}), AppColors.healthyText)),
                ]),
              ),
              if (better)
                Panel(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(S.t('change_this'), style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),
                    for (final e in store.suggestedKg.entries)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 5),
                        child: Row(children: [
                          Expanded(child: Text(store.feedById(e.key)?.name ?? '', style: const TextStyle(fontSize: 17))),
                          Text(S.f('from_to', {'a': fmtNum(store.feedById(e.key)?.dailyKg ?? 0)})),
                          const SizedBox(width: 6),
                          Text(fmtQty(e.value, 'kg'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                        ]),
                      ),
                    const SizedBox(height: 12),
                    SaveButton(saving: _busy, label: S.t('use_mix'), onPressed: () => _use(store)),
                  ]),
                )
              else
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: NoteBox(S.t('mix_good'),
                      icon: Icons.check_circle, color: AppColors.healthyText, background: AppColors.healthyTint),
                ),
              if (buy != null)
                NoteBox(S.f('buy_this', {'f': S.t(buy.kind), 'n': fmtNum(buy.litres)}), icon: Icons.lightbulb_outline),
            ],
            SectionTitle(S.t('which_more')),
            _ranking(context, store),
            NoteBox(S.t('mix_needed')),
            const SizedBox(height: 10),
            NoteBox('${S.t('milk_note')} ${S.t('estimate')}'),
          ]);
        }),
      );

  Widget _number(BuildContext context, String label, String value, Color color) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: color)),
      ]);

  Widget _ranking(BuildContext context, FeedStore store) {
    final kinds = [...kFeedCatalog]..sort((a, b) => FeedMixer.milkPower(b).compareTo(FeedMixer.milkPower(a)));
    final have = store.kindsInStock;
    String word(double p) => S.t(p >= 0.95 ? 'p_top' : (p >= 0.5 ? 'p_high' : (p >= 0.2 ? 'p_mid' : 'p_low')));
    return Panel(
      child: Column(children: [
        for (final k in kinds)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 7),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(
                  child: Text(have.contains(k.key) ? S.t(k.key) : '${S.t(k.key)} (${S.t('not_have')})',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                ),
                Text(word(FeedMixer.milkPower(k)), style: Theme.of(context).textTheme.bodySmall),
              ]),
              const SizedBox(height: 5),
              BarLine(FeedMixer.milkPower(k)),
            ]),
          ),
      ]),
    );
  }
}
