import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class UserDataService {
  static final _db = FirebaseFirestore.instance;

  static DocumentReference<Map<String, dynamic>>? get _userDoc {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return null;
    return _db.collection('users').doc(uid);
  }

  static Future<void> saveProfile({
    required double weightKg,
    required double heightCm,
    required int age,
    required String gender,
    required String goal,
    required String activity,
    required List<String> preferences,
    required String allergyText,
  }) async {
    await _userDoc?.set({
      'weightKg': weightKg,
      'heightCm': heightCm,
      'age': age,
      'gender': gender,
      'goal': goal,
      'activity': activity,
      'preferences': preferences,
      'allergyText': allergyText,
      'onboardingDone': true,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  static Future<Map<String, dynamic>?> loadProfile() async {
    final snap = await _userDoc?.get();
    return snap?.data();
  }
}