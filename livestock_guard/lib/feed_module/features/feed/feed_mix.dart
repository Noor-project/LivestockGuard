import 'feed_constants.dart';
import 'feed_item.dart';

/// Ready-made facts about one kind of animal, so the farmer never has to
/// weigh anything. They describe an average adult animal of that kind.
class AnimalKind {
  final String key;
  final double dryFeed; // kg of dry feed one animal eats per day
  final double dryFeedNoMilk; // the same when it gives no milk
  final double bodyEnergy; // MJ the body needs before any milk
  final double bodyProtein; // grams, the same way
  final double energyPerLitre; // 0 = not a milk animal in this app
  final double proteinPerLitre;
  final double usualMilk;
  final double fixedConcentrate; // kg per day for animals without milk
  const AnimalKind(this.key, this.dryFeed, this.dryFeedNoMilk, this.bodyEnergy, this.bodyProtein, this.energyPerLitre,
      this.proteinPerLitre, this.usualMilk, this.fixedConcentrate);

  bool get givesMilk => energyPerLitre > 0;

  /// 1 kg of wanda and khal for this many litres; buffalo milk is richer.
  double get litresPerKg => energyPerLitre > 6 ? 2.0 : 2.5;
}

const List<AnimalKind> kAnimalKinds = [
  AnimalKind('sahiwal', 12, 8, 53.7, 350, 5.3, 85, 10, 1),
  AnimalKind('crossbred', 13.5, 9, 58.6, 390, 5.3, 85, 15, 1),
  // Calves older than about 6 months.
  AnimalKind('calf', 4.5, 4.5, 0, 0, 0, 0, 0, 1.5),
  AnimalKind('nili_ravi', 16.5, 11, 68.1, 480, 7.0, 105, 10, 1),
  AnimalKind('kundi', 11.5, 7.5, 51.1, 360, 7.0, 105, 7, 1), // a smaller buffalo, cows about 375 kg
  AnimalKind('buffalo_calf', 5, 5, 0, 0, 0, 0, 0, 1.5),
  // Big males: about 2% of the body weight as dry feed.
  AnimalKind('bull', 11, 11, 0, 0, 0, 0, 0, 2),
  AnimalKind('buffalo_bull', 13, 13, 0, 0, 0, 0, 0, 2),
  AnimalKind('goat', 1.2, 1.2, 0, 0, 0, 0, 0, 0.25),
  AnimalKind('sheep', 1.4, 1.4, 0, 0, 0, 0, 0, 0.25),
];

/// Animals as the farmer looks for them: cows, buffaloes, goats and sheep.
const Map<String, List<String>> kAnimalGroups = {
  'g_cow': ['sahiwal', 'crossbred', 'bull', 'calf'],
  'g_buffalo': ['nili_ravi', 'kundi', 'buffalo_bull', 'buffalo_calf'],
  'g_small': ['goat', 'sheep'],
};

AnimalKind animalKindOf(String key) => kAnimalKinds.firstWhere((k) => k.key == key, orElse: () => kAnimalKinds.first);

/// The answer: how much of each kind of feed the whole farm gets per day.
class FeedMix {
  final Map<String, double> farmKg; // feed kind -> kg per day, whole farm
  final List<Map<String, double>> oneAnimalKg; // same order as the herd
  final double milkNow; // litres per day, whole farm, as typed
  final double milkPossible; // what this mix can support
  final bool noRoughage; // only wanda/cake/maize in stock: not safe
  const FeedMix(this.farmKg, this.oneAnimalKg, this.milkNow, this.milkPossible, {this.noRoughage = false});

  static const empty = FeedMix({}, [], 0, 0);
}

class FeedMixer {
  /// A milk animal's daily feed is cut into 24 equal parts.
  static const _parts = 24;

  /// At least half must be fodder, silage or straw.
  static const _minRough = 12;

  /// With green feed, keep some straw for digestion when there is any.
  static const _minStraw = 3;

  /// Better feed raises milk only up to what the animal's breed allows.
  static const _maxRise = 1.25;

  /// Looks at ALL kinds in stock and finds the mix that supports most milk.
  static FeedMix best(List<HerdGroup> herd, Set<String> kinds) {
    final milkNow = herd.fold<double>(0, (s, g) => s + g.count * g.milkLitres);
    final feeds = kFeedCatalog.where((k) => kinds.contains(k.key)).toList();
    if (herd.isEmpty || feeds.isEmpty) return FeedMix(const {}, const [], milkNow, 0);
    final rough = feeds.where((k) => k.rough).toList();
    if (rough.isEmpty) return FeedMix(const {}, const [], milkNow, 0, noRoughage: true);

    // What all milk animals need together.
    var dry = 0.0, bodyE = 0.0, bodyP = 0.0, milk = 0.0, milkE = 0.0, milkP = 0.0;
    for (final g in herd) {
      final a = animalKindOf(g.type);
      if (!a.givesMilk || g.milkLitres <= 0) continue;
      final litres = g.count * g.milkLitres;
      dry += g.count * a.dryFeed;
      bodyE += g.count * a.bodyEnergy;
      bodyP += g.count * a.bodyProtein;
      milk += litres;
      milkE += litres * a.energyPerLitre;
      milkP += litres * a.proteinPerLitre;
    }

    var parts = List<int>.filled(feeds.length, 0);
    var possible = 0.0;
    if (milk > 0) {
      final (found, litres) = _search(feeds, dry, bodyE, bodyP, milkE / milk, milkP / milk);
      parts = found;
      possible = litres.clamp(0.0, milkNow * _maxRise).toDouble();
    }

    final perAnimal = [for (final g in herd) _forOne(animalKindOf(g.type), g, feeds, rough, parts)];
    final farm = <String, double>{};
    for (var i = 0; i < herd.length; i++) {
      perAnimal[i].forEach((k, kg) => farm[k] = (farm[k] ?? 0) + kg * herd[i].count);
    }
    return FeedMix(farm, perAnimal, milkNow, possible);
  }

  static (List<int>, double) _search(
      List<FeedKind> feeds, double dry, double bodyE, double bodyP, double ePerLitre, double pPerLitre) {
    final n = feeds.length;
    final unit = dry / _parts;
    final straw = feeds.indexWhere((k) => k.key == 'wheat_straw');
    final roughKinds = feeds.where((k) => k.rough).length;
    // When there is only one kind of roughage it may fill the whole ration.
    int cap(int i) => feeds[i].rough && roughKinds == 1 ? _parts : feeds[i].maxParts;
    final now = List<int>.filled(n, 0);
    var best = List<int>.filled(n, 0);
    var bestMilk = double.negativeInfinity;

    void visit(int i, int left, int roughParts, double e, double p) {
      if (i == n - 1) {
        if (left > cap(i)) return;
        now[i] = left;
        if (roughParts + (feeds[i].rough ? left : 0) < _minRough) return;
        if (straw >= 0 && roughKinds > 1 && now[straw] < _minStraw) return;
        final byEnergy = (e + left * unit * feeds[i].energy - bodyE) / ePerLitre;
        final byProtein = (p + left * unit * feeds[i].protein - bodyP) / pPerLitre;
        final litres = byEnergy < byProtein ? byEnergy : byProtein;
        if (litres > bestMilk + 1e-9) {
          bestMilk = litres;
          best = List<int>.of(now);
        }
        return;
      }
      final most = left < cap(i) ? left : cap(i);
      for (var x = 0; x <= most; x++) {
        now[i] = x;
        visit(i + 1, left - x, roughParts + (feeds[i].rough ? x : 0), e + x * unit * feeds[i].energy,
            p + x * unit * feeds[i].protein);
      }
    }

    visit(0, _parts, 0, 0, 0);
    return (best, bestMilk);
  }

  /// Kilograms for one animal of this group.
  static Map<String, double> _forOne(
      AnimalKind a, HerdGroup g, List<FeedKind> feeds, List<FeedKind> rough, List<int> parts) {
    final out = <String, double>{};
    if (a.givesMilk && g.milkLitres > 0) {
      for (var i = 0; i < feeds.length; i++) {
        if (parts[i] > 0) out[feeds[i].key] = a.dryFeed * parts[i] / _parts / feeds[i].dry;
      }
      return out;
    }
    // No milk: a small fixed amount of wanda (or maize), the rest roughage.
    var dry = a.dryFeedNoMilk;
    for (final key in const ['wanda', 'maize']) {
      final k = feeds.where((f) => f.key == key).firstOrNull;
      if (k == null || a.fixedConcentrate <= 0) continue;
      out[key] = a.fixedConcentrate;
      dry -= a.fixedConcentrate * k.dry;
      break;
    }
    final straw = rough.where((k) => k.key == 'wheat_straw').firstOrNull;
    final green = rough.where((k) => k.key != 'wheat_straw').toList();
    final strawDry = straw == null ? 0.0 : (green.isEmpty ? dry : dry / 3);
    if (straw != null) out[straw.key] = strawDry / straw.dry;
    for (final k in green) {
      out[k.key] = (dry - strawDry) / green.length / k.dry;
    }
    return out;
  }

  /// The kind the farmer does not have that would raise milk most.
  static ({String kind, double litres})? bestToBuy(List<HerdGroup> herd, Set<String> kinds) {
    final now = best(herd, kinds);
    if (now.farmKg.isEmpty || now.milkNow <= 0) return null;
    ({String kind, double litres})? top;
    for (final k in kFeedCatalog) {
      if (kinds.contains(k.key)) continue;
      final more = best(herd, {...kinds, k.key}).milkPossible - now.milkPossible;
      if (more >= 1 && (top == null || more > top.litres)) top = (kind: k.key, litres: more);
    }
    return top;
  }

  /// 0..1: how strongly a feed raises milk when it takes the place of the
  /// same dry amount of straw.
  static double milkPower(FeedKind k) {
    const straw = 6.0, top = 13.2;
    return ((k.energy - straw) / (top - straw)).clamp(0.05, 1.0).toDouble();
  }
}
