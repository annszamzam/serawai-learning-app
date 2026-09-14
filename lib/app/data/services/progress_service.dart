import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models/category_progress_model.dart';

class ProgressService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final FirebaseAuth _auth = FirebaseAuth.instance;

  // =====================================
  // KONFIGURASI SISTEM LEVEL
  // =====================================

  /// Total level aplikasi.
  static const int maxLevel = 30;

  /// Level 1-10 = Pemula.
  static const int beginnerMaxLevel = 10;

  /// Level 11-20 = Menengah.
  static const int intermediateMaxLevel = 20;

  /// Nilai minimal pantun dianggap lulus.
  static const double passingScore = 70;

  // =====================================
  // CURRENT USER
  // =====================================

  User get _currentUser {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Pengguna belum login.');
    }

    return user;
  }

  // =====================================
  // NORMALISASI LEVEL
  // =====================================

  int normalizeLevel(int level) {
    if (level < 1) {
      return 1;
    }

    if (level > maxLevel) {
      return maxLevel;
    }

    return level;
  }

  // =====================================
  // USER LEVEL / TINGKAT
  // =====================================

  /// Menentukan tingkat kemampuan berdasarkan
  /// level yang sedang terbuka.
  ///
  /// Level 1-10   = Pemula
  /// Level 11-20  = Menengah
  /// Level 21-30  = Mahir
  String calculateUserLevel(int currentLevel) {
    final normalizedLevel = normalizeLevel(currentLevel);

    if (normalizedLevel <= beginnerMaxLevel) {
      return 'pemula';
    }

    if (normalizedLevel <= intermediateMaxLevel) {
      return 'menengah';
    }

    return 'mahir';
  }

  // =====================================
  // PASTIKAN LEARNING PROFILE ADA
  // =====================================

  /// Digunakan terutama untuk user lama.
  ///
  /// Field learning:
  /// - highestUnlockedCategory
  /// - currentLevel
  /// - userLevel
  /// - totalPantunCompleted
  /// - totalCategoriesCompleted
  Future<void> ensureLearningProfile() async {
    try {
      final user = _currentUser;

      final userRef = _firestore.collection('users').doc(user.uid);

      final document = await userRef.get();

      if (!document.exists) {
        return;
      }

      final data = document.data() ?? {};

      final updates = <String, dynamic>{};

      // =================================
      // HIGHEST UNLOCKED LEVEL
      // =================================

      int unlockedLevel = 1;

      final rawUnlocked = data['highestUnlockedCategory'];

      if (rawUnlocked is num) {
        unlockedLevel = normalizeLevel(rawUnlocked.toInt());
      }

      if (!data.containsKey('highestUnlockedCategory')) {
        updates['highestUnlockedCategory'] = 1;

        unlockedLevel = 1;
      } else if (rawUnlocked is num && rawUnlocked.toInt() != unlockedLevel) {
        // Memperbaiki data lama apabila
        // nilainya lebih dari Level 30
        // atau kurang dari Level 1.
        updates['highestUnlockedCategory'] = unlockedLevel;
      }

      // =================================
      // CURRENT LEVEL
      // =================================

      final rawCurrentLevel = data['currentLevel'];

      if (!data.containsKey('currentLevel')) {
        // User lama langsung mengikuti
        // progress terakhirnya.
        updates['currentLevel'] = unlockedLevel;
      } else if (rawCurrentLevel is num) {
        final safeCurrentLevel = normalizeLevel(rawCurrentLevel.toInt());

        // currentLevel tidak boleh
        // melebihi level yang sudah terbuka.
        final synchronizedLevel = safeCurrentLevel > unlockedLevel
            ? unlockedLevel
            : safeCurrentLevel;

        if (rawCurrentLevel.toInt() != synchronizedLevel) {
          updates['currentLevel'] = synchronizedLevel;
        }
      } else {
        updates['currentLevel'] = unlockedLevel;
      }

      // =================================
      // USER LEVEL / TINGKAT
      // =================================

      final correctUserLevel = calculateUserLevel(unlockedLevel);

      final oldUserLevel = data['userLevel']?.toString().toLowerCase();

      // Tidak hanya menambah jika kosong,
      // tetapi juga memperbaiki data user
      // lama dari pembagian 1-8 / 9-16.
      if (oldUserLevel != correctUserLevel) {
        updates['userLevel'] = correctUserLevel;
      }

      // =================================
      // TOTAL PANTUN SELESAI
      // =================================

      if (!data.containsKey('totalPantunCompleted')) {
        updates['totalPantunCompleted'] = 0;
      }

      // =================================
      // TOTAL LEVEL SELESAI
      // =================================

      if (!data.containsKey('totalCategoriesCompleted')) {
        updates['totalCategoriesCompleted'] = 0;
      }

      // =================================
      // UPDATE FIRESTORE
      // =================================

      if (updates.isNotEmpty) {
        await userRef.set(updates, SetOptions(merge: true));

        debugPrint(
          'Learning profile user '
          'berhasil disinkronkan.',
        );
      }
    } catch (e) {
      debugPrint('ERROR ENSURE LEARNING PROFILE: $e');

      rethrow;
    }
  }

  // =====================================
  // HIGHEST UNLOCKED CATEGORY / LEVEL
  // =====================================

  Future<int> getHighestUnlockedCategory() async {
    final user = _currentUser;

    await ensureLearningProfile();

    final document = await _firestore.collection('users').doc(user.uid).get();

    final data = document.data();

    if (data == null) {
      return 1;
    }

    final value = data['highestUnlockedCategory'];

    if (value is num) {
      return normalizeLevel(value.toInt());
    }

    return 1;
  }

  // =====================================
  // CURRENT LEVEL
  // =====================================

  Future<int> getCurrentLevel() async {
    final user = _currentUser;

    await ensureLearningProfile();

    final document = await _firestore.collection('users').doc(user.uid).get();

    final data = document.data();

    if (data == null) {
      return 1;
    }

    final value = data['currentLevel'];

    if (value is num) {
      return normalizeLevel(value.toInt());
    }

    return getHighestUnlockedCategory();
  }

  // =====================================
  // GET CATEGORY PROGRESS
  // =====================================

  Future<CategoryProgressModel?> getCategoryProgress(String categoryId) async {
    final user = _currentUser;

    final document = await _firestore
        .collection('users')
        .doc(user.uid)
        .collection('progress')
        .doc(categoryId)
        .get();

    if (!document.exists) {
      return null;
    }

    final data = document.data();

    if (data == null) {
      return null;
    }

    return CategoryProgressModel.fromMap(data);
  }

  // =====================================
  // SIMPAN HASIL PANTUN
  // =====================================

  Future<void> updatePantunProgress({
    required String categoryId,
    required int categoryOrder,
    required int totalPantun,
    required String pantunId,
    required double score,
  }) async {
    try {
      final user = _currentUser;

      // =================================
      // VALIDASI LEVEL
      // =================================

      if (categoryOrder < 1 || categoryOrder > maxLevel) {
        throw Exception(
          'Level kategori tidak valid. '
          'Level harus berada antara '
          '1 sampai $maxLevel.',
        );
      }

      if (totalPantun <= 0) {
        throw Exception(
          'Jumlah pantun dalam level '
          'harus lebih dari 0.',
        );
      }

      final userRef = _firestore.collection('users').doc(user.uid);

      final progressRef = userRef.collection('progress').doc(categoryId);

      final progressDocument = await progressRef.get();

      final oldData = progressDocument.data() ?? {};

      // =================================
      // COMPLETED PANTUN
      // =================================

      final completedPantunIds = List<String>.from(
        oldData['completedPantunIds'] ?? [],
      );

      // =================================
      // BEST SCORES
      // =================================

      final rawBestScores =
          oldData['bestScores'] as Map<String, dynamic>? ?? {};

      final bestScores = <String, double>{};

      for (final entry in rawBestScores.entries) {
        bestScores[entry.key] = entry.value is num
            ? (entry.value as num).toDouble()
            : 0;
      }

      // =================================
      // UPDATE BEST SCORE
      // =================================

      final previousBest = bestScores[pantunId] ?? 0;

      if (score > previousBest) {
        bestScores[pantunId] = score;
      }

      // =================================
      // PANTUN LULUS?
      // =================================

      if (score >= passingScore && !completedPantunIds.contains(pantunId)) {
        completedPantunIds.add(pantunId);
      }

      // =================================
      // LEVEL / CATEGORY COMPLETED?
      // =================================

      final categoryCompleted = completedPantunIds.length >= totalPantun;

      final previouslyCompleted = oldData['completed'] == true;

      // =================================
      // SIMPAN PROGRESS LEVEL
      // =================================

      await progressRef.set({
        'categoryId': categoryId,

        'categoryOrder': categoryOrder,

        'completedPantunIds': completedPantunIds,

        'bestScores': bestScores,

        'completed': categoryCompleted,

        'updatedAt': FieldValue.serverTimestamp(),

        if (categoryCompleted && !previouslyCompleted)
          'completedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      // =================================
      // UPDATE USER PROFILE
      // =================================

      if (categoryCompleted) {
        await _updateUserLevelAfterCategory(
          userRef: userRef,
          completedCategoryOrder: categoryOrder,
        );
      }

      // =================================
      // RECALCULATE GLOBAL PROGRESS
      // =================================

      await _recalculateUserProgress();

      debugPrint('==============================');

      debugPrint('PROGRESS BERHASIL DIPERBARUI');

      debugPrint(
        'Level        : '
        '$categoryOrder',
      );

      debugPrint(
        'Kategori ID  : '
        '$categoryId',
      );

      debugPrint(
        'Pantun ID    : '
        '$pantunId',
      );

      debugPrint(
        'Nilai        : '
        '$score',
      );

      debugPrint(
        'Lulus pantun : '
        '${score >= passingScore}',
      );

      debugPrint(
        'Level selesai: '
        '$categoryCompleted',
      );

      debugPrint('==============================');
    } catch (e) {
      debugPrint('ERROR UPDATE PROGRESS: $e');

      rethrow;
    }
  }

  // =====================================
  // UPDATE LEVEL USER SETELAH
  // CATEGORY SELESAI
  // =====================================

  Future<void> _updateUserLevelAfterCategory({
    required DocumentReference<Map<String, dynamic>> userRef,
    required int completedCategoryOrder,
  }) async {
    final userDocument = await userRef.get();

    final userData = userDocument.data() ?? {};

    final rawCurrentUnlocked = userData['highestUnlockedCategory'];

    final currentUnlocked = rawCurrentUnlocked is num
        ? normalizeLevel(rawCurrentUnlocked.toInt())
        : 1;

    // =================================
    // LEVEL BERIKUTNYA
    // =================================

    // Jika Level 30 selesai,
    // tidak membuka Level 31.
    final int nextLevel;

    if (completedCategoryOrder >= maxLevel) {
      nextLevel = maxLevel;
    } else {
      nextLevel = completedCategoryOrder + 1;
    }

    // Level baru hanya dibuka jika
    // lebih tinggi dari progress lama.
    if (nextLevel > currentUnlocked) {
      final userLevel = calculateUserLevel(nextLevel);

      await userRef.set({
        'highestUnlockedCategory': nextLevel,

        'currentLevel': nextLevel,

        'userLevel': userLevel,
      }, SetOptions(merge: true));

      debugPrint(
        'Level baru terbuka: '
        '$nextLevel',
      );

      debugPrint(
        'Tingkat pengguna: '
        '$userLevel',
      );

      return;
    }

    // =================================
    // LEVEL 30 SUDAH SELESAI
    // =================================

    if (completedCategoryOrder == maxLevel) {
      await userRef.set({
        'highestUnlockedCategory': maxLevel,

        'currentLevel': maxLevel,

        'userLevel': 'mahir',
      }, SetOptions(merge: true));

      debugPrint(
        'Pengguna telah mencapai '
        'Level maksimum: $maxLevel.',
      );
    }
  }

  // =====================================
  // HITUNG TOTAL PROGRESS
  // =====================================

  Future<void> _recalculateUserProgress() async {
    final user = _currentUser;

    final userRef = _firestore.collection('users').doc(user.uid);

    final snapshot = await userRef.collection('progress').get();

    final completedPantunIds = <String>{};

    int completedCategories = 0;

    for (final document in snapshot.docs) {
      final data = document.data();

      // Hanya hitung progress Level 1-30.
      final categoryOrder = data['categoryOrder'];

      if (categoryOrder is! num) {
        continue;
      }

      final order = categoryOrder.toInt();

      if (order < 1 || order > maxLevel) {
        continue;
      }

      final ids = List<String>.from(data['completedPantunIds'] ?? []);

      completedPantunIds.addAll(ids);

      if (data['completed'] == true) {
        completedCategories++;
      }
    }

    // Pengamanan agar jumlah level selesai
    // tidak pernah lebih dari 30.
    if (completedCategories > maxLevel) {
      completedCategories = maxLevel;
    }

    await userRef.set({
      'totalPantunCompleted': completedPantunIds.length,

      'totalCategoriesCompleted': completedCategories,
    }, SetOptions(merge: true));
  }
}
