import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../screens/dashboard/dashboard_logic.dart' show isVaccineDue;
import '../feed/feed_constants.dart';

/// Names in Minahal's collection. If she uses other names, change them only here.
class VaccineNames {
  static const collection = 'vaccinations';
  static const animalTag = 'animalTag';
  static const vaccineName = 'vaccineName';
  static const dateGiven = 'dateGiven';
  static const nextDueDate = 'nextDueDate';
  static const courseCompleted = 'courseCompleted';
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
      animalTag: '${m[VaccineNames.animalTag] ?? ''}'.trim().toUpperCase(),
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

/// Without the vaccinations of animals that were removed from the farm: their
/// records stay in Firestore, but nobody has to be vaccinated any more.
List<VaccineRecord> vaccinesOfHerd(List<VaccineRecord> all, Iterable<String> tags) {
  final here = tags.toSet();
  return all.where((r) => r.animalTag.isEmpty || here.contains(r.animalTag)).toList();
}

/// The vaccinations that still have to be given and are due within
/// [kVaccineWarnDays] days, or are late already.
List<VaccineRecord> dueVaccines(List<VaccineRecord> all, DateTime now) =>
    openVaccines(all).where((r) => daysBetween(now, r.nextDueDate!) <= kVaccineWarnDays).toList();

/// Every dose that still has to be given, also far in the future. As on the
/// Vaccination page, a dose is open until its course is marked as completed.
List<VaccineRecord> openVaccines(List<VaccineRecord> all) => [
      for (final r in all)
        if (r.nextDueDate != null && !r.courseCompleted) r,
    ]..sort((a, b) => a.nextDueDate!.compareTo(b.nextDueDate!));

/// The number for the Home page, by the same rule as its own card.
int countDue(List<VaccineRecord> all, DateTime now) => all
    .where((r) => isVaccineDue(nextDueDate: r.nextDueDate, courseCompleted: r.courseCompleted, now: now))
    .length;
