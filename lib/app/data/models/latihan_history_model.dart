import 'package:cloud_firestore/cloud_firestore.dart';

import 'answer_history_model.dart';

class LatihanHistoryModel {
  // =====================================
  // IDENTITAS HISTORY
  // =====================================

  final String id;
  final String userId;

  // =====================================
  // PANTUN
  // =====================================

  final String pantunId;
  final String pantunTitle;

  // =====================================
  // LEVEL / KATEGORI
  // =====================================

  final String categoryId;
  final String kategori;

  /// Level angka 1-30.
  final int levelNumber;

  /// pemula / menengah / mahir.
  final String difficultyLevel;

  /// nasihat / jenaka / teka_teki /
  /// kiasan / agama.
  final String pantunType;

  /// multiple_choice / text_input.
  final String answerMode;

  // =====================================
  // HASIL
  // =====================================

  final int totalQuestions;
  final int correctCount;
  final int wrongCount;
  final double score;

  // =====================================
  // DETAIL JAWABAN NLP
  // =====================================

  final List<AnswerHistoryModel> answers;

  // =====================================
  // WAKTU
  // =====================================

  final DateTime? createdAt;

  const LatihanHistoryModel({
    this.id = '',
    this.userId = '',
    required this.pantunId,
    required this.pantunTitle,
    this.categoryId = '',
    required this.kategori,
    this.levelNumber = 0,
    this.difficultyLevel = '',
    this.pantunType = '',
    this.answerMode = '',
    required this.totalQuestions,
    required this.correctCount,
    required this.wrongCount,
    required this.score,
    required this.answers,
    this.createdAt,
  });

  // =====================================
  // LABEL
  // =====================================

  String get difficultyLevelLabel {
    switch (difficultyLevel.trim().toLowerCase()) {
      case 'pemula':
        return 'Pemula';

      case 'menengah':
        return 'Menengah';

      case 'mahir':
        return 'Mahir';

      default:
        return difficultyLevel.isEmpty ? '-' : difficultyLevel;
    }
  }

  String get pantunTypeLabel {
    switch (pantunType.trim().toLowerCase()) {
      case 'nasihat':
        return 'Pantun Nasihat';

      case 'jenaka':
        return 'Pantun Jenaka';

      case 'teka_teki':
      case 'teka-teki':
        return 'Pantun Teka-Teki';

      case 'kiasan':
        return 'Pantun Kiasan';

      case 'agama':
        return 'Pantun Agama';

      default:
        return pantunType.isEmpty ? '-' : pantunType;
    }
  }

  String get answerModeLabel {
    switch (answerMode.trim().toLowerCase()) {
      case 'multiple_choice':
        return 'Pilih Jawaban';

      case 'text_input':
        return 'Ketik Jawaban';

      default:
        return answerMode.isEmpty ? '-' : answerMode;
    }
  }

  bool get isMultipleChoice {
    return answerMode == 'multiple_choice';
  }

  bool get isTextInput {
    return answerMode == 'text_input';
  }

  // =====================================
  // TO MAP
  // =====================================

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,

      'pantunId': pantunId,
      'pantunTitle': pantunTitle,

      'categoryId': categoryId,
      'kategori': kategori,

      'levelNumber': levelNumber,
      'difficultyLevel': difficultyLevel,
      'pantunType': pantunType,
      'answerMode': answerMode,

      'totalQuestions': totalQuestions,
      'correctCount': correctCount,
      'wrongCount': wrongCount,
      'score': score,

      'answers': answers.map((answer) => answer.toMap()).toList(),

      if (createdAt != null) 'createdAt': Timestamp.fromDate(createdAt!),
    };
  }

  // =====================================
  // FROM MAP
  // =====================================

  factory LatihanHistoryModel.fromMap(
    String documentId,
    Map<String, dynamic> map,
  ) {
    final parsedAnswers = <AnswerHistoryModel>[];

    final rawAnswers = map['answers'];

    if (rawAnswers is List) {
      for (final rawAnswer in rawAnswers) {
        if (rawAnswer is Map) {
          parsedAnswers.add(
            AnswerHistoryModel.fromMap(Map<String, dynamic>.from(rawAnswer)),
          );
        }
      }
    }

    DateTime? createdAt;

    final rawCreatedAt = map['createdAt'];

    if (rawCreatedAt is Timestamp) {
      createdAt = rawCreatedAt.toDate();
    } else if (rawCreatedAt is DateTime) {
      createdAt = rawCreatedAt;
    }

    return LatihanHistoryModel(
      id: documentId,

      userId: map['userId']?.toString() ?? '',

      pantunId: map['pantunId']?.toString() ?? '',

      pantunTitle: map['pantunTitle']?.toString() ?? '',

      categoryId: map['categoryId']?.toString() ?? '',

      kategori: map['kategori']?.toString() ?? '',

      levelNumber: map['levelNumber'] is num
          ? (map['levelNumber'] as num).toInt()
          : 0,

      difficultyLevel: map['difficultyLevel']?.toString() ?? '',

      pantunType: map['pantunType']?.toString() ?? '',

      answerMode: map['answerMode']?.toString() ?? '',

      totalQuestions: map['totalQuestions'] is num
          ? (map['totalQuestions'] as num).toInt()
          : 0,

      correctCount: map['correctCount'] is num
          ? (map['correctCount'] as num).toInt()
          : 0,

      wrongCount: map['wrongCount'] is num
          ? (map['wrongCount'] as num).toInt()
          : 0,

      score: map['score'] is num ? (map['score'] as num).toDouble() : 0,

      answers: parsedAnswers,

      createdAt: createdAt,
    );
  }
}
