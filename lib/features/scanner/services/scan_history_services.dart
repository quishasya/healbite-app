import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../data/models/food_product.dart';

class ScanHistoryService {
  final _firestore = FirebaseFirestore.instance;

  Future<void> saveScanResult(FoodProduct product) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    try {
      await _firestore
          .collection('users')
          .doc(uid)
          .collection('scan_history')
          .add({
        'foodName': product.name ?? 'Produk Tanpa Nama',
        'brand': product.brand ?? '',
        'status': 'Aman', // Bisa disesuaikan dengan logic status produk kamu
        'timestamp': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Gagal menyimpan riwayat scan: $e');
    }
  }
}