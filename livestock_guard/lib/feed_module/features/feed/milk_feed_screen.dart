import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../core/strings.dart';
import '../../core/ui.dart';
import 'feed_constants.dart';
import 'store_view.dart';
import 'widgets/picture.dart';

/// Which feed helps the milk most, the strongest first. General estimates by
/// the energy in the dry feed; it changes no amounts.
class MilkFeedScreen extends StatelessWidget {
  const MilkFeedScreen({super.key});

  String _word(double power) =>
      S.t(power >= 0.95 ? 'p_top' : (power >= 0.5 ? 'p_high' : (power >= 0.2 ? 'p_mid' : 'p_low')));

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(S.t('milk_feed_title'))),
        body: StoreView(builder: (context, store) {
          final have = {for (final f in store.feeds) f.kind};
          final kinds = [...kFeedCatalog]..sort((a, b) => b.milkPower.compareTo(a.milkPower));
          return PageBody(children: [
            Text(S.t('which_more'), style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 10),
            Panel(child: Column(children: [for (final k in kinds) _row(context, k, have.contains(k.key))])),
            NoteBox(S.t('mix_needed'),
                icon: Icons.warning_amber_rounded, color: context.colors.risk, background: context.colors.riskTint),
            const SizedBox(height: 12),
            NoteBox(S.t('milk_note')),
          ]);
        }),
      );

  Widget _row(BuildContext context, FeedKind k, bool have) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(children: [
          Picture(k.key, size: 48),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(S.t(k.key), style: Theme.of(context).textTheme.titleMedium),
              Text(S.line('${_word(k.milkPower)}${have ? '' : ' (${S.t('not_have')})'}'),
                  style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 6),
              ExcludeSemantics(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: k.milkPower,
                    minHeight: 8,
                    color: context.colors.primary,
                    backgroundColor: context.colors.mist,
                  ),
                ),
              ),
            ]),
          ),
        ]),
      );
}
