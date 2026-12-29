import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../core/strings.dart';
import '../../core/ui.dart';
import 'feed_constants.dart';
import 'feed_item.dart';
import 'feed_service.dart';
import 'feed_store.dart';
import 'feed_text.dart';
import 'widgets/bag_weight.dart';
import 'widgets/buy_sheet.dart';
import 'widgets/date_row.dart';
import 'widgets/field_switch.dart';
import 'widgets/picture_grid.dart';

/// Add a feed, or edit one when [item] is given.
class FeedFormScreen extends StatefulWidget {
  final FeedItem? item;
  const FeedFormScreen({super.key, this.item});
  @override
  State<FeedFormScreen> createState() => _FeedFormScreenState();
}

class _FeedFormScreenState extends State<FeedFormScreen> {
  final _name = TextEditingController();
  final _stock = TextEditingController();
  final _dailyKg = TextEditingController();
  final _unitKg = TextEditingController(text: '1');

  String _kind = '';
  String _unit = ''; // empty until the farmer has chosen one
  bool _other = false;
  bool _saving = false;
  bool _stockTouched = false;
  DateTime _date = DateTime.now();
  bool _dateTouched = false;
  bool _fromField = false;
  double _shownKg = 1; // the bag weight in the box when the page was opened
  bool _dailyTouched = false;
  String? _nameError;
  String? _unitError;
  bool _noWeight = false;
  String? _dailyError;

  bool get _editing => widget.item != null;

  /// Only green fodder, or a feed of his own, can be cut fresh every day.
  bool get _canBeField => _other || _kind == 'green_fodder';
  bool get _field => _canBeField && _fromField;

  @override
  void initState() {
    super.initState();
    final it = widget.item;
    if (it == null) return;
    _name.text = it.name;
    _kind = it.kind;
    _other = it.kind.isEmpty;
    _unit = it.unit;
    _unitKg.text = bagKnown(it) ? fmtNum(bagKgOf(it)) : '';
    _shownKg = _kgPerUnit;
    _stock.text = fmtNum(it.stockNow(DateTime.now()) * it.kgPerUnit / _shownKg);
    _date = FeedStore.instance.addedOn(it) ?? DateTime.now();
    _fromField = it.fromField;
    _dailyKg.text = it.dailyUse > 0 ? fmtNum(it.dailyKg) : '';
  }

  @override
  void dispose() {
    _name.dispose();
    _stock.dispose();
    _dailyKg.dispose();
    _unitKg.dispose();
    super.dispose();
  }

  /// Another feed of the farm with this kind.
  FeedItem? _same(String kind) =>
      FeedStore.instance.feeds.where((f) => f.kind == kind && f.id != widget.item?.id).firstOrNull;

  /// A feed is kept once. Choosing it again leads to the one that is there, so
  /// the stock is never split in two.
  Future<void> _choose(FeedKind k) async {
    final old = _same(k.key);
    if (old == null) return _pick(k);
    final have = S.f('have_feed', {'f': old.name});
    if (_editing) {
      showNote(ScaffoldMessenger.of(context), have, bad: true);
      return;
    }
    final go = await confirm(context,
        title: have,
        text: old.fromField ? null : S.t('have_feed_text'),
        yes: S.t(old.fromField ? 'edit_feed' : 'bought_btn'));
    if (!go || !mounted) return;
    if (old.fromField) {
      await openScreen<void>(context, FeedFormScreen(item: old));
    } else {
      await showBuySheet(context, old);
    }
    if (mounted) Navigator.pop(context);
  }

  void _pick(FeedKind k) => setState(() {
        _kind = k.key;
        _other = false;
        _name.text = S.t(k.key);
        _nameError = null;
        _dailyError = null;
      });

  void _setUnit(String u) {
    _unit = u;
    _unitError = null;
    // The weight of a bag is asked, not guessed.
    _unitKg.text = hasOwnWeight(u) ? '' : fmtNum(kKgPerUnit[u] ?? 1);
    _noWeight = false;
  }

  double get _kgPerUnit {
    if (_unit.isEmpty || _unit == 'kg') return 1;
    if (_unit == 'ton') return 1000;
    final v = parseNum(_unitKg.text);
    return v > 0 ? v : (kKgPerUnit[_unit] ?? 1);
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    // Boxes show rounded numbers, so untouched values keep the exact ones.
    final kg = _editing && !_dailyTouched ? widget.item!.dailyKg : parseNum(_dailyKg.text);
    final twice = _other &&
        FeedStore.instance.feeds.any((f) => f.id != widget.item?.id && f.name.toLowerCase() == name.toLowerCase());
    final noWeight =
        !_field && hasOwnWeight(_unit) && parseNum(_unitKg.text) <= 0 && parseNum(_stock.text) > 0;
    setState(() {
      _noWeight = noWeight;
      _nameError = name.isEmpty ? S.t('name_needed') : (twice ? S.f('have_feed', {'f': name}) : null);
      _unitError = !_field && _unit.isEmpty ? S.t('unit_needed') : null;
      // The app can work out known feeds, but not the farmer's own feed.
      _dailyError = _other && kg <= 0 ? S.t('daily_needed') : null;
    });
    final problem = _nameError ?? _unitError ?? _dailyError ?? (noWeight ? S.t('choose_weight') : null);
    if (problem != null) {
      showNote(ScaffoldMessenger.of(context), problem, bad: true);
      return;
    }
    final unitChanged = _editing && (_unit != widget.item!.unit || _kgPerUnit != _shownKg);
    // Unit untouched: the stock stays in the weight it was kept in.
    final keepKg = _editing && !unitChanged ? widget.item!.kgPerUnit : _kgPerUnit;
    final written = !_editing || _stockTouched || unitChanged;
    if (written && !_field && kg > 0) {
      final days = (parseNum(_stock.text) * _kgPerUnit / kg).floor();
      if (!await amountIsRight(context, feed: name, days: days) || !mounted) return;
    }
    setState(() => _saving = true);
    final ok = await runSave(
      context,
      () => FeedService.instance.saveFeed(
        id: widget.item?.id,
        name: name,
        unit: _unit.isEmpty ? 'kg' : _unit, // from the field: no unit was asked
        kind: _kind,
        kgPerUnit: keepKg,
        bagKg: hasOwnWeight(_unit) ? parseNum(_unitKg.text) : _kgPerUnit, // 0: not told yet
        dailyUse: kg / keepKg,
        // Untouched: the exact stock of today, so a new daily amount starts today.
        stock: _field ? 0 : (written ? parseNum(_stock.text) * _kgPerUnit / keepKg : widget.item!.stockNow(DateTime.now())),
        fromField: _field,
        addedOn: !_field && (!_editing || _stockTouched || _dateTouched) ? _date : null,
      ),
    );
    if (!mounted) return;
    ok ? Navigator.pop(context) : setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(S.t(_editing ? 'edit_feed' : 'add_feed'))),
      body: PageBody(children: [
        Text(S.t('q_which'), style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 10),
        PictureGrid(
          kinds: [for (final k in kFeedCatalog) k.key],
          selected: _other ? null : _kind,
          onPick: (key) => _choose(feedKindOf(key)!),
        ),
        const SizedBox(height: 10),
        Wrap(children: [
          PickChip(
            label: S.t('other_feed'),
            icon: Icons.edit_outlined,
            selected: _other,
            onTap: () => setState(() {
              _other = true;
              _kind = '';
              _name.clear();
            }),
          ),
        ]),
        if (_other) ...[
          const SizedBox(height: 14),
          TextField(
            controller: _name,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(labelText: S.t('feed_name'), errorText: _nameError),
            onChanged: (_) => setState(() => _nameError = null),
          ),
        ],
        if (_canBeField) ...[
          const SizedBox(height: 16),
          FieldSwitch(value: _fromField, onChanged: (v) => setState(() => _fromField = v)),
        ],
        if (!_field) ..._stockPart(),
        SectionTitle(S.t('q_daily')),
        TextField(
          controller: _dailyKg,
          keyboardType: kNumberKeyboard,
          onChanged: (_) => setState(() {
            _dailyTouched = true;
            _dailyError = null;
          }),
          style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
          decoration: InputDecoration(
              suffixText: S.t('kg'),
              helperText: S.t(_other ? 'daily_own' : 'daily_hint'),
              helperMaxLines: 2,
              errorText: _dailyError),
        ),
        const SizedBox(height: 28),
        SaveButton(saving: _saving, onPressed: _save),
      ]),
    );
  }

  /// How much there is now, and since when.
  List<Widget> _stockPart() => [
        SectionTitle(S.t('q_have')),
        DropdownButtonFormField<String>(
          initialValue: kUnits.contains(_unit) ? _unit : null,
          isExpanded: true,
          dropdownColor: context.colors.card,
          style: Theme.of(context).textTheme.bodyLarge,
          hint: Text(S.t('choose_unit'), style: TextStyle(fontSize: 15, color: context.colors.muted)),
          decoration: InputDecoration(errorText: _unitError),
          items: [for (final u in kUnits) DropdownMenuItem<String>(value: u, child: Text(S.t(u)))],
          onChanged: (u) {
            if (u != null) setState(() => _setUnit(u));
          },
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _stock,
          keyboardType: kNumberKeyboard,
          onChanged: (_) => setState(() {
            _stockTouched = true;
            if (!_dateTouched) _date = DateTime.now();
          }),
          style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
          decoration: InputDecoration(suffixText: _unit.isEmpty ? null : S.t(_unit)),
        ),
        if (hasOwnWeight(_unit)) ...[
          const SizedBox(height: 14),
          BagWeight(
            key: ValueKey('$_kind $_unit'),
            unit: _unit,
            kg: parseNum(_unitKg.text),
            missing: _noWeight,
            onChanged: (v) => setState(() => _unitKg.text = v > 0 ? fmtNum(v) : ''),
          ),
        ],
        const SizedBox(height: 14),
        DateRow(
          date: _date,
          onChanged: (d) => setState(() {
            _date = d;
            _dateTouched = true;
          }),
        ),
      ];
}
