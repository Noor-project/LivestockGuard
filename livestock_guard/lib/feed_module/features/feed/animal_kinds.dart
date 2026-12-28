/// Ready-made facts about one kind of animal, so the farmer never has to
/// weigh anything. They describe an average adult animal of that kind.
class AnimalKind {
  final String key;
  final double dryFeed; // kg of dry feed one animal eats per day
  final double dryFeedNoMilk; // the same when it gives no milk
  final double litresPerKg; // 1 kg of wanda and khal for this many litres; 0 = not a milk animal
  final double usualMilk; // litres per day, the first guess on the milk page
  final double fixedConcentrate; // kg of wanda per day for animals without milk
  const AnimalKind(this.key, this.dryFeed, this.dryFeedNoMilk, this.litresPerKg, this.usualMilk, this.fixedConcentrate);

  bool get givesMilk => litresPerKg > 0;
}

const List<AnimalKind> kAnimalKinds = [
  AnimalKind('sahiwal', 12, 8, 2.5, 10, 1),
  AnimalKind('crossbred', 13.5, 9, 2.5, 15, 1),
  // Calves older than about 6 months.
  AnimalKind('calf', 4.5, 4.5, 0, 0, 1.5),
  // Buffalo milk is richer, so 1 kg is enough for only 2 litres.
  AnimalKind('nili_ravi', 16.5, 11, 2, 10, 1),
  AnimalKind('kundi', 11.5, 7.5, 2, 7, 1), // a smaller buffalo, cows about 375 kg
  AnimalKind('buffalo_calf', 5, 5, 0, 0, 1.5),
  // Big males: about 2% of the body weight as dry feed.
  AnimalKind('bull', 11, 11, 0, 0, 2),
  AnimalKind('buffalo_bull', 13, 13, 0, 0, 2),
  AnimalKind('goat', 1.2, 1.2, 0, 0, 0.25),
  AnimalKind('sheep', 1.4, 1.4, 0, 0, 0.25),
];

AnimalKind animalKindOf(String key) => kAnimalKinds.firstWhere((k) => k.key == key, orElse: () => kAnimalKinds.first);
