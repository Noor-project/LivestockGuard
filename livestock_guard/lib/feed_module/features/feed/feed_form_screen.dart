import 'package:flutter/material.dart';
import '../../core/strings.dart';
import '../../core/ui.dart';
import 'feed_constants.dart';
import 'feed_item.dart';
import 'feed_service.dart';
import 'widgets/bag_weight.dart';
import 'widgets/need_list.dart';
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
  String _unit = 'kg';
  bool _other = false;
  int _warn = kDefaultWarnDays;
  bool _saving = false;
  bool _stockTouched = false;
  bool _dailyTouched = false;
  String? _nameError;
  String? _dailyError;

  bool get _editing => widget.item != null;

  @override
  void initState() {
    super.initState();
    final it = widget.item;
    if (it == null) return;
    _name.text = it.name;
    _kind = it.kind;
    _other = it.kind.isEmpty;
    _unit = it.unit;
    _unitKg.text = fmtNum(it.kgPerUnit);
    _stock.text = fmtNum(it.stockNow(DateTime.now()));
    _dailyKg.text = it.dailyUse > 0 ? fmtNum(it.dailyKg) : '';
    _warn = it.warnDays;
  }

  @override
  void dispose() {
    _name.dispose();
    _stock.dispose();
    _dailyKg.dispose();
    _unitKg.dispose();
    super.dispose();
  }

  void _pick(FeedKind k) => setState(() {
        _kind = k.key;
        _other = false;
        _name.text = S.t(k.key);
        final usual = usualUnit(k.key);
        _unit = usual.unit;
        _unitKg.text = fmtNum(usual.kg);
        _nameError = null;
        _dailyError = null;
      });

  void _setUnit(String u) {
    _unit = u;
    _unitKg.text = fmtNum(kKgPerUnit[u] ?? 1);
  }

  double get _kgPerUnit {
    if (_unit == 'kg') return 1;
    if (_unit == 'ton') return 1000;
    final v = parseNum(_unitKg.text);
    return v > 0 ? v : (kKgPerUnit[_unit] ?? 1);
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    // Boxes show rounded numbers, so untouched values keep the exact ones.
    final kg = _editing && !_dailyTouched ? widget.item!.dailyKg : parseNum(_dailyKg.text);
    setState(() {
      _nameError = name.isEmpty ? S.t('name_needed') : null;
      // The app can work out known feeds, but not the farmer's own feed.
      _dailyError = _other && kg <= 0 ? S.t('daily_needed') : null;
    });
    final noWeight = hasOwnWeight(_unit) && parseNum(_unitKg.text) <= 0;
    final problem = _nameError ?? _dailyError ?? (noWeight ? S.t('write_weight') : null);
    if (problem != null) {
      showNote(ScaffoldMessenger.of(context), problem, bad: true);
      return;
    }
    setState(() => _saving = true);
    final unitChanged = _editing && (_unit != widget.item!.unit || _kgPerUnit != widget.item!.kgPerUnit);
    final ok = await runSave(
      context,
      () => FeedService.instance.saveFeed(
        id: widget.item?.id,
        name: name,
        unit: _unit,
        kind: _kind,
        kgPerUnit: _kgPerUnit,
        dailyUse: kg / _kgPerUnit,
        warnDays: _warn,
        // Untouched: the exact stock of today, so a new daily amount starts today.
        stock: !_editing || _stockTouched || unitChanged ? parseNum(_stock.text) : widget.item!.stockNow(DateTime.now()),
      ),
    );
    if (!mounted) return;
    ok ? Navigator.pop(context) : setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    final unit = S.t(_unit);
    return Scaffold(
      appBar: AppBar(title: Text(S.t(_editing ? 'edit_feed' : 'add_feed'))),
      body: PageBody(children: [
        Text(S.t('q_which'), style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 10),
        PictureGrid(
          kinds: [for (final k in kFeedCatalog) k.key],
          selected: _other ? null : _kind,
          onPick: (key) => _pick(feedKindOf(key)!),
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
        SectionTitle(S.t('q_have')),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final u in kUnits) PickChip(label: S.t(u), selected: _unit == u, onTap: () => setState(() => _setUnit(u))),
        ]),
        const SizedBox(height: 12),
        TextField(
          controller: _stock,
          keyboardType: kNumberKeyboard,
          onChanged: (_) => _stockTouched = true,
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
          decoration: InputDecoration(suffixText: unit),
        ),
        if (hasOwnWeight(_unit)) ...[
          const SizedBox(height: 14),
          BagWeight(
            key: ValueKey('$_kind $_unit'),
            unit: _unit,
            kg: parseNum(_unitKg.text),
            onChanged: (v) => setState(() => _unitKg.text = v > 0 ? fmtNum(v) : ''),
          ),
        ],
        SectionTitle(S.t('q_daily')),
        TextField(
          controller: _dailyKg,
          keyboardType: kNumberKeyboard,
          onChanged: (_) => setState(() {
            _dailyTouched = true;
            _dailyError = null;
          }),
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
          decoration: InputDecoration(
              suffixText: S.t('kg'),
              helperText: S.t(_other ? 'daily_own' : 'daily_hint'),
              helperMaxLines: 2,
              errorText: _dailyError),
        ),
        SectionTitle(S.t('q_warn')),
        StepperRow(
          text: S.f('n_days', {'d': _warn}),
          onLess: _warn > kMinWarnDays ? () => setState(() => _warn--) : null,
          onMore: _warn < kMaxWarnDays ? () => setState(() => _warn++) : null,
        ),
        const SizedBox(height: 8),
        Text(S.t('warn_tip'), style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 28),
        SaveButton(saving: _saving, onPressed: _save),
      ]),
    );
  }
}
