import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../core/strings.dart';
import '../../core/ui.dart';
import 'feed_constants.dart';
import 'feed_item.dart';
import 'feed_needs.dart';
import 'feed_service.dart';
import 'feed_store.dart';
import 'feed_text.dart';
import 'widgets/bag_weight.dart';
import 'widgets/date_row.dart';
import 'widgets/field_switch.dart';
import 'widgets/picture.dart';
import 'widgets/unit_menu.dart';

/// Step 2: the need is known from the animals. The farmer only writes what he
/// has and sees at once how many days it lasts.
class StockSetupScreen extends StatefulWidget {
  const StockSetupScreen({super.key});
  @override
  State<StockSetupScreen> createState() => _StockSetupScreenState();
}

class _Line {
  final String kind;
  final double needKg;
  final FeedItem? old;
  String unit; // empty until the farmer has chosen one
  double kgPerUnit; // of a bag: 0 until the farmer has told it
  final TextEditingController stock;
  bool fromField;
  _Line(this.kind, this.needKg, this.old, this.unit, this.kgPerUnit, this.stock, this.fromField);
}

class _StockSetupScreenState extends State<StockSetupScreen> {
  late final List<_Line> _lines;
  DateTime _date = DateTime.now();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final store = FeedStore.instance;
    final need = FeedNeeds.farm(store.herd);
    final now = DateTime.now();
    _lines = [
      for (final k in FeedNeeds.kinds)
        if (need[k]! > 0) _line(k, need[k]!, store.feeds.where((f) => f.kind == k).firstOrNull, now),
    ];
  }

  /// Kilograms in one [unit]; 0 for a bag, because its weight is asked.
  double _kgOf(String unit) => hasOwnWeight(unit) ? 0 : kKgPerUnit[unit] ?? 1;

  _Line _line(String kind, double kg, FeedItem? old, DateTime now) {
    final unit = old?.unit ?? '';
    final double one;
    if (old != null && bagKnown(old)) {
      one = old.kgPerUnit;
    } else {
      one = _kgOf(unit);
    }
    return _Line(kind, easyKg(kg), old, unit, one,
        TextEditingController(text: old == null ? '' : fmtNum(old.stockNow(now))),
        old?.fromField ?? false);
  }

  @override
  void dispose() {
    for (final l in _lines) {
      l.stock.dispose();
    }
    super.dispose();
  }

  bool _noUnit(_Line l) => !l.fromField && l.unit.isEmpty && parseNum(l.stock.text) > 0;
  bool _noWeight(_Line l) => !l.fromField && l.kgPerUnit <= 0 && parseNum(l.stock.text) > 0;

  /// A feed the farmer has. The others are not saved: they would only bring
  /// "Finished" alerts for something he does not use.
  bool _kept(_Line l) => l.old != null || l.fromField || parseNum(l.stock.text) > 0;

  /// Kind -> kg per day. The feeds he has also cover what he does not have.
  Map<String, double> _needs() => FeedNeeds.fit(FeedNeeds.farm(FeedStore.instance.herd), {
        for (final l in _lines) if (_kept(l)) l.kind,
        for (final f in FeedStore.instance.feeds) if (f.feedKind != null) f.kind,
      }, own: {
        for (final f in FeedStore.instance.feeds) if (f.feedKind == null && f.like.isNotEmpty) f.like: f.dailyKg,
      });

  double _dailyOf(_Line l, Map<String, double> needs) => _kept(l) ? easyKg(needs[l.kind] ?? 0) : l.needKg;

  FeedItem _item(_Line l, Map<String, double> needs) {
    final kg = l.kgPerUnit > 0 ? l.kgPerUnit : (kKgPerUnit[l.unit] ?? 1);
    return FeedItem(
      id: l.old?.id ?? '',
      name: l.old?.name ?? S.t(l.kind),
      unit: l.unit.isEmpty ? 'kg' : l.unit,
      currentStock: l.fromField ? 0 : parseNum(l.stock.text),
      fromField: l.fromField,
      dailyUse: _dailyOf(l, needs) / kg,
      warnDays: FeedStore.instance.warnDays,
      kind: l.kind,
      kgPerUnit: kg,
      bagKg: l.kgPerUnit,
      addedDate: !l.fromField && parseNum(l.stock.text) > 0 ? _date : null,
    );
  }

  Future<void> _save() async {
    if (_lines.any(_noUnit)) {
      showNote(ScaffoldMessenger.of(context), S.t('unit_needed'), bad: true);
      return;
    }
    if (_lines.any(_noWeight)) {
      showNote(ScaffoldMessenger.of(context), S.t('choose_weight'), bad: true);
      return;
    }
    final needs = _needs();
    final items = [for (final l in _lines) if (_kept(l)) _item(l, needs)];
    if (items.isEmpty) {
      showNote(ScaffoldMessenger.of(context), S.t('none_written'), bad: true);
      return;
    }
    for (final f in items) {
      if (!await amountIsRight(context, feed: f.name, days: f.daysLeft(DateTime.now())) || !mounted) return;
    }
    setState(() => _saving = true);
    final ok = await runSave(context, () => FeedService.instance.saveSetup(items));
    if (!mounted) return;
    ok ? Navigator.pop(context, true) : setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    final needs = _needs();
    return Scaffold(
      appBar: AppBar(title: Text(S.t('setup_title'))),
      body: PageBody(children: [
        Text(S.t('setup_hint')),
        const SizedBox(height: 14),
        for (final l in _lines) _row(context, l, needs),
        DateRow(date: _date, onChanged: (d) => setState(() => _date = d)),
        const SizedBox(height: 12),
        SaveButton(saving: _saving, onPressed: _save, label: S.t('finish_setup')),
      ]),
    );
  }

  Widget _row(BuildContext context, _Line l, Map<String, double> needs) {
    final now = DateTime.now();
    final f = _item(l, needs);
    final days = f.daysLeft(now) ?? 0;
    final low = f.isLow(now);
    final color = context.colors.forStock(low: low, days: days, fine: context.colors.good);
    final have = parseNum(l.stock.text);
    return Panel(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Picture(l.kind),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(f.name, style: Theme.of(context).textTheme.titleMedium),
              Text(S.f('need_line', {'q': fmtQty(f.dailyKg, 'kg')}), style: Theme.of(context).textTheme.bodySmall),
            ]),
          ),
        ]),
        const SizedBox(height: 12),
        if (l.kind == 'green_fodder')
          FieldSwitch(value: l.fromField, onChanged: (v) => setState(() => l.fromField = v)),
        if (!l.fromField) ...[
          UnitMenu(
            unit: l.unit,
            error: _noUnit(l) ? S.t('unit_needed') : null,
            onChanged: (u) => setState(() {
              l.unit = u;
              l.kgPerUnit = _kgOf(u);
            }),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: l.stock,
            keyboardType: kNumberKeyboard,
            onChanged: (_) => setState(() {}),
            style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
            decoration: InputDecoration(labelText: S.t('q_have'), hintText: '0', suffixText: l.unit.isEmpty ? null : S.t(l.unit)),
          ),
          if (hasOwnWeight(l.unit)) ...[
            const SizedBox(height: 14),
            BagWeight(key: ValueKey('${l.kind} ${l.unit}'), unit: l.unit, kg: l.kgPerUnit, missing: have > 0, onChanged: (v) => setState(() => l.kgPerUnit = v)),
            if (have > 0 && l.kgPerUnit > 0) ...[
              const SizedBox(height: 10),
              Text(S.line('${fmtQty(have, l.unit)} × ${fmtKg(l.kgPerUnit)} = ${fmtKg(have * l.kgPerUnit)}'),
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
            ],
          ],
          if (!_kept(l)) ...[
            const SizedBox(height: 10),
            Text(S.t('not_kept'), style: Theme.of(context).textTheme.bodySmall),
          ] else if (!_noWeight(l) && !_noUnit(l)) ...[
            const SizedBox(height: 10),
            Row(children: [
              Icon(low ? Icons.warning_amber_rounded : Icons.check_circle, color: color, size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(days <= 0 ? S.t('must_buy') : S.f('after_days', {'d': days}),
                    style: TextStyle(color: color, fontSize: 15, fontWeight: FontWeight.w800)),
              ),
            ]),
          ],
        ],
      ]),
    );
  }
}
