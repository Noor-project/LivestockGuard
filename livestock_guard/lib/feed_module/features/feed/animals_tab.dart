import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../core/strings.dart';
import '../../core/ui.dart';
import 'feed_constants.dart';
import 'feed_item.dart';
import 'feed_mix.dart';
import 'feed_needs.dart';
import 'feed_service.dart';
import 'feed_store.dart';
import 'stock_setup_screen.dart';
import 'store_view.dart';
import 'widgets/need_list.dart';
import 'widgets/picture.dart';
import 'widgets/picture_grid.dart';

String animalName(HerdGroup g) => animalKindOf(g.type).key;

/// Step 1: the animals, and what each group needs per day.
class AnimalsTab extends StatelessWidget {
  const AnimalsTab({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        body: StoreView(
          builder: (context, store) => PageBody(children: [
            const StoreProblem(),
            if (store.herd.isEmpty)
              EmptyState(icon: Icons.pets, title: S.t('no_animals_title'), text: S.t('no_animals_text')),
            for (final g in store.herd) _group(context, g),
            OutlinedButton.icon(
              onPressed: () => showAnimalPage(context),
              icon: const Icon(Icons.add),
              label: Text(S.t('add_animals')),
            ),
            if (store.herd.isNotEmpty) ...[
              const SizedBox(height: 16),
              Panel(
                color: AppColors.mist,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(S.t('farm_needs'), style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 8),
                  NeedList(FeedNeeds.farm(store.herd)),
                ]),
              ),
              FilledButton.icon(
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(58)),
                onPressed: () => openScreen<bool>(context, const StockSetupScreen()),
                icon: const Icon(Icons.inventory_2_outlined),
                label: Text(S.t('next_stock')),
              ),
            ],
            const SizedBox(height: 16),
            NoteBox(S.t('average_note')),
          ]),
        ),
      );

  Widget _group(BuildContext context, HerdGroup g) => Panel(
        onTap: () => showAnimalPage(context, group: g),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Picture(g.type, size: 72),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${g.count} ${S.t(animalName(g))}', style: Theme.of(context).textTheme.titleLarge),
                if (animalKindOf(g.type).givesMilk)
                  Text(g.milkLitres > 0 ? S.f('milk_each', {'m': fmtNum(g.milkLitres)}) : S.t('no_milk'),
                      style: Theme.of(context).textTheme.bodySmall),
              ]),
            ),
            const Icon(Icons.edit_outlined, color: AppColors.primary),
          ]),
          const Divider(height: 24),
          NeedList(FeedNeeds.group(g)),
        ]),
      );
}

/// Add or edit animals. If daily amounts are already in use, offers new ones.
Future<void> showAnimalPage(BuildContext context, {HerdGroup? group}) async {
  final changed = await openScreen<bool>(context, _AnimalPage(group: group));
  final store = FeedStore.instance;
  if (changed != true || !context.mounted) return;
  if (store.herd.isEmpty || store.dailyKg <= 0 || store.followsNeed) return;
  final ok = await confirm(context, title: S.t('new_amount_q'), yes: S.t('yes'));
  if (ok && context.mounted) {
    await runSave(context, () => FeedService.instance.setDaily(store.feeds, store.needKg));
  }
}

class _AnimalPage extends StatefulWidget {
  final HerdGroup? group;
  const _AnimalPage({this.group});
  @override
  State<_AnimalPage> createState() => _AnimalPageState();
}

class _AnimalPageState extends State<_AnimalPage> {
  late AnimalKind _kind = widget.group == null ? kAnimalKinds.first : animalKindOf(widget.group!.type);
  late int _count = widget.group?.count ?? 1;
  late bool _milking = widget.group == null ? _kind.givesMilk : widget.group!.milkLitres > 0;
  late double _milk = _milking ? (widget.group?.milkLitres ?? _kind.usualMilk) : _kind.usualMilk;
  bool _saving = false;

  void _pick(AnimalKind k) => setState(() {
        _kind = k;
        _milking = k.givesMilk;
        _milk = k.usualMilk;
      });

  HerdGroup get _group => HerdGroup(
      id: widget.group?.id ?? '', type: _kind.key, count: _count, milkLitres: _kind.givesMilk && _milking ? _milk : 0);

  Future<void> _save() async {
    setState(() => _saving = true);
    final ok = await runSave(context, () => FeedService.instance.saveHerd(_group));
    if (!mounted) return;
    ok ? Navigator.pop(context, true) : setState(() => _saving = false);
  }

  Future<void> _delete() async {
    final ok = await confirm(context, title: S.t('remove_animals_q'), yes: S.t('delete_word'), danger: true);
    if (!ok || !mounted) return;
    final done = await runSave(context, () => FeedService.instance.deleteHerd(widget.group!.id));
    if (done && mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final name = S.t(_kind.key);
    return Scaffold(
      // The app bar brings the back arrow; going back saves nothing.
      appBar: AppBar(title: Text(S.t('add_animals'))),
      body: PageBody(children: [
      Text(S.t('q_animal'), style: Theme.of(context).textTheme.titleMedium),
      for (final e in kAnimalGroups.entries) ...[
        const SizedBox(height: 12),
        Text(S.t(e.key), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.primary)),
        const SizedBox(height: 6),
        PictureGrid(columns: 4, kinds: e.value, selected: _kind.key, onPick: (key) => _pick(animalKindOf(key))),
      ],
      if (_kind.key == 'bull' || _kind.key == 'buffalo_bull') ...[
        const SizedBox(height: 12),
        NoteBox(S.t('male_note')),
      ],
      if (_kind.key == 'calf' || _kind.key == 'buffalo_calf') ...[
        const SizedBox(height: 12),
        NoteBox(S.t('calf_note')),
      ],
      if (_kind.givesMilk) ...[
        FieldTitle(S.t('q_milking')),
        Wrap(spacing: 8, runSpacing: 8, children: [
          PickChip(label: S.t('milk_yes'), selected: _milking, onTap: () => setState(() => _milking = true)),
          PickChip(label: S.t('milk_no'), selected: !_milking, onTap: () => setState(() => _milking = false)),
        ]),
        if (_milking) ...[
          FieldTitle(S.t('q_milk')),
          StepperRow(
            text: S.f('n_litre', {'n': fmtNum(_milk)}),
            onLess: _milk > 1 ? () => setState(() => _milk = _milk - 1) : null,
            onMore: _milk < 40 ? () => setState(() => _milk = _milk + 1) : null,
          ),
        ],
      ],
      FieldTitle(S.t('q_count')),
      StepperRow(
        text: '$_count',
        onLess: _count > 1 ? () => setState(() => _count--) : null,
        onMore: () => setState(() => _count++),
      ),
      // Big farms should not have to tap a hundred times.
      Align(
        child: TextButton(
            onPressed: () => setState(() => _count += 10), child: const Text('+10', style: TextStyle(fontSize: 18))),
      ),
      const SizedBox(height: 8),
      Panel(
        color: AppColors.mist,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(_count == 1 ? S.f('one_needs', {'a': name}) : S.f('group_needs', {'n': _count, 'a': name}),
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 6),
          NeedList(FeedNeeds.group(_group)),
        ]),
      ),
      const SizedBox(height: 8),
      SaveButton(saving: _saving, onPressed: _save),
      if (widget.group != null)
        Center(
          child: TextButton.icon(
            onPressed: _saving ? null : _delete,
            icon: const Icon(Icons.delete_outline, color: AppColors.riskText),
            label: Text(S.t('delete_word'), style: const TextStyle(color: AppColors.riskText)),
          ),
        ),
    ]),
    );
  }
}
