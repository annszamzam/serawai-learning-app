import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models/user_model.dart';

class AuthService {
  // =====================================
  // FIREBASE
  // =====================================

  final FirebaseAuth _auth = FirebaseAuth.instance;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // =====================================
  // KONFIGURASI USER BARU
  // =====================================

  static const int initialLevel = 1;

  static const String initialUserLevel = 'pemula';

  // =====================================
  // CURRENT USER
  // =====================================

  User? get currentUser => _auth.currentUser;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // =====================================
  // REGISTER
  // =====================================

  Future<User?> register({
    required String nama,
    required String email,
    required String password,
  }) async {
    User? createdUser;

    try {
      // =================================
      // 1. NORMALISASI INPUT
      // =================================

      final cleanName = nama.trim();

      final cleanEmail = email.trim();

      // =================================
      // 2. BUAT AKUN FIREBASE AUTH
      // =================================

      final credential = await _auth.createUserWithEmailAndPassword(
        email: cleanEmail,
        password: password,
      );

      createdUser = credential.user;

      if (createdUser == null) {
        throw Exception('Gagal membuat akun pengguna.');
      }

      // =================================
      // 3. UPDATE DISPLAY NAME
      // =================================

      await createdUser.updateDisplayName(cleanName);

      // =================================
      // 4. MODEL USER
      // =================================

      final userModel = UserModel(
        uid: createdUser.uid,
        nama: cleanName,
        email: cleanEmail,
        role: 'user',
      );

      // =================================
      // 5. SIMPAN PROFILE FIRESTORE
      // =================================

      await _firestore.collection('users').doc(createdUser.uid).set({
        ...userModel.toMap(),

        // =============================
        // SISTEM LEVEL
        // =============================

        // Level tertinggi yang
        // diperbolehkan untuk dibuka.
        'highestUnlockedCategory': initialLevel,

        // Level pengguna saat ini.
        'currentLevel': initialLevel,

        // Tingkat kemampuan:
        // Level 1-10   = Pemula
        // Level 11-20  = Menengah
        // Level 21-30  = Mahir
        'userLevel': initialUserLevel,

        // =============================
        // PROGRESS
        // =============================
        'totalPantunCompleted': 0,

        'totalCategoriesCompleted': 0,

        // =============================
        // TIMESTAMP
        // =============================
        'createdAt': FieldValue.serverTimestamp(),
      });

      debugPrint('==============================');

      debugPrint('REGISTER BERHASIL');

      debugPrint(
        'UID          : '
        '${createdUser.uid}',
      );

      debugPrint(
        'Nama         : '
        '$cleanName',
      );

      debugPrint(
        'Level awal   : '
        '$initialLevel',
      );

      debugPrint(
        'Tingkat awal : '
        '$initialUserLevel',
      );

      debugPrint('==============================');

      return createdUser;
    } catch (e) {
      debugPrint('ERROR REGISTER: $e');

      // Jika Firebase Auth berhasil dibuat
      // tetapi Firestore gagal disimpan,
      // hapus akun agar tidak meninggalkan
      // user tanpa profile.
      if (createdUser != null) {
        try {
          await createdUser.delete();

          debugPrint(
            'Akun Auth dibatalkan karena '
            'pembuatan profile gagal.',
          );
        } catch (deleteError) {
          debugPrint(
            'Gagal rollback akun Auth: '
            '$deleteError',
          );
        }
      }

      rethrow;
    }
  }

  // =====================================
  // LOGIN
  // =====================================

  Future<User?> login({required String email, required String password}) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      debugPrint(
        'Login berhasil: '
        '${credential.user?.uid}',
      );

      return credential.user;
    } catch (e) {
      debugPrint('ERROR LOGIN: $e');

      rethrow;
    }
  }

  // =====================================
  // LOGOUT
  // =====================================

  Future<void> logout() async {
    try {
      await _auth.signOut();

      debugPrint('Logout berhasil.');
    } catch (e) {
      debugPrint('ERROR LOGOUT: $e');

      rethrow;
    }
  }
}
