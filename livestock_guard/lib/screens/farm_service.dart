import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

// Shared helper: finds the farm that belongs to the logged-in farmer
class FarmService {
  // Returns the farm id, or null if the farmer has no farm yet
  static Future<String?> currentFarmId() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return null;
    final db = FirebaseFirestore.instance;
    try {
      final userDoc = await db.collection('users').doc(user.uid).get();
      final saved = userDoc.data()?['farmId'] as String?;
      if (saved != null && saved.isNotEmpty) return saved;

      final farms = await db
          .collection('farms')
          .where('ownerId', isEqualTo: user.uid)
          .limit(1)
          .get();
      return farms.docs.isEmpty ? null : farms.docs.first.id;
    } catch (_) {
      return null;
    }
  }
}
