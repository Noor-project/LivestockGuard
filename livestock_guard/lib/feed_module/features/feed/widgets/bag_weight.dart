import 'package:flutter/material.dart';
import '../../../core/strings.dart';
import '../../../core/ui.dart';
import '../feed_constants.dart';

/// Usual weights printed on bags and bales. Any other weight can be typed.
const Map<String, List<double>> kBagWeights = {
  'bag': [25, 40, 50],
  'bale': [10, 20, 30],
};

/// True when one unit has no fixed weight, so the farmer must tell it.
bool hasOwnWeight(String unit) => kBagWeights.containsKey(unit);

/// "How many kg are in 1 bag?" 25 / 40 / 50 / Other.
/// Nothing is chosen for him: a wrong weight would make the stock wrong too.
/// [kg] is 0 until he has chosen, and [missing] then asks for it in red.
class BagWeight extends StatefulWidget {
  final String unit;
  final double kg;
  final bool missing;
  final ValueChanged<double> onChanged;
  const BagWeight({super.key, required this.unit, required this.kg, this.missing = false, required this.onChanged});
  @override
  State<BagWeight> createState() => _BagWeightState();
}

class _BagWeightState extends State<BagWeight> {
  late bool _other = widget.kg > 0 && !kBagWeights[widget.unit]!.contains(widget.kg);
  late final _own = TextEditingController(text: _other && widget.kg > 0 ? fmtNum(widget.kg) : '');

  @override
  void dispose() {
    _own.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(S.f('weight_of_one', {'u': S.t(widget.unit)}), style: Theme.of(context).textTheme.titleMedium),
        Text(S.t('weight_tip'), style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final w in kBagWeights[widget.unit]!)
            PickChip(
              label: S.line('${fmtNum(w)} ${S.t('kg')}'),
              selected: !_other && widget.kg == w,
              onTap: () {
                setState(() => _other = false);
                widget.onChanged(w);
              },
            ),
          PickChip(
            label: S.t('other_weight'),
            selected: _other,
            onTap: () {
              setState(() => _other = true);
              widget.onChanged(parseNum(_own.text));
            },
          ),
        ]),
        if (_other) ...[
          const SizedBox(height: 10),
          TextField(
            controller: _own,
            keyboardType: kNumberKeyboard,
            onChanged: (t) => widget.onChanged(parseNum(t)),
            decoration: InputDecoration(
                suffixText: S.t('kg'), errorText: widget.kg > 0 ? null : S.t('write_weight')),
          ),
        ] else if (widget.missing && widget.kg <= 0) ...[
          const SizedBox(height: 8),
          Text(S.t('choose_weight'), style: TextStyle(fontSize: 13, color: Theme.of(context).colorScheme.error)),
        ],
      ]);
}
