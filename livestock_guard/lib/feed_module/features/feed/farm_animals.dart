import '../alerts/vaccine_record.dart';
import 'feed_item.dart';
import 'animal_kinds.dart';

/// One animal from the Animals page (collection "animals"). Only read here, so
/// the farmer adds every animal once.
class FarmAnimal {
  final String id; // of the record in "animals"
  final String tag;
  final String name;
  final String species; // Cattle, Buffalo or Goat
  final String sex; // Female or Male
  final String breed; // written by the farmer, may be empty
  final DateTime? birth;
  final String photo; // address of the photo the farmer took, may be empty
  const FarmAnimal({this.id = '', this.tag = '', this.name = '', required this.species, this.sex = '', this.breed = '', this.birth, this.photo = ''});

  factory FarmAnimal.fromMap(Map<String, dynamic> m, {String id = ''}) => FarmAnimal(
        id: id,
        tag: '${m['tag'] ?? ''}'.trim().toUpperCase(),
        name: '${m['name'] ?? ''}',
        species: '${m['species'] ?? ''}',
        sex: '${m['sex'] ?? ''}',
        breed: '${m['breed'] ?? ''}',
        birth: VaccineRecord.readDate(m['dateOfBirth']),
        photo: '${m['imageUrl'] ?? ''}'.trim(),
      );

  /// The name, or the tag when it has no name.
  String get called => name.trim().isEmpty ? tag : name.trim();

  /// Whole months old, or null when the date of birth is not known.
  int? monthsOld(DateTime now) {
    final b = birth;
    if (b == null) return null;
    final months = (now.year - b.year) * 12 + now.month - b.month;
    return now.day < b.day ? months - 1 : months;
  }

  /// Calves younger than this live on milk and get no feed of their own.
  static const milkFedMonths = 6;

  /// Cows and buffaloes have their first calf at 2 to 3 years; before that they
  /// give no milk.
  static const firstMilkMonths = 24;

  /// Old enough and of a kind that gives milk. Without a date of birth the app
  /// cannot know, so it asks.
  bool canGiveMilk(DateTime now) {
    final kind = feedKind(now);
    return kind != null && animalKindOf(kind).givesMilk && (monthsOld(now) ?? firstMilkMonths) >= firstMilkMonths;
  }

  /// The kind the feed is worked out for. Null: this animal is not counted.
  String? feedKind(DateTime now) {
    final s = species.toLowerCase();
    if (s.contains('goat')) return 'goat';
    if (s.contains('sheep')) return 'sheep';
    final buffalo = s.contains('buffalo');
    if (!buffalo && !s.contains('cattle') && !s.contains('cow')) return null;
    final age = monthsOld(now);
    if (age != null && age < milkFedMonths) return null;
    if (age != null && age < 12) return buffalo ? 'buffalo_calf' : 'calf';
    if (sex.toLowerCase() == 'male') return buffalo ? 'buffalo_bull' : 'bull';
    final b = breed.toLowerCase();
    if (buffalo) return b.contains('kundi') ? 'kundi' : 'nili_ravi';
    const foreign = ['cross', 'friesian', 'holstein', 'jersey'];
    return foreign.any(b.contains) ? 'crossbred' : 'sahiwal';
  }
}

/// What the Animals page does not know: does this animal give milk, and how
/// much. Collection: feedHerd, one record per animal.
///
/// Older versions kept one record per kind ("2 buffaloes, 10 litres each"),
/// without [animalId]. It counts for the animals that are not told one by one.
class MilkInfo {
  final String id;
  final String animalId; // empty in old records
  final String type;
  final int milking; // 1 or 0; more in old records
  final double litres; // one animal, per day
  const MilkInfo({this.id = '', this.animalId = '', required this.type, required this.milking, required this.litres});

  factory MilkInfo.fromMap(String id, Map<String, dynamic> m) {
    double number(Object? v) => v is num ? v.toDouble() : 0;
    final litres = number(m['milkLitres']);
    // The oldest records had the whole group: all of them gave milk, or none.
    final milking = m['milking'] ?? (litres > 0 ? m['count'] : 0);
    return MilkInfo(
        id: id,
        animalId: '${m['animalId'] ?? ''}',
        type: '${m['type'] ?? ''}',
        milking: number(milking).toInt(),
        litres: litres);
  }

  /// What was told about one animal. Null: nothing yet, so the app asks.
  static MilkInfo? ofAnimal(FarmAnimal a, List<MilkInfo> all) =>
      all.where((m) => m.animalId.isNotEmpty && m.animalId == a.id).firstOrNull;

  /// The old record of a whole kind. There can be more than one.
  static MilkInfo? ofKind(String type, List<MilkInfo> all) {
    final same = all.where((m) => m.animalId.isEmpty && m.type == type).toList();
    if (same.isEmpty) return null;
    if (same.length == 1) return same.first;
    final milking = same.fold(0, (n, m) => n + m.milking);
    final milk = same.fold(0.0, (n, m) => n + m.milking * m.litres);
    return MilkInfo(id: same.first.id, type: type, milking: milking, litres: milking > 0 ? milk / milking : 0);
  }
}

/// The animals that can give milk (cows and buffaloes, no males or young ones),
/// by name.
List<FarmAnimal> milkAnimals(List<FarmAnimal> animals, DateTime now) => [
      for (final a in animals)
        if (a.canGiveMilk(now)) a,
    ]..sort((a, b) => '${a.name} ${a.tag}'.toLowerCase().compareTo('${b.name} ${b.tag}'.toLowerCase()));

/// The herd the feed is worked out for. Animals of one kind with the same milk
/// are one group, because they eat the same.
List<HerdGroup> buildHerd(List<FarmAnimal> animals, List<MilkInfo> milk, DateTime now) {
  final out = <HerdGroup>[];
  for (final kind in kAnimalKinds) {
    final mine = animals.where((a) => a.feedKind(now) == kind.key).toList();
    if (mine.isEmpty) continue;
    final byLitres = <double, List<String>>{};
    void add(double litres, FarmAnimal a) => (byLitres[litres] ??= []).add(a.id);

    final untold = <FarmAnimal>[];
    var toldMilking = 0;
    for (final a in mine) {
      final info = a.canGiveMilk(now) ? MilkInfo.ofAnimal(a, milk) : null;
      if (info != null) {
        final gives = info.milking > 0 && info.litres > 0;
        if (gives) toldMilking++;
        add(gives ? info.litres : 0, a);
      } else if (a.canGiveMilk(now)) {
        untold.add(a);
      } else {
        add(0, a);
      }
    }
    // "2 give milk" from an old record: the ones that are not named yet.
    final old = MilkInfo.ofKind(kind.key, milk);
    final oldLitres = old?.litres ?? 0;
    final left = oldLitres > 0 ? (old!.milking - toldMilking).clamp(0, untold.length).toInt() : 0;
    for (final (i, a) in untold.indexed) {
      add(i < left ? oldLitres : 0, a);
    }
    for (final litres in byLitres.keys.toList()..sort((a, b) => b.compareTo(a))) {
      final ids = byLitres[litres]!;
      out.add(HerdGroup(type: kind.key, count: ids.length, milkLitres: litres, ids: ids));
    }
  }
  return out;
}
