import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models/latihan_history_model.dart';

class HistoryService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final FirebaseAuth _auth = FirebaseAuth.instance;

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
  // SAVE HISTORY
  // =====================================

  Future<String> saveHistory(LatihanHistoryModel history) async {
    try {
      final user = _currentUser;

      final historyRef = _firestore
          .collection('users')
          .doc(user.uid)
          .collection('histories')
          .doc();

      final data = history.toMap();

      // Pastikan userId tidak dapat
      // diambil dari input sembarangan.
      data['userId'] = user.uid;

      // Timestamp berasal dari server.
      data['createdAt'] = FieldValue.serverTimestamp();

      await historyRef.set(data);

      debugPrint(
        'Riwayat berhasil disimpan: '
        '${historyRef.id}',
      );

      return historyRef.id;
    } catch (e) {
      debugPrint('ERROR SAVE HISTORY: $e');

      rethrow;
    }
  }

  // =====================================
  // GET HISTORIES
  // =====================================

  Future<List<LatihanHistoryModel>> getHistories() async {
    try {
      final user = _currentUser;

      final snapshot = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('histories')
          .orderBy('createdAt', descending: true)
          .get();

      final histories = snapshot.docs.map((document) {
        return LatihanHistoryModel.fromMap(document.id, document.data());
      }).toList();

      debugPrint(
        'Jumlah riwayat: '
        '${histories.length}',
      );

      return histories;
    } catch (e) {
      debugPrint('ERROR GET HISTORIES: $e');

      rethrow;
    }
  }
}
