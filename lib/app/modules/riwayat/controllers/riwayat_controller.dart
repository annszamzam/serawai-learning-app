import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../../../data/models/latihan_history_model.dart';
import '../../../data/services/history_service.dart';

class RiwayatController extends GetxController {
  // =====================================
  // SERVICE
  // =====================================

  final HistoryService _historyService = Get.find<HistoryService>();

  // =====================================
  // STATE
  // =====================================

  final histories = <LatihanHistoryModel>[].obs;

  final isLoading = false.obs;

  final errorMessage = ''.obs;

  // =====================================
  // INIT
  // =====================================

  @override
  void onInit() {
    super.onInit();

    loadHistories();
  }

  // =====================================
  // LOAD HISTORY
  // =====================================

  Future<void> loadHistories() async {
    try {
      isLoading.value = true;

      errorMessage.value = '';

      final result = await _historyService.getHistories();

      histories.assignAll(result);

      debugPrint(
        'Riwayat dimuat: '
        '${histories.length}',
      );
    } catch (e) {
      errorMessage.value = 'Gagal mengambil riwayat latihan.';

      debugPrint('ERROR LOAD HISTORY: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // =====================================
  // TOTAL LATIHAN
  // =====================================

  int get totalLatihan => histories.length;

  // =====================================
  // TOTAL PANTUN UNIK
  // =====================================

  int get totalPantunDipelajari {
    final pantunIds = <String>{};

    for (final history in histories) {
      if (history.pantunId.isNotEmpty) {
        pantunIds.add(history.pantunId);
      }
    }

    return pantunIds.length;
  }

  // =====================================
  // RATA-RATA NILAI
  // =====================================

  double get averageScore {
    if (histories.isEmpty) {
      return 0;
    }

    double total = 0;

    for (final history in histories) {
      total += history.score;
    }

    return total / histories.length;
  }

  // =====================================
  // NILAI TERTINGGI
  // =====================================

  double get highestScore {
    if (histories.isEmpty) {
      return 0;
    }

    double highest = histories.first.score;

    for (final history in histories) {
      if (history.score > highest) {
        highest = history.score;
      }
    }

    return highest;
  }

  // =====================================
  // TOTAL BENAR
  // =====================================

  int get totalBenar {
    int total = 0;

    for (final history in histories) {
      total += history.correctCount;
    }

    return total;
  }

  // =====================================
  // TOTAL SALAH
  // =====================================

  int get totalSalah {
    int total = 0;

    for (final history in histories) {
      total += history.wrongCount;
    }

    return total;
  }

  // =====================================
  // AKURASI USER
  // =====================================

  double get accuracy {
    final totalAnswers = totalBenar + totalSalah;

    if (totalAnswers == 0) {
      return 0;
    }

    return totalBenar / totalAnswers * 100;
  }

  // =====================================
  // STATISTIK MODE JAWABAN
  // =====================================

  int get multipleChoiceAttempts {
    return histories
        .where((history) => history.answerMode == 'multiple_choice')
        .length;
  }

  int get textInputAttempts {
    return histories
        .where((history) => history.answerMode == 'text_input')
        .length;
  }

  // =====================================
  // STATISTIK TINGKAT
  // =====================================

  int get pemulaAttempts {
    return histories
        .where((history) => history.difficultyLevel == 'pemula')
        .length;
  }

  int get menengahAttempts {
    return histories
        .where((history) => history.difficultyLevel == 'menengah')
        .length;
  }

  int get mahirAttempts {
    return histories
        .where((history) => history.difficultyLevel == 'mahir')
        .length;
  }
}
