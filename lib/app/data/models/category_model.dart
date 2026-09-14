class CategoryModel {
  // =====================================
  // ANSWER MODE
  // =====================================

  static const String answerModeMultipleChoice = 'multiple_choice';

  static const String answerModeTextInput = 'text_input';

  // =====================================
  // PANTUN TYPE
  // =====================================

  static const String pantunTypeNasihat = 'nasihat';

  static const String pantunTypeJenaka = 'jenaka';

  static const String pantunTypeTekaTeki = 'teka_teki';

  static const String pantunTypeKiasan = 'kiasan';

  static const String pantunTypeAgama = 'agama';

  // =====================================
  // DATA
  // =====================================

  final String id;
  final int order;
  final String nama;
  final String description;

  /// Tingkat pembelajaran:
  /// pemula / menengah / mahir.
  final String level;

  /// Jenis pantun:
  /// nasihat / jenaka / teka_teki / kiasan / agama.
  final String pantunType;

  /// Cara menjawab:
  /// multiple_choice / text_input.
  final String answerMode;

  final int totalPantun;
  final bool isActive;

  CategoryModel({
    required this.id,
    required this.order,
    required this.nama,
    required this.description,
    required this.level,
    required this.pantunType,
    required this.answerMode,
    required this.totalPantun,
    required this.isActive,
  });

  // =====================================
  // FROM FIRESTORE
  // =====================================

  factory CategoryModel.fromMap(String documentId, Map<String, dynamic> map) {
    final order = map['order'] is num ? (map['order'] as num).toInt() : 0;

    final rawLevel = map['level']?.toString().trim().toLowerCase();

    final rawPantunType = map['pantunType']?.toString().trim().toLowerCase();

    final rawAnswerMode = map['answerMode']?.toString().trim().toLowerCase();

    return CategoryModel(
      id: documentId,
      order: order,
      nama: map['nama']?.toString() ?? '',
      description: map['description']?.toString() ?? '',

      // Fallback diperlukan agar data Firestore lama
      // tetap dapat dibaca sebelum proses seed ulang.
      level: _normalizeLevel(rawLevel, order),
      pantunType: _normalizePantunType(rawPantunType, order),
      answerMode: _normalizeAnswerMode(rawAnswerMode, order),

      totalPantun: map['totalPantun'] is num
          ? (map['totalPantun'] as num).toInt()
          : 0,
      isActive: map['isActive'] == true,
    );
  }

  // =====================================
  // TO MAP
  // =====================================

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'order': order,
      'nama': nama,
      'description': description,
      'level': level,
      'pantunType': pantunType,
      'answerMode': answerMode,
      'totalPantun': totalPantun,
      'isActive': isActive,
    };
  }

  // =====================================
  // GETTERS
  // =====================================

  bool get isMultipleChoice => answerMode == answerModeMultipleChoice;

  bool get isTextInput => answerMode == answerModeTextInput;

  String get levelLabel {
    switch (level) {
      case 'menengah':
        return 'Menengah';
      case 'mahir':
        return 'Mahir';
      case 'pemula':
      default:
        return 'Pemula';
    }
  }

  String get pantunTypeLabel {
    switch (pantunType) {
      case pantunTypeJenaka:
        return 'Pantun Jenaka';
      case pantunTypeTekaTeki:
        return 'Pantun Teka-Teki';
      case pantunTypeKiasan:
        return 'Pantun Kiasan';
      case pantunTypeAgama:
        return 'Pantun Agama';
      case pantunTypeNasihat:
      default:
        return 'Pantun Nasihat';
    }
  }

  String get answerModeLabel {
    if (isTextInput) {
      return 'Ketik Jawaban';
    }

    return 'Pilih Jawaban';
  }

  // =====================================
  // NORMALISASI LEVEL
  // =====================================

  static String _normalizeLevel(String? value, int order) {
    if (value == 'pemula' || value == 'menengah' || value == 'mahir') {
      return value!;
    }

    if (order >= 11 && order <= 20) {
      return 'menengah';
    }

    if (order >= 21 && order <= 30) {
      return 'mahir';
    }

    return 'pemula';
  }

  // =====================================
  // NORMALISASI JENIS PANTUN
  // =====================================

  static String _normalizePantunType(String? value, int order) {
    if (value == pantunTypeNasihat ||
        value == pantunTypeJenaka ||
        value == pantunTypeTekaTeki ||
        value == pantunTypeKiasan ||
        value == pantunTypeAgama) {
      return value!;
    }

    if (order <= 0) {
      return pantunTypeNasihat;
    }

    // Pola jenis pantun berulang setiap 10 level:
    // 1-2   Nasihat
    // 3-4   Jenaka
    // 5-6   Teka-Teki
    // 7-8   Kiasan
    // 9-10  Agama
    final position = ((order - 1) % 10) + 1;

    if (position <= 2) {
      return pantunTypeNasihat;
    }

    if (position <= 4) {
      return pantunTypeJenaka;
    }

    if (position <= 6) {
      return pantunTypeTekaTeki;
    }

    if (position <= 8) {
      return pantunTypeKiasan;
    }

    return pantunTypeAgama;
  }

  // =====================================
  // NORMALISASI CARA MENJAWAB
  // =====================================

  static String _normalizeAnswerMode(String? value, int order) {
    if (value == answerModeMultipleChoice || value == answerModeTextInput) {
      return value!;
    }

    // Pemula Level 1-10       = Pilih
    // Menengah Level 11-20    = Ketik
    // Mahir Level 21-25       = Pilih
    // Mahir Level 26-30       = Ketik
    if ((order >= 11 && order <= 20) || (order >= 26 && order <= 30)) {
      return answerModeTextInput;
    }

    return answerModeMultipleChoice;
  }
}
