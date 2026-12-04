import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../data/models/food_product.dart';

class ScanHistoryService {
  final _firestore = FirebaseFirestore.instance;

  Future<({String status, String? warning})> saveScanResult(FoodProduct product) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return (status: 'Aman', warning: null);

    // 1. Ambil daftar pemicu dari profil user di Firestore
    final userDoc = await _firestore.collection('users').doc(uid).get();
    final triggers = List<String>.from(userDoc.data()?['foodTriggers'] ?? []);

    // 2. Gabungkan nama & merek produk (tambahkan ${product.ingredients ?? ''} jika ada di model)
    final text = '${product.name ?? ''} ${product.brand ?? ''}'.toLowerCase();

    // Kamus sinonim/merek untuk kategori pemicu umum
    const synonyms = <String, List<String>>{
      'soda': ['sprite', 'cola', 'fanta', 'pepsi', 'soda', 'karbonasi', 'carbonated', 'sparkling', 'big cola', 'aw'],
      'kopi': ['kopi', 'coffee', 'caffeine', 'kafein', 'espresso', 'latte', 'cappuccino', 'americano', 'kopiko', 'good day', 'nescafe'],
      'pedas': ['pedas', 'spicy', 'cabai', 'cabe', 'chili', 'balado', 'sambal', 'lada', 'merica', 'hot'],
      'cokelat': ['cokelat', 'coklat', 'chocolate', 'cocoa', 'kakao', 'milo', 'ovaltine', 'silverqueen'],
      'asam': ['asam', 'acid', 'sitrat', 'citric', 'lemon', 'jeruk', 'cuka', 'vinegar', 'asam jawa'],
      'susu': ['susu', 'milk', 'dairy', 'cream', 'krim', 'keju', 'cheese', 'yogurt'],
    };

    // 3. Cocokkan pemicu user dengan produk
    final matched = triggers.where((t) {
      final key = t.toLowerCase().trim();
      if (key.isEmpty) return false;
      if (text.contains(key)) return true;

      for (final entry in synonyms.entries) {
        if (key.contains(entry.key) && entry.value.any(text.contains)) {
          return true;
        }
      }
      return false;
    }).toList();

    final isWaspada = matched.isNotEmpty;
    final status = isWaspada ? 'Waspada' : 'Aman';
    
    final warning = isWaspada 
        ? 'Waspada! Produk ini berkaitan dengan pemicu lambungmu: ${matched.join(', ')}.'
        : 'Aman! Produk ini bebas dari pemicu lambung yang terdaftar di profilmu.';

    // 4. Simpan ke Firestore
    await _firestore.collection('users').doc(uid).collection('scan_history').add({
      'foodName': product.name ?? 'Produk Tanpa Nama',
      'brand': product.brand ?? '',
      'status': status,
      'warning': warning,
      'timestamp': FieldValue.serverTimestamp(),
    });

    return (status: status, warning: warning);
  }
}