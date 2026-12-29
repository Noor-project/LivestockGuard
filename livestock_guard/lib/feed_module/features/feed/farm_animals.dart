import '../alerts/vaccine_record.dart';
import 'feed_item.dart';
import 'animal_kinds.dart';

/// One animal from the Animals page (collection "animals"). Only read here, so
/// the farmer adds every animal once.
class FarmAnimal {
  final String tag;
  final String name;
  final String species; // Cattle, Buffalo or Goat
  final String sex; // Female or Male
  final String breed; // written by the farmer, may be empty
  final DateTime? birth;
  const FarmAnimal({this.tag = '', this.name = '', required this.species, this.sex = '', this.breed = '', this.birth});

  factory FarmAnimal.fromMap(Map<String, dynamic> m) => FarmAnimal(
        tag: '${m['tag'] ?? ''}'.trim().toUpperCase(),
        name: '${m['name'] ?? ''}',
        species: '${m['species'] ?? ''}',
        sex: '${m['sex'] ?? ''}',
        breed: '${m['breed'] ?? ''}',
        birth: VaccineRecord.readDate(m['dateOfBirth']),
      );

  /// Whole months old, or null when the date of birth is not known.
  int? monthsOld(DateTime now) {
    final b = birth;
    if (b == null) return null;
    final months = (now.year - b.year) * 12 + now.month - b.month;
    return now.day < b.day ? months - 1 : months;
  }

  /// Calves younger than this live on milk and get no feed of their own.
  static const milkFedMonths = 6;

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

/// What the Animals page does not know: how many of one kind give milk, and how
/// much. Collection: feedHerd, one record per kind.
class MilkInfo {
  final String id;
  final String type;
  final int milking;
  final double litres; // one animal, per day
  const MilkInfo({this.id = '', required this.type, required this.milking, required this.litres});

  factory MilkInfo.fromMap(String id, Map<String, dynamic> m) {
    double number(Object? v) => v is num ? v.toDouble() : 0;
    final litres = number(m['milkLitres']);
    // Old records had the whole group: all of them gave milk, or none.
    final milking = m['milking'] ?? (litres > 0 ? m['count'] : 0);
    return MilkInfo(id: id, type: '${m['type'] ?? ''}', milking: number(milking).toInt(), litres: litres);
  }

  /// Old records can have the same kind more than once.
  static MilkInfo? of(String type, List<MilkInfo> all) {
    final same = all.where((m) => m.type == type).toList();
    if (same.isEmpty) return null;
    if (same.length == 1) return same.first;
    final milking = same.fold(0, (n, m) => n + m.milking);
    final milk = same.fold(0.0, (n, m) => n + m.milking * m.litres);
    return MilkInfo(id: same.first.id, type: type, milking: milking, litres: milking > 0 ? milk / milking : 0);
  }
}

/// Kind -> how many, in the order the screens show them.
Map<String, int> countAnimals(List<FarmAnimal> animals, DateTime now) {
  final found = <String, int>{};
  for (final a in animals) {
    final kind = a.feedKind(now);
    if (kind != null) found[kind] = (found[kind] ?? 0) + 1;
  }
  return {for (final k in kAnimalKinds) k.key: ?found[k.key]};
}

/// The herd the feed is worked out for. Animals that give milk and animals that
/// do not are separate groups, because they eat different amounts.
List<HerdGroup> buildHerd(Map<String, int> counts, List<MilkInfo> milk) {
  final out = <HerdGroup>[];
  counts.forEach((type, count) {
    final info = animalKindOf(type).givesMilk ? MilkInfo.of(type, milk) : null;
    final milking = info == null || info.litres <= 0 ? 0 : info.milking.clamp(0, count).toInt();
    if (milking > 0) out.add(HerdGroup(type: type, count: milking, milkLitres: info!.litres));
    if (count > milking) out.add(HerdGroup(type: type, count: count - milking));
  });
  return out;
}
