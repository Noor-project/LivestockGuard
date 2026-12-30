import 'package:flutter/material.dart';
import '../../../core/app_colors.dart';
import '../../../core/strings.dart';
import '../../../core/ui.dart';
import '../feed_constants.dart';
import '../feed_item.dart';
import '../feed_service.dart';
import '../feed_text.dart';
import 'bag_weight.dart';
import 'date_row.dart';
import 'field_switch.dart';
import 'picture.dart';
import 'unit_menu.dart';

/// The farmer writes how much he REALLY bought. Nothing is filled in for him:
/// only this number goes into the stock, and the alerts follow the new stock.
Future<void> showBuySheet(BuildContext context, FeedItem item) => openSheet<void>(context, _BuySheet(item: item));

class _BuySheet extends StatefulWidget {
  final FeedItem item;
  const _BuySheet({required this.item});
  @override
  State<_BuySheet> createState() => _BuySheetState();
}

class _BuySheetState extends State<_BuySheet> {
  final _qty = TextEditingController();
  final _price = TextEditingController();

  /// What it was bought in: first the unit of the stock, he can change it.
  late String _unit = widget.item.unit;

  /// Kilograms in one of them: first the same as last time, 0 when that is not
  /// known.
  late double _kg = _usualKg;
  bool _noWeight = false;
  DateTime _date = DateTime.now();
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _qty.dispose();
    _price.dispose();
    super.dispose();
  }

  double get _usualKg {
    final f = widget.item;
    if (_unit == f.unit) return bagKnown(f) ? bagKgOf(f) : 0;
    return hasOwnWeight(_unit) ? 0 : kKgPerUnit[_unit] ?? 1;
  }

  void _setUnit(String u) => setState(() {
        _unit = u;
        _kg = _usualKg;
        _noWeight = false;
      });

  void _step(int by) {
    final v = parseNum(_qty.text) + by;
    setState(() {
      _qty.text = v > 0 ? fmtNum(v) : '';
      _error = null;
    });
  }

  Future<void> _save() async {
    final q = parseNum(_qty.text);
    if (q <= 0 || _kg <= 0) {
      setState(() {
        _error = q <= 0 ? S.t('enter_number') : null;
        _noWeight = _kg <= 0;
      });
      return;
    }
    final f = widget.item;
    final result = f.afterBuying(q, _kg, DateTime.now());
    if (!await amountIsRight(context, feed: f.name, days: result.days) || !mounted) return;
    final text = [
      S.f('buy_saved', {'q': fmtQty(q, _unit), 'f': f.name}),
      if (result.days != null) S.f('after_days', {'d': result.days!}),
    ].join(' ');
    setState(() => _saving = true);
    final service = FeedService.instance;
    final id = service.newPurchaseId();
    final kg = _kg;
    final unit = _unit;
    final ok = await runSave(
      context,
      () => service.buy(f, q, unit: unit, kgOfOne: kg, priceOfOne: parseNum(_price.text), date: _date, id: id),
      done: text,
      undo: () => service.undoPurchase(id, f, q, kgOfOne: kg),
    );
    if (!mounted) return;
    ok ? Navigator.pop(context) : setState(() => _saving = false);
  }

  /// Not bought at all: it comes from his own field every day.
  Future<void> _field() async {
    setState(() => _saving = true);
    final ok = await changeField(context, widget.item, true);
    if (!mounted) return;
    ok ? Navigator.pop(context) : setState(() => _saving = false);
  }

  Widget _round(IconData icon, VoidCallback? onTap, String label) => IconButton.filled(
        tooltip: label,
        iconSize: 28,
        style: IconButton.styleFrom(
            backgroundColor: context.colors.button, foregroundColor: context.colors.onButton, minimumSize: const Size(52, 52)),
        icon: Icon(icon),
        onPressed: onTap,
      );

  @override
  Widget build(BuildContext context) {
    final f = widget.item;
    final now = DateTime.now();
    final unit = S.t(_unit);
    final q = parseNum(_qty.text), price = parseNum(_price.text);
    final advice = _kg > 0 ? f.buyAmount(now, kgOfOne: _kg, inUnit: _unit) : 0.0;
    return SheetBody(title: S.line('${f.name}: ${S.t('how_much')}'), children: [
      Row(children: [
        Picture(f.kind, size: 52),
        const SizedBox(width: 12),
        Expanded(
          child: Text(S.line('${S.t('in_stock')}: ${fmtStock(f, now)}'), style: Theme.of(context).textTheme.titleMedium),
        ),
      ]),
      const SizedBox(height: 16),
      if (f.canBeField)
        FieldSwitch(
          value: false,
          onChanged: (_) {
            if (!_saving) _field();
          },
        ),
      UnitMenu(unit: _unit, onChanged: _setUnit),
      const SizedBox(height: 12),
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _round(Icons.remove, q > 0 ? () => _step(-1) : null, S.t('one_less')),
        const SizedBox(width: 10),
        Expanded(
          child: TextField(
            controller: _qty,
            keyboardType: kNumberKeyboard,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
            onChanged: (_) => setState(() => _error = null),
            decoration: InputDecoration(hintText: '0', suffixText: unit, errorText: _error),
          ),
        ),
        const SizedBox(width: 10),
        _round(Icons.add, () => _step(1), S.t('one_more')),
      ]),
      if (advice > 0) ...[
        const SizedBox(height: 8),
        Text(S.f('buy_tip', {'q': fmtQty(advice, _unit), 'd': kTargetDays}), style: Theme.of(context).textTheme.bodySmall),
      ],
      if (hasOwnWeight(_unit)) ...[
        const SizedBox(height: 16),
        BagWeight(key: ValueKey(_unit), unit: _unit, kg: _kg, missing: _noWeight, onChanged: (v) => setState(() => _kg = v)),
      ],
      const SizedBox(height: 16),
      DateRow(date: _date, onChanged: (d) => setState(() => _date = d)),
      const SizedBox(height: 4),
      TextField(
        controller: _price,
        keyboardType: kNumberKeyboard,
        onChanged: (_) => setState(() {}),
        decoration: InputDecoration(labelText: S.f('price_of_one', {'u': unit}), prefixText: '${S.t('rs')} '),
      ),
      if (q > 0 && _kg > 0) ...[const SizedBox(height: 16), _result(f, q, price, now)],
      const SizedBox(height: 16),
      SaveButton(
        saving: _saving,
        onPressed: _save,
        label: q > 0 ? S.f('buy_save', {'q': fmtQty(q, _unit)}) : S.t('save'),
      ),
    ]);
  }

  /// What this purchase really changes, before it is saved.
  Widget _result(FeedItem f, double q, double price, DateTime now) {
    final r = f.afterBuying(q, _kg, now);
    final days = r.days;
    final low = days != null && days <= f.warnDays;
    return NoteBox(
      [
        if (hasOwnWeight(_unit)) S.line('${fmtQty(q, _unit)} × ${fmtKg(_kg)} = ${fmtKg(q * _kg)}'),
        S.f('after_buy', {'q': fmtIn(r.stock, f, _unit == f.unit ? _kg : bagKgOf(f))}),
        if (days != null) S.f('after_days', {'d': days}),
        if (days != null) low ? S.t('still_low') : S.f('next_alert', {'d': days - f.warnDays}),
        if (price > 0) S.line('${S.t('total')}: ${fmtMoney(price * q)}'),
      ].join('\n'),
      icon: low ? Icons.warning_amber_rounded : Icons.check_circle,
      color: low ? context.colors.risk : context.colors.good,
      background: low ? context.colors.riskTint : context.colors.goodTint,
    );
  }
}
