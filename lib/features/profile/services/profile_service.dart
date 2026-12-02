import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_profile_model.dart';

class ProfileService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<UserProfileModel> streamUserProfile(String uid) {
    return _db.collection('users').doc(uid).snapshots().map(
          (doc) => UserProfileModel.fromMap(uid, doc.data()),
        );
  }

  Stream<ScanStatsModel> streamScanStats(String uid) {
    return _db
        .collection('users')
        .doc(uid)
        .collection('scan_history')
        .snapshots()
        .map((snap) {
      if (snap.docs.isEmpty) {
        return const ScanStatsModel(suitable: 38, caution: 16, unevaluated: 7);
      }

      int suitable = 0;
      int caution = 0;
      int unevaluated = 0;

      for (final doc in snap.docs) {
        final status = (doc.data()['status'] ?? '').toString().toLowerCase();
        if (status == 'aman' || status == 'cocok') {
          suitable++;
        } else if (status == 'waspada' || status == 'perlu diperhatikan') {
          caution++;
        } else {
          unevaluated++;
        }
      }

      return ScanStatsModel(
        suitable: suitable,
        caution: caution,
        unevaluated: unevaluated,
      );
    });
  }

  Future<void> addTrigger(String uid, String trigger) {
    return _db.collection('users').doc(uid).set({
      'foodTriggers': FieldValue.arrayUnion([trigger]),
    }, SetOptions(merge: true));
  }

  Future<void> removeTrigger(String uid, String trigger) {
    return _db.collection('users').doc(uid).set({
      'foodTriggers': FieldValue.arrayRemove([trigger]),
    }, SetOptions(merge: true));
  }

  Future<void> updateHealthProfile({
    required String uid,
    required String stomachCondition,
    required String specialNote,
  }) {
    return _db.collection('users').doc(uid).set({
      'stomachCondition': stomachCondition,
      'specialNote': specialNote,
    }, SetOptions(merge: true));
  }
}