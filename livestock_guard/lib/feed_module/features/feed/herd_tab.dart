import 'package:flutter/material.dart';

import '../../../screens/animals/add_animal_screen.dart' show AddAnimalScreen;
import '../../core/app_colors.dart';
import '../../core/strings.dart';
import '../../core/ui.dart';
import 'feed_constants.dart';
import 'animal_kinds.dart';
import 'feed_service.dart';
import 'feed_store.dart';
import 'farm_animals.dart';
import 'milk_feed_screen.dart';
import 'store_view.dart';
import 'widgets/picture.dart';

/// Animals are added on the team's own page, for the whole app at once.
Future<void> openAddAnimal(BuildContext context) => Navigator.push(
  context,
  MaterialPageRoute<void>(builder: (_) => const AddAnimalScreen()),
);

/// The "Milk" part: every cow and buffalo by its name, and how much it gives.
/// A new animal is at the top until the farmer has answered for it. Bulls and
/// calves are counted for the feed, but have no place here.
class HerdTab extends StatelessWidget {
  const HerdTab({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: StoreView(
      builder: (context, store) {
        final all = milkAnimals(store.animals, DateTime.now());
        final told = [
          for (final a in all)
            if (MilkInfo.ofAnimal(a, store.milk) case final info?) (a, info),
        ];
        final untold = [
          for (final a in all)
            if (MilkInfo.ofAnimal(a, store.milk) == null) a,
        ];
        return PageBody(
          children: [
            const StoreProblem(),
            if (store.animals.isEmpty)
              EmptyState(
                icon: Icons.pets,
                title: S.t('no_animals_title'),
                text: S.t('no_animals_text'),
              )
            else if (all.isEmpty)
              EmptyState(
                icon: Icons.water_drop_outlined,
                title: S.t('no_milky_title'),
                text: S.t('no_milky_text'),
              )
            else
              NoteBox(S.t('herd_note'), icon: Icons.pets),
            const SizedBox(height: 12),
            const AmountsChanged(),
            for (final a in untold)
              _AskMilk(key: ValueKey(a.id), animal: a, store: store),
            if (told.isNotEmpty)
              Panel(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Column(
                  children: [
                    for (final (i, (a, info)) in told.indexed) ...[
                      if (i > 0)
                        Divider(
                          height: 1,
                          indent: 16,
                          endIndent: 16,
                          color: context.colors.border,
                        ),
                      _row(context, a, info),
                    ],
                  ],
                ),
              ),
            if (all.isNotEmpty)
              OutlinedButton.icon(
                onPressed: () =>
                    openScreen<void>(context, const MilkFeedScreen()),
                icon: const Icon(Icons.bar_chart),
                label: Text(S.t('which_more')),
              ),
          ],
        );
      },
    ),
  );

  Widget _row(BuildContext context, FarmAnimal a, MilkInfo info) {
    final gives = info.milking > 0 && info.litres > 0;
    return InkWell(
      onTap: () => openSheet<void>(
        context,
        _MilkSheet(animal: a, litres: info.litres, told: true),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Expanded(child: _Who(a)),
            const SizedBox(width: 8),
            Text(
              gives
                  ? S.f('n_litre', {'n': fmtNum(info.litres)})
                  : S.t('no_milk'),
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: gives ? context.colors.primary : context.colors.muted,
              ),
            ),
            const SizedBox(width: 6),
            Icon(Icons.edit_outlined, size: 20, color: context.colors.primary),
          ],
        ),
      ),
    );
  }
}

String _nameOf(FarmAnimal a) => a.name.trim().isEmpty ? a.tag : a.name.trim();

/// Picture, name, and "BF_0999, Buffalo" under it.
class _Who extends StatelessWidget {
  final FarmAnimal a;
  const _Who(this.a);

  @override
  Widget build(BuildContext context) {
    final kind = a.feedKind(DateTime.now()) ?? '';
    return Row(
      children: [
        Picture(kind, size: 48),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_nameOf(a), style: Theme.of(context).textTheme.titleMedium),
              Text(
                S.line([S.latin(a.tag), S.t(kind)].join(', ')),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// "Does it give milk?" Yes / No, for an animal that is not told yet.
class _AskMilk extends StatefulWidget {
  final FarmAnimal animal;
  final FeedStore store;
  const _AskMilk({super.key, required this.animal, required this.store});
  @override
  State<_AskMilk> createState() => _AskMilkState();
}

class _AskMilkState extends State<_AskMilk> {
  bool _saving = false;

  Future<void> _no(String kind) async {
    setState(() => _saving = true);
    await runSave(
      context,
      () => FeedService.instance.saveMilk(widget.animal, kind, 0),
    );
    if (mounted) setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    final kind = widget.animal.feedKind(DateTime.now()) ?? '';
    // What he wrote for the whole kind before is the first guess.
    final before = MilkInfo.ofKind(kind, widget.store.milk)?.litres ?? 0;
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Who(widget.animal),
          const SizedBox(height: 12),
          // Its age is not known, so a calf cannot be left out by itself.
          if (widget.animal.birth == null) ...[
            Text(
              S.t('no_birth'),
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 10),
          ],
          Text(
            S.t('q_gives_milk'),
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: FilledButton(
                  onPressed: _saving
                      ? null
                      : () => openSheet<void>(
                          context,
                          _MilkSheet(animal: widget.animal, litres: before),
                        ),
                  child: Text(S.t('yes')),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton(
                  onPressed: _saving ? null : () => _no(kind),
                  child: Text(S.t('no')),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// "The animals changed. Use the new daily amounts?" Yes / No. Shows nothing
/// while the amounts still fit the animals.
class AmountsChanged extends StatelessWidget {
  const AmountsChanged({super.key});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: FeedStore.instance,
    builder: (context, _) {
      final store = FeedStore.instance;
      if (!store.amountsOutdated) return const SizedBox.shrink();
      return Panel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              S.t('new_amount_q'),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: () => runSave(
                      context,
                      () => FeedService.instance.setDaily(
                        store.feeds,
                        store.needKg,
                      ),
                    ),
                    child: Text(S.t('yes')),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton(
                    onPressed: store.keepAmounts,
                    child: Text(S.t('no')),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    },
  );
}

/// How many litres one animal gives per day.
class _MilkSheet extends StatefulWidget {
  final FarmAnimal animal;
  final double litres; // 0: not known, the usual milk of its kind is shown
  final bool told;
  const _MilkSheet({
    required this.animal,
    required this.litres,
    this.told = false,
  });
  @override
  State<_MilkSheet> createState() => _MilkSheetState();
}

class _MilkSheetState extends State<_MilkSheet> {
  late final String _kind = widget.animal.feedKind(DateTime.now()) ?? '';
  late double _litres = widget.litres > 0
      ? widget.litres
      : animalKindOf(_kind).usualMilk;
  bool _saving = false;

  Future<void> _save(double litres) async {
    setState(() => _saving = true);
    final ok = await runSave(
      context,
      () => FeedService.instance.saveMilk(widget.animal, _kind, litres),
    );
    if (!mounted) return;
    ok ? Navigator.pop(context) : setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) => SheetBody(
    title: _nameOf(widget.animal),
    children: [
      Text(S.t('q_milk'), style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 12),
      StepperRow(
        text: S.f('n_litre', {'n': fmtNum(_litres)}),
        onLess: _litres > 1 ? () => setState(() => _litres--) : null,
        onMore: _litres < 40 ? () => setState(() => _litres++) : null,
      ),
      const SizedBox(height: 24),
      SaveButton(saving: _saving, onPressed: () => _save(_litres)),
      if (widget.told) ...[
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            onPressed: _saving ? null : () => _save(0),
            child: Text(S.t('gives_none')),
          ),
        ),
      ],
    ],
  );
}
