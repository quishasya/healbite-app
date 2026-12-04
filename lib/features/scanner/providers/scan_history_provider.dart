import 'package:cloud_firestore/cloud_firestore.dart';

class ScanHistoryProvider {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<int> watchTotalScanCount(String uid) {
    return _firestore
        .collection('users')
        .doc(uid)
        .collection('scan_history')
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }
}
