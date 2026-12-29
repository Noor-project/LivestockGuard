import 'feed_constants.dart';
import 'feed_item.dart';
import 'animal_kinds.dart';

/// "I have this animal, it gives this much milk: what does it need?"
/// Works from the animals alone, before any stock is typed in.
///
/// 1. Wanda and khal together: milk / 2.5 for a cow, milk / 2 for a buffalo.
///    Animals without milk get a small fixed amount.
/// 2. The rest of the daily dry feed: 3/4 green fodder and 1/4 bhoosa.
/// General estimates; confirm them with a vet or livestock officer.
class FeedNeeds {
  static const kinds = ['green_fodder', 'wanda', 'wheat_straw', 'cotton_cake'];

  static const _cakeShare = 0.15; // khal as a part of (wanda + khal)
  static const _greenShare = 0.75;
  static const _maxStrong = 0.50; // wanda + khal never above half of the ration

  static double _dryOf(String kind) => feedKindOf(kind)!.dry;

  /// Kilograms per day for ONE animal.
  static Map<String, double> one(HerdGroup g) {
    final a = animalKindOf(g.type);
    final milking = a.givesMilk && g.milkLitres > 0;
    // An animal with more milk also eats more.
    final dry = milking ? a.dryFeed + (g.milkLitres > 10 ? (g.milkLitres - 10) * 0.2 : 0) : a.dryFeedNoMilk;
    var strong = milking ? g.milkLitres / a.litresPerKg : a.fixedConcentrate;
    final most = dry * _maxStrong / _dryOf('wanda');
    if (strong > most) strong = most;
    final cake = milking ? strong * _cakeShare : 0.0;
    final wanda = strong - cake;
    final rest = dry - wanda * _dryOf('wanda') - cake * _dryOf('cotton_cake');
    return {
      'green_fodder': rest * _greenShare / _dryOf('green_fodder'),
      'wanda': wanda,
      'wheat_straw': rest * (1 - _greenShare) / _dryOf('wheat_straw'),
      'cotton_cake': cake,
    };
  }

  static Map<String, double> group(HerdGroup g) => one(g).map((k, kg) => MapEntry(k, kg * g.count));

  static Map<String, double> farm(Iterable<HerdGroup> herd) {
    final out = {for (final k in kinds) k: 0.0};
    for (final g in herd) {
      group(g).forEach((k, kg) => out[k] = out[k]! + kg);
    }
    return out;
  }

  /// Fits the need to the kinds the farmer really keeps: what is missing is
  /// covered by the nearest other feed, by its dry weight.
  static Map<String, double> fit(Map<String, double> need, Set<String> have) {
    final out = <String, double>{};
    void give(String kind, double dry) {
      if (dry > 0) out[kind] = (out[kind] ?? 0) + dry / _dryOf(kind);
    }

    double dryNeed(String kind) => (need[kind] ?? 0) * _dryOf(kind);

    // Wanda <- maize; khal <- wanda.
    final strong = have.contains('wanda') ? 'wanda' : (have.contains('maize') ? 'maize' : null);
    if (strong != null) give(strong, dryNeed('wanda'));
    final cake = have.contains('cotton_cake') ? 'cotton_cake' : strong;
    if (cake != null) give(cake, dryNeed('cotton_cake'));

    // Green fodder and silage share; without them bhoosa fills in, and back.
    final green = [for (final k in const ['green_fodder', 'silage']) if (have.contains(k)) k];
    final straw = have.contains('wheat_straw');
    var greenDry = dryNeed('green_fodder');
    var strawDry = dryNeed('wheat_straw');
    if (green.isEmpty) {
      strawDry += greenDry;
      greenDry = 0;
    } else if (!straw) {
      greenDry += strawDry;
      strawDry = 0;
    }
    for (final k in green) {
      give(k, greenDry / green.length);
    }
    if (straw) give('wheat_straw', strawDry);
    return out;
  }
}
