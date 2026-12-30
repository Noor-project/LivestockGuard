import '../../../core/prefs.dart';
import '../feed_constants.dart';

/// The unit a farmer counts this feed in when nothing is saved yet.
({String unit, double kg}) usualUnit(String kind) => switch (kind) {
      'maize' => (unit: 'bag', kg: kKgPerUnit['bag']!),
      'wanda' => (unit: 'bag', kg: kKgPerUnit['bag']!),
      'cotton_cake' => (unit: 'bag', kg: kKgPerUnit['bag']!),
      _ => Prefs.mann.value ? (unit: 'mann', kg: 40.0) : (unit: 'kg', kg: 1.0),
    };
