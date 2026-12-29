import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../farm/farm_service.dart';
import 'cloudinary_service.dart';

class AnimalRecord {
  final String name;
  final String tag;
  final String species;
  final String sex;
  final String breed;
  final String? dateOfBirth;
  final double? weightKg;
  final Uint8List? imageBytes;
  final String? imageUrl;
  final String? documentId;

  const AnimalRecord({
    required this.name,
    required this.tag,
    required this.species,
    required this.sex,
    this.breed = '',
    this.dateOfBirth,
    this.weightKg,
    this.imageBytes,
    this.imageUrl,
    this.documentId,
  });
}

class AnimalStore {
  AnimalStore._();

  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  static final ValueNotifier<List<AnimalRecord>> animals =
      ValueNotifier<List<AnimalRecord>>([]);

  static CollectionReference<Map<String, dynamic>> get _animalsCollection =>
      _db.collection('animals');

  static String _normalizeTag(String tag) => tag.trim().toUpperCase();

  static DateTime? _parseDate(String? value) {
    if (value == null || value.trim().isEmpty) return null;

    final parts = value.trim().split('/');

    if (parts.length == 3) {
      final day = int.tryParse(parts[0]);
      final month = int.tryParse(parts[1]);
      final year = int.tryParse(parts[2]);

      if (day != null && month != null && year != null) {
        final date = DateTime(year, month, day);

        if (date.year == year && date.month == month && date.day == day) {
          return date;
        }
      }
    }

    return DateTime.tryParse(value.trim());
  }

  static String? _formatDate(DateTime? date) {
    if (date == null) return null;

    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');

    return '$day/$month/${date.year}';
  }

  static double? _parseWeight(dynamic value) {
    if (value is num) {
      final weight = value.toDouble();
      return weight.isFinite && weight > 0 ? weight : null;
    }

    if (value is String) {
      final weight = double.tryParse(value.trim());

      if (weight != null && weight.isFinite && weight > 0) {
        return weight;
      }
    }

    return null;
  }

  /// Checks whether a tag is already used on the current farm.
  static Future<bool> isTagTaken(String tag) async {
    final farmId = await FarmService.currentFarmId();

    if (farmId == null || farmId.isEmpty) {
      throw Exception(
        'No farm was found for your account. '
        'Please complete farm setup first.',
      );
    }

    final normalizedTag = _normalizeTag(tag);
    if (normalizedTag.isEmpty) return false;

    final snapshot = await _animalsCollection
        .where('farmId', isEqualTo: farmId)
        .get();

    return snapshot.docs.any((document) {
      final existingTag = document.data()['tag'] as String? ?? '';
      return _normalizeTag(existingTag) == normalizedTag;
    });
  }

  /// Adds a new animal to Firestore.
  static Future<void> addAnimal(AnimalRecord animal) async {
    final farmId = await FarmService.currentFarmId();

    if (farmId == null || farmId.isEmpty) {
      throw Exception(
        'No farm was found for your account. '
        'Please complete farm setup first.',
      );
    }

    final normalizedTag = _normalizeTag(animal.tag);

    if (normalizedTag.isEmpty) {
      throw Exception('An animal tag is required.');
    }

    final weight = animal.weightKg;

    if (weight != null && (!weight.isFinite || weight <= 0)) {
      throw Exception('Animal weight must be greater than zero.');
    }

    final existingSnapshot = await _animalsCollection
        .where('farmId', isEqualTo: farmId)
        .get();

    final duplicateExists = existingSnapshot.docs.any((document) {
      final existingTag = document.data()['tag'] as String? ?? '';
      return _normalizeTag(existingTag) == normalizedTag;
    });

    if (duplicateExists) {
      throw Exception('DUPLICATE_ANIMAL_TAG');
    }

    final date = _parseDate(animal.dateOfBirth);

    String? imageUrl;

    if (animal.imageBytes != null) {
      imageUrl = await CloudinaryService.uploadImage(animal.imageBytes!);
    }

    final document = await _animalsCollection.add({
      'farmId': farmId,
      'name': animal.name.trim(),
      'tag': normalizedTag,
      'species': animal.species,
      'sex': animal.sex,
      'breed': animal.breed.trim(),
      'dateOfBirth': date == null ? null : Timestamp.fromDate(date),
      'weightKg': weight,
      'imageUrl': imageUrl,
      'createdAt': FieldValue.serverTimestamp(),
    });

    final savedAnimal = AnimalRecord(
      name: animal.name.trim(),
      tag: normalizedTag,
      species: animal.species,
      sex: animal.sex,
      breed: animal.breed.trim(),
      dateOfBirth: _formatDate(date),
      weightKg: weight,
      imageBytes: animal.imageBytes,
      imageUrl: imageUrl,
      documentId: document.id,
    );

    animals.value = [...animals.value, savedAnimal];
  }

  /// Updates an existing animal without creating a new animal document.
  ///
  /// If the tag changes, existing vaccination records for the same farm
  /// are updated to use the new tag.
  static Future<AnimalRecord> updateAnimal(
    AnimalRecord animal, {
    bool removePhoto = false,
  }) async {
    final farmId = await FarmService.currentFarmId();
    final documentId = animal.documentId;

    if (farmId == null || farmId.isEmpty) {
      throw Exception('Unable to identify the current farm.');
    }

    if (documentId == null || documentId.isEmpty) {
      throw Exception(
        'This animal has no saved Firestore document ID. '
        'Reload the animals and try again.',
      );
    }

    final document = _animalsCollection.doc(documentId);
    final existingDocument = await document.get();

    if (!existingDocument.exists ||
        existingDocument.data()?['farmId'] != farmId) {
      throw Exception('Animal not found for this farm.');
    }

    final normalizedTag = _normalizeTag(animal.tag);

    if (normalizedTag.isEmpty) {
      throw Exception('An animal tag is required.');
    }

    final weight = animal.weightKg;

    if (weight != null && (!weight.isFinite || weight <= 0)) {
      throw Exception('Animal weight must be greater than zero.');
    }

    // Do not allow another animal on this farm to use the same tag.
    final snapshot = await _animalsCollection
        .where('farmId', isEqualTo: farmId)
        .get();

    final duplicateExists = snapshot.docs.any((item) {
      if (item.id == documentId) return false;

      final existingTag = item.data()['tag'] as String? ?? '';
      return _normalizeTag(existingTag) == normalizedTag;
    });

    if (duplicateExists) {
      throw Exception('DUPLICATE_ANIMAL_TAG');
    }

    final oldTag = _normalizeTag(
      existingDocument.data()?['tag'] as String? ?? '',
    );

    final date = _parseDate(animal.dateOfBirth);

    String? imageUrl = existingDocument.data()?['imageUrl'] as String?;

    if (animal.imageBytes != null) {
      // A new photo was selected.
      imageUrl = await CloudinaryService.uploadImage(animal.imageBytes!);
    } else if (removePhoto) {
      // The user chose to remove the existing photo.
      imageUrl = null;
    }

    final updatedAnimal = AnimalRecord(
      name: animal.name.trim(),
      tag: normalizedTag,
      species: animal.species,
      sex: animal.sex,
      breed: animal.breed.trim(),
      dateOfBirth: _formatDate(date),
      weightKg: weight,
      imageBytes: animal.imageBytes,
      imageUrl: imageUrl,
      documentId: documentId,
    );

    // If the tag is changing, update the vaccination references first.
    // Each batch contains at most 450 writes.
    if (oldTag != normalizedTag) {
      final vaccineSnapshot = await _db
          .collection('vaccinations')
          .where('farmId', isEqualTo: farmId)
          .get();

      final matchingRecords = vaccineSnapshot.docs.where((item) {
        final recordTag = _normalizeTag(
          item.data()['animalTag'] as String? ?? '',
        );

        return recordTag == oldTag;
      }).toList();

      for (var start = 0; start < matchingRecords.length; start += 450) {
        final batch = _db.batch();

        final end = start + 450 < matchingRecords.length
            ? start + 450
            : matchingRecords.length;

        for (var i = start; i < end; i++) {
          batch.update(matchingRecords[i].reference, {
            'animalTag': normalizedTag,
          });
        }

        await batch.commit();
      }
    }

    // Update the existing animal document, preserving its document ID.
    await document.update({
      'name': updatedAnimal.name,
      'tag': updatedAnimal.tag,
      'species': updatedAnimal.species,
      'sex': updatedAnimal.sex,
      'breed': updatedAnimal.breed,
      'dateOfBirth': date == null ? null : Timestamp.fromDate(date),
      'weightKg': weight,
      'imageUrl': imageUrl,
      'updatedAt': FieldValue.serverTimestamp(),
    });

    // Update the local list used by the app.
    animals.value = animals.value.map((item) {
      if (item.documentId != documentId) return item;
      return updatedAnimal;
    }).toList();

    return updatedAnimal;
  }

  /// Loads animals belonging to the current farm.
  static Future<void> loadAnimals() async {
    final farmId = await FarmService.currentFarmId();

    if (farmId == null || farmId.isEmpty) {
      animals.value = [];

      throw Exception(
        'No farm was found for your account. '
        'Please complete farm setup first.',
      );
    }

    final snapshot = await _animalsCollection
        .where('farmId', isEqualTo: farmId)
        .get();

    final loadedAnimals = snapshot.docs.map((document) {
      final data = document.data();

      final rawDate = data['dateOfBirth'];
      DateTime? date;

      if (rawDate is Timestamp) {
        date = rawDate.toDate();
      } else if (rawDate is String) {
        date = _parseDate(rawDate);
      }

      return AnimalRecord(
        name: data['name'] as String? ?? '',
        tag: _normalizeTag(data['tag'] as String? ?? ''),
        species: data['species'] as String? ?? '',
        sex: data['sex'] as String? ?? '',
        breed: data['breed'] as String? ?? '',
        dateOfBirth: _formatDate(date),
        weightKg: _parseWeight(data['weightKg']),
        imageUrl: data['imageUrl'] as String?,
        documentId: document.id,
      );
    }).toList();

    animals.value = loadedAnimals;
  }

  /// Deletes an animal document from Firestore.
  static Future<void> removeAnimal(AnimalRecord animal) async {
    final farmId = await FarmService.currentFarmId();

    if (farmId == null || farmId.isEmpty) {
      throw Exception('Unable to identify the current farm.');
    }

    if (animal.documentId == null || animal.documentId!.isEmpty) {
      throw Exception(
        'This animal has no saved Firestore document. '
        'Reload the animals and try again.',
      );
    }

    final document = _animalsCollection.doc(animal.documentId);
    final snapshot = await document.get();

    if (!snapshot.exists || snapshot.data()?['farmId'] != farmId) {
      throw Exception(
        'This animal does not belong to the current farm '
        'or no longer exists.',
      );
    }

    await document.delete();

    animals.value = animals.value
        .where((item) => item.documentId != animal.documentId)
        .toList();
  }
}
