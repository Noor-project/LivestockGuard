import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../core/strings.dart';
import '../../core/ui.dart';
import 'farm_animals.dart';
import 'feed_constants.dart';
import 'feed_item.dart';
import 'feed_needs.dart';
import 'feed_plan_screen.dart';
import 'feed_store.dart';
import 'feed_text.dart';
import 'herd_tab.dart';
import 'store_view.dart';
import 'widgets/picture.dart';

/// Behind the card "Required feed for today": how much goes in front of each
/// animal. The feeds one by one are already in the list "Give today".
class EachAnimalScreen extends StatelessWidget {
  const EachAnimalScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(S.t('each_title'))),
        body: StoreView(builder: (context, store) {
          final herd = store.herd;
          // No daily amounts yet: the plain need, as on the card.
          final given = store.dailyKg > 0;
          final rations = given ? FeedNeeds.share(herd, store.feeds) : [for (final g in herd) FeedNeeds.one(g)];
          final need = FeedNeeds.farm(herd).values.fold<double>(0, (total, kg) => total + kg);
          return PageBody(children: [
            const StoreProblem(),
            if (herd.isEmpty)
              EmptyState(
                icon: Icons.pets,
                title: S.t('no_animals_title'),
                text: S.t('need_animals'),
                action: FilledButton(onPressed: () => openAddAnimal(context), child: Text(S.t('add_animals'))),
              )
            else ...[
              for (final (i, g) in herd.indexed) _animal(context, store, g, rations[i]),
              _total(context, given ? store.dailyKg : need),
            ],
            if (store.feeds.isNotEmpty)
              OutlinedButton(
                onPressed: () => openScreen<void>(context, const FeedPlanScreen()),
                child: Text(S.t('change_daily')),
              ),
            if (store.tooYoung > 0) ...[
              const SizedBox(height: 16),
              NoteBox(S.f('too_young', {'n': store.tooYoung, 'm': FarmAnimal.milkFedMonths})),
            ],
          ]);
        }),
      );

  /// "3 cows, 10 litres of milk each: 42 kg each", and the feeds in it.
  /// One animal is shown by its own name and photo, more of them in a row below.
  /// [ration] is for one animal: feed id (or kind) -> kg.
  Widget _animal(BuildContext context, FeedStore store, HerdGroup g, Map<String, double> ration) {
    final many = g.count > 1;
    final small = Theme.of(context).textTheme.bodySmall;
    final kg = fmtKg(ration.values.fold<double>(0, (total, kg) => total + kg));
    final who = [for (final a in store.animals) if (g.ids.contains(a.id)) a];
    final one = !many && who.length == 1 ? who.first : null;
    final parts = [
      for (final MapEntry(key: id, value: kg) in ration.entries)
        if (kg >= 0.05) '${_short(store.feedById(id)?.name ?? S.t(id))} ${fmtNum(kg)}',
    ];
    return Panel(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Picture(g.type, size: 48, photo: one?.photo ?? ''),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(one?.called ?? S.line('${g.count} ${S.t(many ? '${g.type}_many' : g.type)}'),
                  style: Theme.of(context).textTheme.titleMedium),
              if (one != null) Text(S.t(g.type), style: small),
              if (g.milkLitres > 0)
                Text(S.f(many ? 'milk_each' : 'milk_one', {'n': fmtNum(g.milkLitres)}), style: small),
            ]),
          ),
          const SizedBox(width: 8),
          Text(many ? S.f('kg_each', {'q': kg}) : kg,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: context.colors.primary)),
        ]),
        const SizedBox(height: 10),
        if (many) ...[_faces(context, g, who), const SizedBox(height: 10)],
        Text(S.line(parts.join(' · ')), style: small),
      ]),
    );
  }

  static const _mostFaces = 8;

  /// Photo and name of every animal in the group; a big group ends with "+12".
  Widget _faces(BuildContext context, HerdGroup g, List<FarmAnimal> who) {
    final small = Theme.of(context).textTheme.bodySmall;
    return Wrap(spacing: 12, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
      for (final a in who.take(_mostFaces))
        Row(mainAxisSize: MainAxisSize.min, children: [
          Picture(g.type, size: 32, photo: a.photo),
          const SizedBox(width: 6),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 110),
            child: Text(a.called, maxLines: 1, overflow: TextOverflow.ellipsis, style: small),
          ),
        ]),
      if (who.length > _mostFaces) Text(S.latin('+${who.length - _mostFaces}'), style: small),
    ]);
  }

  /// "Wheat straw (Bhusa)" -> "Wheat straw", so the line stays short.
  String _short(String name) => name.split(' (').first;

  /// The same number as on the card.
  Widget _total(BuildContext context, double kg) => Panel(
        color: context.colors.mist,
        child: Row(children: [
          Expanded(
            child: Text(S.t('total_today'),
                style: Theme.of(context).textTheme.titleMedium?.copyWith(color: context.colors.onMist)),
          ),
          Text(fmtQty(kg, 'kg'),
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: context.colors.onMist)),
        ]),
      );
}
