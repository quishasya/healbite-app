// [AREA ANGGOTA 1 - Asya] AuthController & Riverpod Provider untuk Firebase Auth
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final authControllerProvider =
    StateNotifierProvider<AuthController, AsyncValue<void>>((ref) {
  return AuthController();
});

class AuthController extends StateNotifier<AsyncValue<void>> {
  AuthController() : super(const AsyncData(null));

  final _auth = FirebaseAuth.instance;
  final _firestore = FirebaseFirestore.instance;

  /// Daftar akun baru + buat dokumen awal user di Firestore
  Future<bool> register({
    required String email,
    required String password,
    required String phone,
    required String name, // <-- Parameter name sudah diterima di sini
  }) async {
    state = const AsyncLoading();
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final uid = credential.user!.uid;

      // SIMPAN KE FIRESTORE MENGGUNAKAN VARIABEL name DARI FORM
      await _firestore.collection('users').doc(uid).set({
        'name': name.trim(), // <-- Perbaikan di sini (pakai input user)
        'email': email.trim(),
        'phone': phone.trim(),
        'isOnboardingCompleted': false,
        'createdAt': FieldValue.serverTimestamp(),
      });

      state = const AsyncData(null);
      return true;
    } on FirebaseAuthException catch (e) {
      state = AsyncError(_mapAuthError(e.code), StackTrace.current);
      return false;
    } catch (e) {
      state = AsyncError('Terjadi kesalahan. Coba lagi.', StackTrace.current);
      return false;
    }
  }

  /// Login dengan email & kata sandi
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    state = const AsyncLoading();
    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      state = const AsyncData(null);
      return true;
    } on FirebaseAuthException catch (e) {
      state = AsyncError(_mapAuthError(e.code), StackTrace.current);
      return false;
    } catch (e) {
      state = AsyncError('Gagal masuk. Periksa koneksi internetmu.', StackTrace.current);
      return false;
    }
  }

  /// Logout (dipakai juga oleh Karin di halaman Profile)
  Future<void> logout() async {
    await _auth.signOut();
  }

  String _mapAuthError(String code) {
    switch (code) {
      case 'email-already-in-use':
        return 'Email ini sudah terdaftar. Silakan masuk.';
      case 'invalid-email':
        return 'Format email tidak valid.';
      case 'weak-password':
        return 'Kata sandi minimal 6 karakter.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email atau kata sandi salah.';
      default:
        return 'Autentikasi gagal ($code).';
    }
  }
}