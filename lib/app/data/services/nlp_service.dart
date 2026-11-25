import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/nlp_result_model.dart';

class NlpService {
  // =====================================
  // BASE URL NLP
  // =====================================

  String get baseUrl {
    const customUrl = String.fromEnvironment(
      'NLP_BASE_URL',
    );

    if (customUrl.isNotEmpty) {
      return customUrl;
    }

    // Flutter Web
    if (kIsWeb) {
      return 'http://127.0.0.1:8000';
    }

    // Android Emulator
    if (
        defaultTargetPlatform ==
        TargetPlatform.android
    ) {
      return 'http://10.0.2.2:8000';
    }

    // Windows / macOS / Linux
    return 'http://127.0.0.1:8000';
  }

  // =====================================
  // ANALISIS JAWABAN
  // =====================================

  Future<NlpResultModel> analyzeAnswer({
    required String pantunId,
    required String questionId,
    required String userAnswer,
    required String attemptId,
  }) async {
    try {
      // =================================
      // FIREBASE USER
      // =================================

      final user =
          FirebaseAuth.instance.currentUser;

      if (user == null) {
        throw Exception(
          'Pengguna belum login.',
        );
      }

      // =================================
      // FIREBASE ID TOKEN
      // =================================

      final idToken =
          await user.getIdToken();

      if (
          idToken == null ||
          idToken.isEmpty
      ) {
        throw Exception(
          'Firebase ID token tidak tersedia.',
        );
      }

      // =================================
      // ENDPOINT
      // =================================

      final uri = Uri.parse(
        '$baseUrl/analyze',
      );

      debugPrint(
        'Menghubungi NLP API: $uri',
      );

      // =================================
      // REQUEST
      // =================================

      final response = await http
          .post(
            uri,
            headers: {
              'Content-Type':
                  'application/json',
              'Authorization':
                  'Bearer $idToken',
            },
            body: jsonEncode({
              'pantunId': pantunId,
              'questionId': questionId,
              'userAnswer': userAnswer,
              'attemptId': attemptId,
            }),
          )
          .timeout(
            const Duration(
              seconds: 30,
            ),
          );

      debugPrint(
        'NLP Status Code: '
        '${response.statusCode}',
      );

      debugPrint(
        'NLP Response: '
        '${response.body}',
      );

      // =================================
      // VALIDASI RESPONSE
      // =================================

      if (response.statusCode != 200) {
        throw Exception(
          'NLP API error '
          '${response.statusCode}: '
          '${response.body}',
        );
      }

      final decoded =
          jsonDecode(
            response.body,
          );

      if (
          decoded
          is! Map<String, dynamic>
      ) {
        throw Exception(
          'Format response NLP '
          'tidak valid.',
        );
      }

      return NlpResultModel.fromMap(
        decoded,
      );
    } catch (e) {
      debugPrint(
        'ERROR NLP SERVICE: $e',
      );

      rethrow;
    }
  }
}