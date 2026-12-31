import 'package:flutter/material.dart';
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
import 'widgets/unit_menu.dart';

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

  // To bring a box that still needs something into view.
  final _nameBox = GlobalKey();
  final _unitBox = GlobalKey();
  final _dailyBox = GlobalKey();

  String _kind = '';
  String _unit = ''; // empty until the farmer has chosen one
  bool _other = false;
  String _like = ''; // what his own feed is most like
  bool _noLike = false;
  bool _saving = false;
  bool _stockTouched = false;
  DateTime _date = DateTime.now();
  bool _dateTouched = false;
  bool _fromField = false;
  double _shownKg = 1; // the bag weight in the box when the page was opened
  bool _dailyTouched = false;
  String _dailyUnit = 'kg';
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
    _like = it.like;
    _unit = it.unit;
    _unitKg.text = bagKnown(it) ? fmtNum(bagKgOf(it)) : '';
    _shownKg = _kgPerUnit;
    _stock.text = fmtNum(it.stockNow(DateTime.now()) * it.kgPerUnit / _shownKg);
    _date = FeedStore.instance.addedOn(it) ?? DateTime.now();
    _fromField = it.fromField;
    if (it.dailyUse <= 0) return;
    // In the unit of the stock when that gives an easy number, else in kg.
    final inUnit = it.dailyKg / _shownKg;
    final tenths = inUnit * 10;
    final easy = _unit != 'kg' &&
        bagKnown(it) &&
        inUnit >= 0.5 &&
        inUnit < 10 &&
        (tenths - tenths.round()).abs() < 0.001;
    _dailyUnit = easy ? _unit : 'kg';
    _dailyKg.text = fmtNum(easy ? inUnit : it.dailyKg);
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
        _dailyToKg(parseNum(_unitKg.text));
        _name.text = S.t(k.key);
        _nameError = null;
        _dailyError = null;
      });

  /// The farmer's own feed: the pictures make room for the boxes to fill in.
  void _own(bool on) => setState(() {
        _other = on;
        _kind = '';
        _dailyToKg(parseNum(_unitKg.text));
        _name.clear();
        _nameError = null;
        _dailyError = null;
      });

  void _show(GlobalKey box) => WidgetsBinding.instance.addPostFrameCallback((_) {
        final place = box.currentContext;
        if (place != null) {
          Scrollable.ensureVisible(place, alignment: 0.2, duration: const Duration(milliseconds: 250));
        }
      });

  /// The units for the daily amount: a bag or bale only when the stock is
  /// counted in it, so its weight is asked once and not again here.
  List<String> get _dailyUnits =>
      [for (final u in kUnits) if (!hasOwnWeight(u) || (!_field && u == _unit)) u];

  /// Kilograms in one unit of the daily amount; 0 while a bag has no weight yet.
  double get _dailyOne =>
      hasOwnWeight(_dailyUnit) ? parseNum(_unitKg.text) : kKgPerUnit[_dailyUnit] ?? 1;

  /// The stock is not counted in these bags any more: the daily amount goes on
  /// in kg. [one] is what a bag weighed.
  void _dailyToKg(double one) {
    if (_dailyUnits.contains(_dailyUnit)) return;
    final kg = parseNum(_dailyKg.text) * one;
    _dailyKg.text = kg > 0 ? fmtNum(kg) : '';
    _dailyUnit = 'kg';
  }

  void _setUnit(String u) {
    final before = parseNum(_unitKg.text);
    _unit = u;
    _dailyToKg(before);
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
    var kg = _editing && !_dailyTouched ? widget.item!.dailyKg : parseNum(_dailyKg.text) * _dailyOne;
    // "Wanda" typed as an own name is still Wanda, and it is kept only once.
    final kind = _other ? FeedItem.guessKind(name) : _kind;
    final own = kind.isEmpty;
    final twice = _other &&
        (_same(kind) != null && !own ||
            FeedStore.instance.feeds.any((f) => f.id != widget.item?.id && f.name.toLowerCase() == name.toLowerCase()));
    final noWeight =
        !_field && hasOwnWeight(_unit) && parseNum(_unitKg.text) <= 0 && parseNum(_stock.text) > 0;
    final dailyNoWeight = _dailyTouched && parseNum(_dailyKg.text) > 0 && _dailyOne <= 0;
    setState(() {
      _noWeight = noWeight || dailyNoWeight;
      _noLike = own && _like.isEmpty;
      _nameError = name.isEmpty ? S.t('name_needed') : (twice ? S.f('have_feed', {'f': name}) : null);
      _unitError = !_field && _unit.isEmpty ? S.t('unit_needed') : null;
      // The app can work out known feeds, but not the farmer's own feed.
      _dailyError = own && kg <= 0 && !dailyNoWeight ? S.t('daily_needed') : null;
    });
    final problem = _nameError ?? (_noLike ? S.t('like_needed') : null) ?? _unitError ?? _dailyError ?? (noWeight || dailyNoWeight ? S.t('choose_weight') : null);
    if (problem != null) {
      showNote(ScaffoldMessenger.of(context), problem, bad: true);
      _show(_nameError != null || _noLike
          ? _nameBox
          : (_unitError != null || _noWeight ? _unitBox : _dailyBox));
      return;
    }
    // Left empty: worked out from the animals. The other feeds share the need,
    // so their amounts then follow by themselves.
    final need = own ? null : FeedStore.instance.needWith(kind, id: widget.item?.id);
    if (need != null && _dailyKg.text.trim().isEmpty) kg = need;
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
        kind: kind,
        kgPerUnit: keepKg,
        bagKg: hasOwnWeight(_unit) ? parseNum(_unitKg.text) : _kgPerUnit, // 0: not told yet
        dailyUse: kg / keepKg,
        // Untouched: the exact stock of today, so a new daily amount starts today.
        stock: _field ? 0 : (written ? parseNum(_stock.text) * _kgPerUnit / keepKg : widget.item!.stockNow(DateTime.now())),
        fromField: _field,
        needKg: need,
        like: own ? _like : '',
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
        Text(S.t(_other ? 'own_title' : 'q_which'), key: _nameBox, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 10),
        if (!_other) ...[
          PictureGrid(
            kinds: [for (final k in kFeedCatalog) k.key],
            selected: _kind,
            have: {for (final f in FeedStore.instance.feeds) if (f.id != widget.item?.id) f.kind},
            onPick: (key) => _choose(feedKindOf(key)!),
          ),
          const SizedBox(height: 10),
          Wrap(children: [
            PickChip(
              label: S.t('other_feed'),
              icon: Icons.edit_outlined,
              selected: false,
              onTap: () {
                _own(true);
                _show(_nameBox);
              },
            ),
          ]),
        ] else ...[
          TextField(
            controller: _name,
            autofocus: !_editing,
            textCapitalization: TextCapitalization.words,
            style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
            decoration: InputDecoration(
                labelText: S.t('feed_name'), hintText: S.t('own_example'), errorText: _nameError),
            onChanged: (_) => setState(() => _nameError = null),
          ),
          const SizedBox(height: 6),
          Text(S.t('own_hint'), style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 10),
          Wrap(children: [
            PickChip(
              label: S.t('from_pictures'),
              icon: Icons.grid_view_outlined,
              selected: false,
              onTap: () {
                _noLike = false;
                FocusManager.instance.primaryFocus?.unfocus(); // the keyboard would cover them
                _own(false);
                _show(_nameBox);
              },
            ),
          ]),
          const SizedBox(height: 16),
          Text(S.t('q_like'), style: Theme.of(context).textTheme.titleMedium),
          Text(S.t('like_hint'), style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final (kind, text) in const [
              ('wanda', 'like_strong'),
              ('green_fodder', 'like_green'),
              ('wheat_straw', 'like_dry'),
            ])
              PickChip(
                label: S.t(text),
                selected: _like == kind,
                onTap: () => setState(() {
                  _like = kind;
                  _noLike = false;
                }),
              ),
          ]),
          if (_noLike) ...[
            const SizedBox(height: 8),
            Text(S.t('like_needed'), style: TextStyle(fontSize: 13, color: Theme.of(context).colorScheme.error)),
          ],
        ],
        if (_canBeField) ...[
          const SizedBox(height: 16),
          FieldSwitch(value: _fromField, onChanged: (v) => setState(() {
              _fromField = v;
              _dailyToKg(parseNum(_unitKg.text));
            }),
          ),
        ],
        if (!_field) ..._stockPart(),
        SectionTitle(S.t('q_daily'), key: _dailyBox),
        UnitMenu(
          key: ValueKey('$_dailyUnit $_dailyUnits'),
          unit: _dailyUnit,
          units: _dailyUnits,
          onChanged: (u) => setState(() {
            _dailyUnit = u;
            _dailyTouched = true;
            _noWeight = false;
          }),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _dailyKg,
          keyboardType: kNumberKeyboard,
          onChanged: (_) => setState(() {
            _dailyTouched = true;
            _dailyError = null;
          }),
          style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
          decoration: InputDecoration(
              suffixText: S.t(_dailyUnit),
              helperText: S.t(_other ? 'daily_own' : 'daily_hint'),
              helperMaxLines: 2,
              errorText: _dailyError),
        ),
        // "2 bags" says little: the weight is shown too.
        if (_dailyUnit != 'kg' && parseNum(_dailyKg.text) * _dailyOne > 0) ...[
          const SizedBox(height: 10),
          Text(S.f('daily_line', {'q': fmtKg(parseNum(_dailyKg.text) * _dailyOne)}),
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
        ],
        const SizedBox(height: 28),
        SaveButton(saving: _saving, onPressed: _save),
      ]),
    );
  }

  /// How much there is now, and since when.
  List<Widget> _stockPart() => [
        SectionTitle(S.t('q_have'), key: _unitBox),
        UnitMenu(unit: _unit, onChanged: (u) => setState(() => _setUnit(u)), error: _unitError),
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
            onChanged: (v) => setState(() {
              _unitKg.text = v > 0 ? fmtNum(v) : '';
              if (_dailyUnit == _unit) _dailyTouched = true; // its weight has changed too
            }),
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
