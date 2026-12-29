import 'package:flutter/material.dart';

import '../../../screens/animals/add_animal_screen.dart' show AddAnimalScreen;
import '../../core/app_colors.dart';
import '../../core/strings.dart';
import '../../core/ui.dart';
import 'feed_constants.dart';
import 'feed_item.dart';
import 'animal_kinds.dart';
import 'feed_needs.dart';
import 'feed_service.dart';
import 'feed_store.dart';
import 'farm_animals.dart';
import 'stock_setup_screen.dart';
import 'store_view.dart';
import 'widgets/need_list.dart';
import 'widgets/picture.dart';

/// Animals are added on the team's own page, for the whole app at once.
Future<void> openAddAnimal(BuildContext context) => Navigator.push(
  context,
  MaterialPageRoute<void>(builder: (_) => const AddAnimalScreen()),
);

/// The animals of the farm, seen for the feed: how many of each kind, which
/// ones give milk, and what they need per day.
class HerdTab extends StatelessWidget {
  const HerdTab({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: StoreView(
      builder: (context, store) => PageBody(
        children: [
          const StoreProblem(),
          if (store.animals.isEmpty)
            EmptyState(
              icon: Icons.pets,
              title: S.t('no_animals_title'),
              text: S.t('no_animals_text'),
            )
          else
            NoteBox(S.t('herd_note'), icon: Icons.pets),
          const SizedBox(height: 12),
          const AmountsChanged(),
          for (final e in store.counts.entries)
            _kind(context, store, e.key, e.value),
          if (store.tooYoung > 0) ...[
            NoteBox(
              S.f('too_young', {
                'n': store.tooYoung,
                'm': FarmAnimal.milkFedMonths,
              }),
            ),
            const SizedBox(height: 12),
          ],
          if (store.herd.isNotEmpty) ...[
            Panel(
              color: context.colors.mist,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    S.t('farm_needs'),
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  NeedList(FeedNeeds.farm(store.herd)),
                ],
              ),
            ),
            if (store.dailyKg <= 0)
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                ),
                onPressed: () =>
                    openScreen<bool>(context, const StockSetupScreen()),
                icon: const Icon(Icons.inventory_2_outlined),
                label: Text(S.t('next_stock')),
              ),
            const SizedBox(height: 16),
            NoteBox(S.t('average_note')),
          ],
        ],
      ),
    ),
  );

  Widget _kind(BuildContext context, FeedStore store, String type, int count) {
    final milky = animalKindOf(type).givesMilk;
    final info = milky ? MilkInfo.of(type, store.milk) : null;
    void ask() => openScreen<void>(
      context,
      _MilkPage(type: type, count: count, info: info),
    );
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Picture(type, size: 56),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      S.t(type),
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    if (info != null)
                      Text(
                        info.milking > 0 && info.litres > 0
                            ? S.f('milk_line', {
                                'n': info.milking.clamp(0, count),
                                'm': fmtNum(info.litres),
                              })
                            : S.t('no_milk'),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                  ],
                ),
              ),
              Text(
                '$count',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: context.colors.primary,
                ),
              ),
            ],
          ),
          if (milky) ...[
            const SizedBox(height: 12),
            if (info == null)
              FilledButton.icon(
                onPressed: ask,
                icon: const Icon(Icons.water_drop_outlined),
                label: Text(S.t('job_milk')),
              )
            else
              OutlinedButton.icon(
                onPressed: ask,
                icon: const Icon(Icons.edit_outlined),
                label: Text(S.t('change_milk')),
              ),
          ],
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

/// The only thing the farmer tells here: how many give milk, and how much.
class _MilkPage extends StatefulWidget {
  final String type;
  final int count;
  final MilkInfo? info;
  const _MilkPage({required this.type, required this.count, this.info});
  @override
  State<_MilkPage> createState() => _MilkPageState();
}

class _MilkPageState extends State<_MilkPage> {
  late int _milking = (widget.info?.milking ?? widget.count)
      .clamp(0, widget.count)
      .toInt();
  late double _litres = (widget.info?.litres ?? 0) > 0
      ? widget.info!.litres
      : animalKindOf(widget.type).usualMilk;
  bool _saving = false;

  Future<void> _save() async {
    setState(() => _saving = true);
    final ok = await runSave(
      context,
      () => FeedService.instance.saveMilk(
        widget.type,
        _milking,
        _milking > 0 ? _litres : 0,
      ),
    );
    if (!mounted) return;
    ok ? Navigator.pop(context) : setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(S.line('${S.t(widget.type)}: ${widget.count}'))),
    body: PageBody(
      children: [
        Text(
          S.t('q_how_many_milk'),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 10),
        StepperRow(
          text: '$_milking / ${widget.count}',
          onLess: _milking > 0 ? () => setState(() => _milking--) : null,
          onMore: _milking < widget.count
              ? () => setState(() => _milking++)
              : null,
        ),
        if (_milking > 0) ...[
          FieldTitle(S.t('q_milk')),
          StepperRow(
            text: S.f('n_litre', {'n': fmtNum(_litres)}),
            onLess: _litres > 1 ? () => setState(() => _litres--) : null,
            onMore: _litres < 40 ? () => setState(() => _litres++) : null,
          ),
        ],
        const SizedBox(height: 20),
        Panel(
          color: context.colors.mist,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                S.t('these_need'),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 6),
              NeedList(
                FeedNeeds.farm([
                  if (_milking > 0)
                    HerdGroup(
                      type: widget.type,
                      count: _milking,
                      milkLitres: _litres,
                    ),
                  if (_milking < widget.count)
                    HerdGroup(
                      type: widget.type,
                      count: widget.count - _milking,
                    ),
                ]),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        SaveButton(saving: _saving, onPressed: _save),
      ],
    ),
  );
}
