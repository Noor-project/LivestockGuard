import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../screens/farm_service.dart';

class VaccinationRecord {
  final String animalTag;
  final String vaccineName;
  final DateTime dateGiven;
  final DateTime? nextDueDate;
  final String notes;
  final String? givenBy;
  final bool courseCompleted;
  final bool isExtraDose;
  final String? documentId;

  const VaccinationRecord({
    required this.animalTag,
    required this.vaccineName,
    required this.dateGiven,
    this.nextDueDate,
    this.notes = '',
    this.givenBy,
    this.courseCompleted = false,
    this.isExtraDose = false,
    this.documentId,
  });

  Map<String, dynamic> toMap(String farmId) {
    return {
      'farmId': farmId,
      'animalTag': animalTag.trim().toUpperCase(),
      'vaccineName': vaccineName,
      'dateGiven': Timestamp.fromDate(dateGiven),
      'nextDueDate': nextDueDate == null
          ? null
          : Timestamp.fromDate(nextDueDate!),
      'notes': notes,
      'givenBy': givenBy,
      'courseCompleted': courseCompleted,
      'isExtraDose': isExtraDose,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  factory VaccinationRecord.fromMap(
    Map<String, dynamic> data, {
    required String documentId,
  }) {
    DateTime? readDate(dynamic value) {
      if (value is Timestamp) return value.toDate();
      if (value is DateTime) return value;
      if (value is String) return DateTime.tryParse(value);
      return null;
    }

    return VaccinationRecord(
      animalTag: (data['animalTag'] as String? ?? '').trim().toUpperCase(),
      vaccineName: data['vaccineName'] as String? ?? '',
      dateGiven: readDate(data['dateGiven']) ?? DateTime.now(),
      nextDueDate: readDate(data['nextDueDate']),
      notes: data['notes'] as String? ?? '',
      givenBy: data['givenBy'] as String?,
      courseCompleted: data['courseCompleted'] as bool? ?? false,
      isExtraDose: data['isExtraDose'] as bool? ?? false,
      documentId: documentId,
    );
  }
}

class VaccinationStore {
  VaccinationStore._();

  static final ValueNotifier<List<VaccinationRecord>> vaccinations =
      ValueNotifier<List<VaccinationRecord>>([]);

  static Future<void> loadVaccinations() async {
    final farmId = await FarmService.currentFarmId();
    if (farmId == null || farmId.isEmpty) {
      throw Exception('No farm is linked to the current user.');
    }

    final snapshot = await FirebaseFirestore.instance
        .collection('vaccinations')
        .where('farmId', isEqualTo: farmId)
        .get();

    final loadedRecords = snapshot.docs.map((doc) {
      return VaccinationRecord.fromMap(doc.data(), documentId: doc.id);
    }).toList();

    loadedRecords.sort((a, b) => b.dateGiven.compareTo(a.dateGiven));
    vaccinations.value = loadedRecords;
  }

  static Future<void> addVaccination(VaccinationRecord record) async {
    final farmId = await FarmService.currentFarmId();
    if (farmId == null || farmId.isEmpty) {
      throw Exception('No farm is linked to the current user.');
    }

    final normalizedRecord = VaccinationRecord(
      animalTag: record.animalTag.trim().toUpperCase(),
      vaccineName: record.vaccineName,
      dateGiven: record.dateGiven,
      nextDueDate: record.nextDueDate,
      notes: record.notes,
      givenBy: record.givenBy,
      courseCompleted: record.courseCompleted,
      isExtraDose: record.isExtraDose,
      documentId: record.documentId,
    );

    final docRef = await FirebaseFirestore.instance
        .collection('vaccinations')
        .add(normalizedRecord.toMap(farmId));

    final savedRecord = VaccinationRecord(
      animalTag: normalizedRecord.animalTag,
      vaccineName: normalizedRecord.vaccineName,
      dateGiven: normalizedRecord.dateGiven,
      nextDueDate: normalizedRecord.nextDueDate,
      notes: normalizedRecord.notes,
      givenBy: normalizedRecord.givenBy,
      courseCompleted: normalizedRecord.courseCompleted,
      isExtraDose: normalizedRecord.isExtraDose,
      documentId: docRef.id,
    );

    vaccinations.value = [...vaccinations.value, savedRecord];
  }

  static Future<void> markCourseCompleted(VaccinationRecord record) async {
    final farmId = await FarmService.currentFarmId();
    if (farmId == null || farmId.isEmpty) {
      throw Exception('No farm is linked to the current user.');
    }
    final documentId = record.documentId;
    if (documentId == null || documentId.isEmpty) {
      throw Exception('This vaccination record has no Firestore document ID.');
    }

    final docRef = FirebaseFirestore.instance
        .collection('vaccinations')
        .doc(documentId);
    final snapshot = await docRef.get();
    if (!snapshot.exists || snapshot.data()?['farmId'] != farmId) {
      throw Exception('The vaccination record was not found for this farm.');
    }

    await docRef.update({
      'courseCompleted': true,
      'nextDueDate': null,
      'completedAt': FieldValue.serverTimestamp(),
    });

    vaccinations.value = vaccinations.value.map((item) {
      if (item.documentId != documentId) return item;
      return VaccinationRecord(
        animalTag: item.animalTag,
        vaccineName: item.vaccineName,
        dateGiven: item.dateGiven,
        nextDueDate: null,
        notes: item.notes,
        givenBy: item.givenBy,
        courseCompleted: true,
        isExtraDose: item.isExtraDose,
        documentId: item.documentId,
      );
    }).toList();
  }

  static Future<void> removeVaccination(VaccinationRecord record) async {
    final farmId = await FarmService.currentFarmId();
    if (farmId == null || farmId.isEmpty) {
      throw Exception('No farm is linked to the current user.');
    }
    final documentId = record.documentId;
    if (documentId == null || documentId.isEmpty) {
      throw Exception('This vaccination record has no Firestore document ID.');
    }

    final docRef = FirebaseFirestore.instance
        .collection('vaccinations')
        .doc(documentId);
    final snapshot = await docRef.get();
    if (!snapshot.exists || snapshot.data()?['farmId'] != farmId) {
      throw Exception('The vaccination record was not found for this farm.');
    }

    await docRef.delete();
    vaccinations.value = vaccinations.value
        .where((item) => item.documentId != documentId)
        .toList();
  }
}
