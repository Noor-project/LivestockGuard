import 'feed_constants.dart';
import 'feed_item.dart';
import 'feed_text.dart';
import 'animal_kinds.dart';

/// The new daily amount when the animals need [now] kg instead of [before].
/// An amount the farmer changed himself keeps his share: he gave a tenth more
/// than needed, so he goes on giving a tenth more.
double followNeed(double daily, double? before, double now) {
  if (before == null || before <= 0 || (daily - before).abs() < 0.05) return now;
  return easyKg(daily * now / before);
}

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

  /// What ONE animal of each group gets of the daily amounts: feed id -> kg.
  /// Wanda goes by the need for strong feed, so mostly to the animals with milk;
  /// fodder and straw go by the need for those. All animals together get exactly
  /// the daily amounts.
  static List<Map<String, double>> share(List<HerdGroup> herd, Iterable<FeedItem> feeds) {
    final need = [for (final g in herd) one(g)];
    double dry(Map<String, double> kg, Iterable<String> of) =>
        of.fold<double>(0, (total, k) => total + (kg[k] ?? 0) * _dryOf(k));

    final out = [for (final _ in herd) <String, double>{}];
    for (final f in feeds) {
      if (f.dailyKg <= 0) continue;
      final parts = switch (f.kind.isEmpty ? f.like : f.kind) {
        'wanda' || 'cotton_cake' || 'maize' => const ['wanda', 'cotton_cake'],
        'green_fodder' || 'silage' => const ['green_fodder'],
        'wheat_straw' => const ['wheat_straw'],
        _ => kinds, // his own feed of an unknown sort: who eats more gets more
      };
      final each = [for (final n in need) dry(n, parts)];
      var all = 0.0;
      for (final (i, g) in herd.indexed) {
        all += each[i] * g.count;
      }
      if (all <= 0) continue;
      for (var i = 0; i < herd.length; i++) {
        out[i][f.id] = f.dailyKg * each[i] / all;
      }
    }
    return out;
  }

  /// How the strong part is shared when the farmer has all of them. General
  /// estimates: most of it wanda, and little maize, because much of it is
  /// dangerous for the stomach.
  static const _strongShare = {'wanda': 0.68, 'maize': 0.20, 'cotton_cake': 0.12};

  /// Shares the need over ALL feeds the farmer has, so together they are one
  /// balanced ration: with one more feed the others go down, and the dry weight
  /// of everything together stays the same.
  ///
  /// [own] are feeds he added by name: how many kg he gives of something like
  /// wanda, like green fodder or like straw. That much less is needed.
  static Map<String, double> fit(Map<String, double> need, Set<String> have, {Map<String, double> own = const {}}) {
    final out = {for (final k in have) k: 0.0};
    void give(String kind, double dry) {
      if (dry > 0) out[kind] = (out[kind] ?? 0) + dry / _dryOf(kind);
    }

    double dryIn(Map<String, double> kg, String kind) => (kg[kind] ?? 0) * _dryOf(kind);
    double left(double v) => v > 0 ? v : 0;

    // Strong feeds: wanda, maize and khal.
    var strong = left(dryIn(need, 'wanda') + dryIn(need, 'cotton_cake') - dryIn(own, 'wanda'));
    final mine = [for (final k in _strongShare.keys) if (have.contains(k)) k];
    if (mine.isNotEmpty) {
      // Khal alone cannot be the whole strong part.
      final part = mine.length == 1 && mine.first == 'cotton_cake' ? strong / 2 : strong;
      final sum = mine.fold<double>(0, (n, k) => n + _strongShare[k]!);
      for (final k in mine) {
        give(k, part * _strongShare[k]! / sum);
      }
      strong -= part;
    }

    // Green fodder, silage and straw. They also cover a missing strong part.
    final ownGreen = dryIn(own, 'green_fodder'), ownStraw = dryIn(own, 'wheat_straw');
    final needGreen = dryIn(need, 'green_fodder') + strong * _greenShare;
    final needStraw = dryIn(need, 'wheat_straw') + strong * (1 - _greenShare);
    var greenDry = left(needGreen - ownGreen - left(ownStraw - needStraw));
    var strawDry = left(needStraw - ownStraw - left(ownGreen - needGreen));
    final green = [for (final k in const ['green_fodder', 'silage']) if (have.contains(k)) k];
    final straw = have.contains('wheat_straw');
    if (green.isEmpty) {
      strawDry += greenDry;
    } else if (!straw) {
      greenDry += strawDry;
    }
    for (final k in green) {
      give(k, greenDry / green.length);
    }
    if (straw) give('wheat_straw', strawDry);
    return out;
  }
}
