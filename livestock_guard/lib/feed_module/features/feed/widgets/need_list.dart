import 'package:flutter/material.dart';
import '../../../core/app_colors.dart';
import '../../../core/prefs.dart';
import '../../../core/strings.dart';
import '../feed_constants.dart';
import '../feed_needs.dart';
import '../feed_text.dart';
import 'picture.dart';

/// Sabz chara, wanda, bhoosa, khal: how many kg per day.
class NeedList extends StatelessWidget {
  final Map<String, double> kg;
  const NeedList(this.kg, {super.key});

  static String text(double v) {
    if (v <= 0) return S.t('not_needed');
    // 0.25 kg for a goat must not be shown as 0.3.
    return v < 1 ? S.line('${v.toStringAsFixed(2)} ${S.t('kg')}') : fmtQty(v, 'kg');
  }

  @override
  Widget build(BuildContext context) => Column(children: [
        for (final k in FeedNeeds.kinds)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Row(children: [
              Picture(k, size: 40),
              const SizedBox(width: 12),
              Expanded(child: Text(S.t(k), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600))),
              Text(text(kg[k] ?? 0),
                  style: TextStyle(
                      fontSize: (kg[k] ?? 0) > 0 ? 17 : 14,
                      fontWeight: FontWeight.w800,
                      color: (kg[k] ?? 0) > 0 ? context.colors.primary : context.colors.muted)),
            ]),
          ),
      ]);
}

/// The unit a farmer counts this feed in when nothing is saved yet.
({String unit, double kg}) usualUnit(String kind) => switch (kind) {
      'maize' => (unit: 'bag', kg: kKgPerUnit['bag']!),
      'wanda' => (unit: 'bag', kg: kKgPerUnit['bag']!),
      'cotton_cake' => (unit: 'bag', kg: kKgPerUnit['bag']!),
      _ => Prefs.mann.value ? (unit: 'mann', kg: 40.0) : (unit: 'kg', kg: 1.0),
    };
