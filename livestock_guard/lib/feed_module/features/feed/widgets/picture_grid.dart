import 'package:flutter/material.dart';
import '../../../core/app_colors.dart';
import '../../../core/strings.dart';
import 'picture.dart';

/// Big picture tiles, so nothing has to be read to choose.
class PictureGrid extends StatelessWidget {
  final List<String> kinds;
  final String? selected;
  final ValueChanged<String> onPick;
  final int columns;

  /// The ones the farmer has already added; they are marked.
  final Set<String> have;
  const PictureGrid({super.key, this.columns = 3, this.have = const {}, required this.kinds, required this.selected, required this.onPick});

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, box) {
        final gap = columns > 3 ? 8.0 : 10.0;
        final width = (box.maxWidth - (columns - 1) * gap) / columns;
        return Wrap(spacing: gap, runSpacing: gap, children: [
          for (final k in kinds) SizedBox(width: width.floorToDouble(), child: _tile(context, k, width)),
        ]);
      });

  Widget _tile(BuildContext context, String kind, double width) {
    final on = kind == selected;
    return Semantics(
      button: true,
      selected: on,
      child: Material(
        color: on ? context.colors.primary : context.colors.card,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: on ? context.colors.primary : context.colors.border, width: 2)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => onPick(kind),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(5, 5, 5, 8),
            child: Column(children: [
              Picture(kind, size: width - 14 > 150 ? 150 : width - 14),
              const SizedBox(height: 6),
              Text(S.t(kind),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: columns > 3 ? 13 : 14, height: 1.3, fontWeight: FontWeight.w700, color: on ? context.colors.onPrimary : context.colors.text)),
              if (have.contains(kind))
                Text(S.t('added_already'),
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, height: 1.3, color: on ? context.colors.onPrimary : context.colors.good)),
            ]),
          ),
        ),
      ),
    );
  }
}
