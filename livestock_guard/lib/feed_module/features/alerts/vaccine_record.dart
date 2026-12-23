import 'package:cloud_firestore/cloud_firestore.dart';
import '../feed/feed_constants.dart';

/// Names in Minahal's collection. If she uses other names, change them only here.
class VaccineNames {
  static const collection = 'vaccinations';
  static const animalTag = 'animalTag';
  static const vaccineName = 'vaccineName';
  static const dateGiven = 'dateGiven';
  static const nextDueDate = 'nextDueDate';
  static const courseCompleted = 'courseCompleted';

  static const animals = 'animals';
  static const tag = 'tag';
  static const name = 'name';
}

/// The alert starts when this many days are left.
const int kVaccineWarnDays = 5;

/// One vaccination that was given, as Minahal's page saves it. Only read here.
class VaccineRecord {
  final String id;
  final String animalTag;
  final String vaccineName;
  final DateTime? dateGiven;
  final DateTime? nextDueDate;
  final bool courseCompleted;
  const VaccineRecord({
    required this.id,
    required this.animalTag,
    required this.vaccineName,
    this.dateGiven,
    this.nextDueDate,
    this.courseCompleted = false,
  });

  factory VaccineRecord.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? const <String, dynamic>{};
    return VaccineRecord(
      id: d.id,
      animalTag: '${m[VaccineNames.animalTag] ?? ''}',
      vaccineName: '${m[VaccineNames.vaccineName] ?? ''}',
      dateGiven: readDate(m[VaccineNames.dateGiven]),
      nextDueDate: readDate(m[VaccineNames.nextDueDate]),
      courseCompleted: m[VaccineNames.courseCompleted] == true,
    );
  }

  /// The team saves dates as Timestamp; a date written as text also works.
  static DateTime? readDate(Object? v) => switch (v) {
        final Timestamp t => t.toDate(),
        final DateTime d => d,
        final String s => DateTime.tryParse(s),
        _ => null,
      };
}

/// The vaccinations that still have to be given and are due within
/// [kVaccineWarnDays] days, or are late already.
///
/// A dose counts as given when its course is completed, or when a later dose
/// of the same vaccine is recorded for the same animal.
List<VaccineRecord> dueVaccines(List<VaccineRecord> all, DateTime now) =>
    openVaccines(all).where((r) => daysBetween(now, r.nextDueDate!) <= kVaccineWarnDays).toList();

/// Every dose that still has to be given, also far in the future.
List<VaccineRecord> openVaccines(List<VaccineRecord> all) {
  bool given(VaccineRecord r) =>
      r.courseCompleted ||
      all.any((x) =>
          x.id != r.id &&
          x.animalTag == r.animalTag &&
          x.vaccineName == r.vaccineName &&
          x.dateGiven != null &&
          r.dateGiven != null &&
          x.dateGiven!.isAfter(r.dateGiven!));

  return [
    for (final r in all)
      if (r.nextDueDate != null && !given(r)) r,
  ]..sort((a, b) => a.nextDueDate!.compareTo(b.nextDueDate!));
}
