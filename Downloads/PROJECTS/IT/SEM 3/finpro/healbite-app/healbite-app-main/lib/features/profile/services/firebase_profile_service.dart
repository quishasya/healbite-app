// lib/features/profile/services/firebase_profile_service.dart
// Stub layanan Firebase Auth & Cloud Firestore untuk fitur Profil Saya.

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import '../models/user_profile_model.dart';

abstract class ProfileRepository {
  Future<UserProfileModel> fetchUserProfile();
  Future<void> updateUserProfile({
    required String fullName,
    required String occupation,
    required DateTime birthDate,
    required String avatarUrl,
  });
  Future<void> updateStomachCondition(String newCondition);
  Future<void> updatePersonalTriggers(List<TriggerTagItem> triggers);
  Future<void> saveMealReminderSettings(MealReminderSettings settings);
  Future<void> signOut();
}

class FirebaseProfileService implements ProfileRepository {
  bool get _isFirebaseReady => Firebase.apps.isNotEmpty;

  @override
  Future<UserProfileModel> fetchUserProfile() async {
    if (!_isFirebaseReady) {
      return UserProfileModel.mock();
    }

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return UserProfileModel.mock();

      // TODO (Rekan Tim - Firebase): Sesuaikan nama field dengan dokumen hasil onboarding
      // di koleksi 'users/{uid}'.
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      if (!doc.exists || doc.data() == null) {
        return UserProfileModel.mock().copyWith(
          uid: user.uid,
          fullName: user.displayName ?? 'Anika Putri',
        );
      }

      return UserProfileModel.fromJson({
        'uid': user.uid,
        ...doc.data()!,
      });
    } catch (_) {
      return UserProfileModel.mock();
    }
  }

  @override
  Future<void> updateUserProfile({
    required String fullName,
    required String occupation,
    required DateTime birthDate,
    required String avatarUrl,
  }) async {
    if (!_isFirebaseReady) return;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    // TODO (Rekan Tim - Firebase Storage & Auth):
    // 1. Jika avatarUrl berupa path file lokal (dari image_picker), upload ke
    //    FirebaseStorage.instance.ref('avatars/${user.uid}.jpg') lalu ambil downloadURL.
    // 2. Sinkronkan displayName ke FirebaseAuth.instance.currentUser?.updateDisplayName(fullName).
    await user.updateDisplayName(fullName);

    await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
      'fullName': fullName,
      'occupation': occupation,
      'birthDate': birthDate.toIso8601String(),
      'age': UserProfileModel.calculateAge(birthDate),
      'avatarUrl': avatarUrl,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  @override
  Future<void> updateStomachCondition(String newCondition) async {
    if (!_isFirebaseReady) return;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
      'activeCondition': newCondition,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  @override
  Future<void> updatePersonalTriggers(List<TriggerTagItem> triggers) async {
    if (!_isFirebaseReady) return;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
      'personalTriggers': triggers.map((t) => t.toJson()).toList(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  @override
  Future<void> saveMealReminderSettings(MealReminderSettings settings) async {
    if (!_isFirebaseReady) return;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
      'mealReminderSettings': settings.toJson(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  @override
  Future<void> signOut() async {
    if (!_isFirebaseReady) return;
    await FirebaseAuth.instance.signOut();
  }
}
