import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/gamification_summary_model.dart';
import '../models/leaderboard_model.dart';
import '../models/xp_award_model.dart';

class GamificationService {
  String get baseUrl {
    const customUrl = String.fromEnvironment('NLP_BASE_URL');

    if (customUrl.isNotEmpty) {
      return customUrl;
    }

    if (kIsWeb) {
      return 'http://127.0.0.1:8000';
    }

    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000';
    }

    return 'http://127.0.0.1:8000';
  }

  Future<String> _idToken() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw Exception('Pengguna belum login.');
    }

    final token = await user.getIdToken();

    if (token == null || token.isEmpty) {
      throw Exception('Firebase ID token tidak tersedia.');
    }

    return token;
  }

  Map<String, dynamic> _decodeResponse(http.Response response) {
    final decoded = jsonDecode(response.body);

    if (decoded is! Map<String, dynamic>) {
      throw Exception('Format response gamifikasi tidak valid.');
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final detail = decoded['detail']?.toString() ?? response.body;
      throw Exception(detail);
    }

    return decoded;
  }

  Future<XpAwardModel> completeAttempt({
    required String attemptId,
    required String pantunId,
  }) async {
    final token = await _idToken();

    final response = await http
        .post(
          Uri.parse('$baseUrl/gamification/complete'),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
          body: jsonEncode({
            'attemptId': attemptId,
            'pantunId': pantunId,
          }),
        )
        .timeout(const Duration(seconds: 30));

    return XpAwardModel.fromMap(_decodeResponse(response));
  }

  Future<GamificationSummaryModel> getSummary() async {
    final token = await _idToken();

    final response = await http
        .get(
          Uri.parse('$baseUrl/gamification/summary'),
          headers: {
            'Authorization': 'Bearer $token',
          },
        )
        .timeout(const Duration(seconds: 30));

    return GamificationSummaryModel.fromMap(_decodeResponse(response));
  }

  Future<LeaderboardModel> getWeeklyLeaderboard() async {
    final token = await _idToken();

    final response = await http
        .get(
          Uri.parse('$baseUrl/gamification/leaderboard'),
          headers: {
            'Authorization': 'Bearer $token',
          },
        )
        .timeout(const Duration(seconds: 30));

    return LeaderboardModel.fromMap(_decodeResponse(response));
  }
}
