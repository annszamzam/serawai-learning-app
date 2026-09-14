class QuestionModel {
  final String id;
  final String pantunId;
  final int lineIndex;
  final String template;
  final String referenceAnswer;

  /// Untuk mode multiple_choice berisi pilihan jawaban.
  /// Untuk mode text_input boleh kosong.
  final List<String> options;

  final String targetRhyme;
  final String explanation;

  QuestionModel({
    required this.id,
    required this.pantunId,
    required this.lineIndex,
    required this.template,
    required this.referenceAnswer,
    required this.options,
    required this.targetRhyme,
    required this.explanation,
  });

  factory QuestionModel.fromMap(String documentId, Map<String, dynamic> map) {
    final rawOptions = map['options'];

    final options = rawOptions is List
        ? rawOptions
              .map((item) => item.toString())
              .where((item) => item.trim().isNotEmpty)
              .toList()
        : <String>[];

    return QuestionModel(
      id: documentId,
      pantunId: map['pantunId']?.toString() ?? '',
      lineIndex: map['lineIndex'] is num
          ? (map['lineIndex'] as num).toInt()
          : 0,
      template: map['template']?.toString() ?? '',
      referenceAnswer: map['referenceAnswer']?.toString() ?? '',
      options: options,
      targetRhyme: map['targetRhyme']?.toString() ?? '',
      explanation: map['explanation']?.toString() ?? '',
    );
  }

  bool get hasOptions => options.isNotEmpty;
}
