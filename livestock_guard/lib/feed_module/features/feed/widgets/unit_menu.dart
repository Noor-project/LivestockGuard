import 'package:flutter/material.dart';
import '../../../core/app_colors.dart';
import '../../../core/strings.dart';
import '../feed_constants.dart';

/// The list of units: kg, mann, bag, bale, ton. The same on every page. Shows
/// "Choose the unit" while [unit] is empty.
class UnitMenu extends StatelessWidget {
  final String unit;
  final List<String> units;
  final ValueChanged<String> onChanged;
  final String? error;
  const UnitMenu({super.key, required this.unit, this.units = kUnits, required this.onChanged, this.error});

  @override
  Widget build(BuildContext context) => DropdownButtonFormField<String>(
        initialValue: units.contains(unit) ? unit : null,
        isExpanded: true,
        dropdownColor: context.colors.card,
        style: Theme.of(context).textTheme.bodyLarge,
        hint: Text(S.t('choose_unit'), style: TextStyle(fontSize: 15, color: context.colors.muted)),
        decoration: InputDecoration(errorText: error),
        items: [for (final u in units) DropdownMenuItem<String>(value: u, child: Text(S.t(u)))],
        onChanged: (u) {
          if (u != null) onChanged(u);
        },
      );
}
