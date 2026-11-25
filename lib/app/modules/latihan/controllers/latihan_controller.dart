import 'dart:math';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/models/answer_history_model.dart';
import '../../../data/models/category_model.dart';
import '../../../data/models/latihan_history_model.dart';
import '../../../data/models/nlp_result_model.dart';
import '../../../data/models/xp_award_model.dart';
import '../../../data/models/pantun_model.dart';
import '../../../data/models/question_model.dart';
import '../../../data/services/history_service.dart';
import '../../../data/services/gamification_service.dart';
import '../../../data/services/nlp_service.dart';
import '../../../data/services/pantun_service.dart';
import '../../../data/services/progress_service.dart';
import '../../../routes/app_routes.dart';
import '../../kategori/controllers/kategori_controller.dart';

class LatihanController extends GetxController {
  // =====================================
  // SERVICES
  // =====================================

  final PantunService _pantunService = Get.find<PantunService>();

  final HistoryService _historyService = Get.find<HistoryService>();

  final GamificationService _gamificationService =
      Get.find<GamificationService>();

  final NlpService _nlpService = Get.find<NlpService>();

  final ProgressService _progressService = Get.find<ProgressService>();

  // =====================================
  // DATA UTAMA
  // =====================================

  late final PantunModel pantun;
  late final CategoryModel category;

  // =====================================
  // INPUT JAWABAN TEKS
  // =====================================

  /// Digunakan ketika:
  /// answerMode = text_input.
  final TextEditingController typedAnswerController = TextEditingController();

  // =====================================
  // STATE SOAL
  // =====================================

  final questions = <QuestionModel>[].obs;

  final currentIndex = 0.obs;

  final selectedAnswer = ''.obs;

  final displayedOptions = <String>[].obs;

  final isLoading = false.obs;

  final isChecking = false.obs;

  final isAnswered = false.obs;

  final isCorrect = false.obs;

  final errorMessage = ''.obs;

  // =====================================
  // STATE HASIL
  // =====================================

  final correctCount = 0.obs;

  final wrongCount = 0.obs;

  final isSavingResult = false.obs;

  final resultSaved = false.obs;

  final progressSaved = false.obs;

  final xpSaved = false.obs;

  final xpAward = Rxn<XpAwardModel>();

  final xpError = ''.obs;

  // Tujuan tombol Lanjutkan pada dialog hasil latihan.
  PantunModel? nextPantun;
  CategoryModel? nextPantunCategory;
  bool canContinueToNextPantun = false;
  String? continueDisabledReason;

  late String attemptId;

  // =====================================
  // NLP
  // =====================================

  final nlpResult = Rxn<NlpResultModel>();

  // =====================================
  // HISTORY JAWABAN
  // =====================================

  final answerHistory = <AnswerHistoryModel>[].obs;

  // =====================================
  // GETTER MODE JAWABAN
  // =====================================

  bool get isMultipleChoice => category.isMultipleChoice;

  bool get isTextInput => category.isTextInput;

  String get answerModeLabel => category.answerModeLabel;

  String get answerInstruction {
    if (isTextInput) {
      return ('Ketik sendiri kata yang paling tepat ' 'untuk melengkapi pantun.').tr;
    }

    return ('Pilih kata yang paling tepat ' 'untuk melengkapi pantun.').tr;
  }

  bool get hasAnswer => selectedAnswer.value.trim().isNotEmpty;

  // =====================================
  // GETTER SOAL
  // =====================================

  QuestionModel? get currentQuestion {
    if (questions.isEmpty) {
      return null;
    }

    if (currentIndex.value < 0 || currentIndex.value >= questions.length) {
      return null;
    }

    return questions[currentIndex.value];
  }

  int get currentNumber {
    if (questions.isEmpty) {
      return 0;
    }

    return currentIndex.value + 1;
  }

  int get totalQuestions => questions.length;

  bool get isLastQuestion {
    if (questions.isEmpty) {
      return true;
    }

    return currentIndex.value == questions.length - 1;
  }

  double get score {
    if (questions.isEmpty) {
      return 0;
    }

    return correctCount.value / questions.length * 100;
  }

  bool get isPassed => score >= ProgressService.passingScore;

  // =====================================
  // INIT
  // =====================================

  @override
  void onInit() {
    super.onInit();

    attemptId = _createAttemptId();

    final arguments = Get.arguments;

    if (arguments is Map &&
        arguments['pantun'] is PantunModel &&
        arguments['category'] is CategoryModel) {
      pantun = arguments['pantun'] as PantunModel;

      category = arguments['category'] as CategoryModel;

      debugPrint('==============================');

      debugPrint('LATIHAN DIBUKA');

      debugPrint(
        'Level       : '
        '${category.order}',
      );

      debugPrint(
        'Tingkat     : '
        '${category.levelLabel}',
      );

      debugPrint(
        'Jenis       : '
        '${category.pantunTypeLabel}',
      );

      debugPrint(
        'Cara jawab  : '
        '${category.answerModeLabel}',
      );

      debugPrint(
        'Pantun      : '
        '${pantun.id}',
      );

      debugPrint('==============================');

      loadQuestions();

      return;
    }

    errorMessage.value =
        'Data pantun atau kategori ' 'tidak ditemukan.';

    debugPrint(
      'ERROR ARGUMENT LATIHAN: '
      '$arguments',
    );
  }

  @override
  void onClose() {
    typedAnswerController.dispose();

    super.onClose();
  }

  // =====================================
  // LOAD QUESTIONS
  // =====================================

  Future<void> loadQuestions() async {
    try {
      isLoading.value = true;

      errorMessage.value = '';

      final result = await _pantunService.getQuestions(pantun.id);

      questions.assignAll(result);

      currentIndex.value = 0;

      correctCount.value = 0;

      wrongCount.value = 0;

      answerHistory.clear();

      resultSaved.value = false;

      progressSaved.value = false;

      xpSaved.value = false;
      xpAward.value = null;
      xpError.value = '';

      nlpResult.value = null;

      _prepareCurrentQuestion();

      debugPrint(
        'Jumlah soal: '
        '${questions.length}',
      );

      debugPrint(
        'Mode latihan: '
        '${category.answerMode}',
      );
    } catch (e) {
      errorMessage.value = 'Gagal mengambil soal latihan.';

      debugPrint('ERROR LOAD QUESTIONS: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // =====================================
  // SIAPKAN SOAL
  // =====================================

  void _prepareCurrentQuestion() {
    selectedAnswer.value = '';

    typedAnswerController.clear();

    isAnswered.value = false;

    isCorrect.value = false;

    nlpResult.value = null;

    final question = currentQuestion;

    if (question == null) {
      displayedOptions.clear();

      return;
    }

    // =================================
    // MODE PILIH JAWABAN
    // =================================

    if (isMultipleChoice) {
      final options = List<String>.from(question.options)
        ..removeWhere((option) => option.trim().isEmpty)
        ..shuffle();

      displayedOptions.assignAll(options);

      return;
    }

    // =================================
    // MODE KETIK
    // =================================

    displayedOptions.clear();
  }

  // =====================================
  // PILIH JAWABAN
  // =====================================

  void selectAnswer(String answer) {
    if (!isMultipleChoice || isAnswered.value || isChecking.value) {
      return;
    }

    selectedAnswer.value = answer.trim();
  }

  // =====================================
  // KETIK JAWABAN
  // =====================================

  void setTypedAnswer(String answer) {
    if (!isTextInput || isAnswered.value || isChecking.value) {
      return;
    }

    selectedAnswer.value = answer;
  }

  // =====================================
  // ANALISIS NLP
  // =====================================

  Future<void> checkAnswer() async {
    if (isAnswered.value || isChecking.value) {
      return;
    }

    final question = currentQuestion;

    if (question == null) {
      return;
    }

    final answer = selectedAnswer.value.trim();

    // =================================
    // VALIDASI JAWABAN
    // =================================

    if (answer.isEmpty) {
      Get.snackbar(
        isTextInput ? 'Ketik jawaban'.tr : 'Pilih jawaban'.tr,
        isTextInput
            ? ('Silakan ketik jawaban ' 'terlebih dahulu.').tr
            : ('Silakan pilih salah satu ' 'jawaban terlebih dahulu.').tr,
        snackPosition: SnackPosition.BOTTOM,
      );

      return;
    }

    // =================================
    // VALIDASI OPTIONS
    // =================================

    if (isMultipleChoice && displayedOptions.isEmpty) {
      Get.snackbar(
        'Pilihan jawaban belum tersedia'.tr,
        ('Soal ini belum mempunyai ' 'pilihan jawaban. ' 'Periksa dataset soal.').tr,
        snackPosition: SnackPosition.BOTTOM,
      );

      return;
    }

    try {
      isChecking.value = true;

      // Simpan versi jawaban yang
      // sudah dibersihkan.
      selectedAnswer.value = answer;

      // =================================
      // KIRIM KE NLP BACKEND
      // =================================

      final result = await _nlpService.analyzeAnswer(
        pantunId: pantun.id,
        questionId: question.id,
        userAnswer: answer,
        attemptId: attemptId,
      );

      // =================================
      // HASIL NLP
      // =================================

      nlpResult.value = result;

      isCorrect.value = result.isCorrect;

      isAnswered.value = true;

      // =================================
      // HITUNG BENAR / SALAH
      // =================================

      if (result.isCorrect) {
        correctCount.value++;
      } else {
        wrongCount.value++;
      }

      // =================================
      // SIMPAN DETAIL JAWABAN
      // =================================

      answerHistory.add(
        AnswerHistoryModel(
          questionId: question.id,

          lineIndex: question.lineIndex,

          selectedAnswer: answer,

          referenceAnswer: question.referenceAnswer,

          semanticScore: result.semanticScore,

          contextScore: result.contextScore,

          rhymeScore: result.rhymeScore,

          finalScore: result.finalScore,

          isCorrect: result.isCorrect,

          explanation: result.explanation,
        ),
      );

      // =================================
      // DEBUG
      // =================================

      debugPrint('==============================');

      debugPrint('HASIL ANALISIS NLP');

      debugPrint(
        'Level       : '
        '${category.order}',
      );

      debugPrint(
        'Tingkat     : '
        '${category.level}',
      );

      debugPrint(
        'Jenis       : '
        '${category.pantunType}',
      );

      debugPrint(
        'Mode        : '
        '${category.answerMode}',
      );

      debugPrint(
        'Question ID : '
        '${question.id}',
      );

      debugPrint(
        'Jawaban User: '
        '$answer',
      );

      debugPrint(
        'Referensi   : '
        '${question.referenceAnswer}',
      );

      debugPrint(
        'Makna       : '
        '${result.semanticScore}',
      );

      debugPrint(
        'Konteks     : '
        '${result.contextScore}',
      );

      debugPrint(
        'Rima        : '
        '${result.rhymeScore}',
      );

      debugPrint(
        'Final NLP   : '
        '${result.finalScore}',
      );

      debugPrint(
        'Benar       : '
        '${result.isCorrect}',
      );

      debugPrint('==============================');
    } catch (e) {
      debugPrint(
        'ERROR CHECK ANSWER NLP: '
        '$e',
      );

      Get.snackbar(
        'NLP tidak dapat diakses'.tr,
        ('Pastikan server NLP sedang ' 'berjalan dan alamat API ' 'sudah benar.').tr,
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isChecking.value = false;
    }
  }

  // =====================================
  // SOAL BERIKUTNYA
  // =====================================

  Future<void> nextQuestion() async {
    if (!isAnswered.value) {
      Get.snackbar(
        'Periksa jawaban'.tr,
        ('Periksa jawaban ' 'terlebih dahulu.').tr,
        snackPosition: SnackPosition.BOTTOM,
      );

      return;
    }

    if (isLastQuestion) {
      await finishQuiz();

      return;
    }

    currentIndex.value++;

    _prepareCurrentQuestion();
  }

  // =====================================
  // SELESAIKAN LATIHAN
  // =====================================

  Future<void> finishQuiz() async {
    if (isSavingResult.value) {
      return;
    }

    try {
      isSavingResult.value = true;

      // =================================
      // 1. SIMPAN HISTORY
      // =================================

      if (!resultSaved.value) {
        final history = LatihanHistoryModel(
          // ===============================
          // PANTUN
          // ===============================
          pantunId: pantun.id,

          pantunTitle: pantun.judul,

          // ===============================
          // LEVEL / KATEGORI
          // ===============================
          categoryId: category.id,

          kategori: category.nama,

          levelNumber: category.order,

          difficultyLevel: category.level,

          pantunType: category.pantunType,

          answerMode: category.answerMode,

          // ===============================
          // HASIL
          // ===============================
          totalQuestions: questions.length,

          correctCount: correctCount.value,

          wrongCount: wrongCount.value,

          score: score,

          // ===============================
          // DETAIL NLP
          // ===============================
          answers: List<AnswerHistoryModel>.from(answerHistory),
        );

        await _historyService.saveHistory(history);

        resultSaved.value = true;

        debugPrint('History berhasil disimpan.');

        debugPrint(
          'History Level: '
          '${category.order}',
        );

        debugPrint(
          'History Tingkat: '
          '${category.level}',
        );

        debugPrint(
          'History Jenis: '
          '${category.pantunType}',
        );

        debugPrint(
          'History Mode: '
          '${category.answerMode}',
        );
      }

      // =================================
      // 2. UPDATE PROGRESS
      // =================================

      if (!progressSaved.value) {
        await _progressService.updatePantunProgress(
          categoryId: category.id,

          categoryOrder: category.order,

          totalPantun: category.totalPantun,

          pantunId: pantun.id,

          score: score,
        );

        progressSaved.value = true;

        debugPrint(
          'Progress Firestore '
          'berhasil diperbarui.',
        );

        // =================================
        // 3. REFRESH LEVEL
        // =================================

        await _refreshKategori();

        debugPrint(
          'Progress pantun berhasil '
          'diperbarui.',
        );

        debugPrint(
          'Level    : '
          '${category.order}',
        );

        debugPrint(
          'Kategori : '
          '${category.id}',
        );

        debugPrint(
          'Pantun   : '
          '${pantun.id}',
        );

        debugPrint(
          'Nilai    : '
          '$score',
        );

        debugPrint(
          'Lulus    : '
          '$isPassed',
        );
      }

      // =================================
      // 4. GAMIFIKASI / XP
      // =================================

      if (!xpSaved.value) {
        await _syncGamification();
      }

      // =================================
      // 5. SIAPKAN PANTUN BERIKUTNYA
      // =================================

      await _prepareNextPantun();

      // =================================
      // 6. TAMPILKAN HASIL
      // =================================

      showResult();
    } catch (e) {
      debugPrint(
        'ERROR FINISH QUIZ: '
        '$e',
      );

      Get.snackbar(
        'Penyimpanan bermasalah'.tr,
        ('Hasil latihan dapat dilihat, ' 'tetapi sebagian data mungkin ' 'belum tersimpan.').tr,
        snackPosition: SnackPosition.BOTTOM,
      );

      await _prepareNextPantun();
      showResult();
    } finally {
      isSavingResult.value = false;
    }
  }

  // =====================================
  // GAMIFIKASI
  // =====================================

  String _createAttemptId() {
    final randomPart = Random.secure().nextInt(0x7fffffff).toRadixString(16);
    return '${DateTime.now().microsecondsSinceEpoch}_$randomPart';
  }

  Future<void> _syncGamification() async {
    try {
      xpError.value = '';

      final award = await _gamificationService.completeAttempt(
        attemptId: attemptId,
        pantunId: pantun.id,
      );

      xpAward.value = award;
      xpSaved.value = true;

      debugPrint('==============================');
      debugPrint('XP BERHASIL DISIMPAN');
      debugPrint('Attempt ID  : $attemptId');
      debugPrint('XP diperoleh: ${award.xpAwarded}');
      debugPrint('XP mingguan : ${award.leaderboardXpAwarded}');
      debugPrint('Total XP    : ${award.totalXp}');
      debugPrint('==============================');
    } catch (error) {
      xpSaved.value = false;
      xpError.value = error.toString();

      debugPrint('ERROR GAMIFICATION: $error');
    }
  }

  Future<void> retryGamification() async {
    Get.back();
    await _syncGamification();
    showResult();
  }

  // =====================================
  // REFRESH LEVEL / KATEGORI
  // =====================================

  Future<void> _refreshKategori() async {
    try {
      if (Get.isRegistered<KategoriController>()) {
        final kategoriController = Get.find<KategoriController>();

        await kategoriController.loadData();

        debugPrint(
          'KategoriController '
          'berhasil di-refresh.',
        );

        debugPrint(
          'Level terbuka sampai: '
          '${kategoriController.highestUnlockedCategory.value}',
        );
      } else {
        debugPrint(
          'KategoriController '
          'tidak sedang aktif.',
        );
      }
    } catch (e) {
      debugPrint(
        'ERROR REFRESH KATEGORI: '
        '$e',
      );
    }
  }

  // =====================================
  // SIAPKAN PANTUN BERIKUTNYA
  // =====================================

  Future<void> _prepareNextPantun() async {
    nextPantun = null;
    nextPantunCategory = null;
    canContinueToNextPantun = false;
    continueDisabledReason = null;

    try {
      // Pastikan pantun ini memang sudah tercatat selesai.
      // Nilai minimal kelulusan tetap mengikuti ProgressService.
      final progress = await _progressService.getCategoryProgress(
        category.id,
      );

      final currentPantunCompleted =
          progress?.completedPantunIds.contains(pantun.id) ?? false;

      // Cari pantun berikutnya pada level yang sama terlebih dahulu.
      final currentCategoryPantuns =
          await _pantunService.getPantunByCategory(category.id);

      currentCategoryPantuns.sort(
        (a, b) => a.orderInCategory.compareTo(b.orderInCategory),
      );

      final currentIndex = currentCategoryPantuns.indexWhere(
        (item) => item.id == pantun.id,
      );

      if (currentIndex < 0) {
        debugPrint(
          'Pantun saat ini tidak ditemukan pada kategori ${category.id}.',
        );
        return;
      }

      if (currentIndex + 1 < currentCategoryPantuns.length) {
        nextPantun = currentCategoryPantuns[currentIndex + 1];
        nextPantunCategory = category;
        canContinueToNextPantun = currentPantunCompleted;

        if (!canContinueToNextPantun) {
          continueDisabledReason =
              'Nilai minimal @score diperlukan untuk membuka pantun berikutnya.';
        }

        return;
      }

      // Jika ini pantun terakhir pada level sekarang, cari level berikutnya.
      if (!Get.isRegistered<KategoriController>()) {
        return;
      }

      final kategoriController = Get.find<KategoriController>();
      final highestUnlockedLevel =
          await _progressService.getHighestUnlockedCategory();
      final nextCategories = kategoriController.categories
          .where((item) => item.order > category.order)
          .toList()
        ..sort((a, b) => a.order.compareTo(b.order));

      for (final candidateCategory in nextCategories) {
        final candidatePantun = await _pantunService.getPantunByCategory(
          candidateCategory.id,
        );

        if (candidatePantun.isEmpty) {
          continue;
        }

        candidatePantun.sort(
          (a, b) => a.orderInCategory.compareTo(b.orderInCategory),
        );

        nextPantun = candidatePantun.first;
        nextPantunCategory = candidateCategory;

        final nextLevelUnlocked =
            candidateCategory.order <= highestUnlockedLevel;

        canContinueToNextPantun =
            currentPantunCompleted && nextLevelUnlocked;

        if (!currentPantunCompleted) {
          continueDisabledReason =
              'Nilai minimal @score diperlukan untuk membuka pantun berikutnya.';
        } else if (!nextLevelUnlocked) {
          continueDisabledReason =
              'Selesaikan seluruh pantun pada tingkat ini untuk membuka tingkat berikutnya.';
        }

        return;
      }

      // Tidak ada pantun lagi: pengguna sudah berada di akhir materi.
      debugPrint('Tidak ada pantun berikutnya.');
    } catch (error) {
      // Gagal mencari tujuan berikutnya tidak boleh menggagalkan hasil latihan.
      debugPrint('ERROR MENYIAPKAN PANTUN BERIKUTNYA: $error');
    }
  }

  // =====================================
  // LANJUT KE PANTUN BERIKUTNYA
  // =====================================

  void continueToNextPantun() {
    final targetPantun = nextPantun;
    final targetCategory = nextPantunCategory;

    if (!canContinueToNextPantun ||
        targetPantun == null ||
        targetCategory == null) {
      return;
    }

    // Tutup dialog hasil terlebih dahulu.
    Get.back();

    // Jika masih dalam level yang sama, pertahankan daftar pantun level itu.
    // Jika pindah level, kembali ke daftar level agar tidak menyisakan daftar
    // pantun dari level sebelumnya di navigation stack.
    final detailArguments = {
      'pantun': targetPantun,
      'category': targetCategory,
    };

    if (targetCategory.id == category.id) {
      // Level sama: pertahankan halaman daftar pantun yang sedang dibuka.
      Get.until((route) => route.settings.name == Routes.pantun);

      Get.toNamed(
        Routes.pantunDetail,
        arguments: detailArguments,
      );
      return;
    }

    // Pindah level: buang daftar pantun level lama, lalu buka daftar level baru.
    // PantunDetail didorong setelah frame berikutnya agar PantunController untuk
    // level baru sudah dibuat dan tetap berada di navigation stack.
    Get.until((route) => route.settings.name == Routes.kategori);
    Get.toNamed(
      Routes.pantun,
      arguments: targetCategory,
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Get.toNamed(
        Routes.pantunDetail,
        arguments: detailArguments,
      );
    });
  }

  // =====================================
  // TAMPILKAN HASIL
  // =====================================

  void showResult() {
    Get.dialog(
      AlertDialog(
        title: Text('Latihan Selesai'.tr),

        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,

            children: [
              // ===========================
              // JUDUL
              // ===========================
              Text(
                pantun.judul,

                textAlign: TextAlign.center,

                style: const TextStyle(fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 8),

              // ===========================
              // INFORMASI LEVEL
              // ===========================
              Text(
                'Level @number • @level'.trParams({
                  'number': '${category.order}',
                  'level': category.levelLabel.tr,
                }),

                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 4),

              Text(
                '${category.pantunTypeLabel.tr} • '
                '${category.answerModeLabel.tr}',

                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 16),

              // ===========================
              // HASIL
              // ===========================
              Text(
                'Total Soal: @total'.trParams({
                  'total': '${questions.length}',
                }),
              ),

              Text(
                'Benar: @count'.trParams({
                  'count': '${correctCount.value}',
                }),
              ),

              Text(
                'Salah: @count'.trParams({
                  'count': '${wrongCount.value}',
                }),
              ),

              const SizedBox(height: 16),

              Text(
                'Nilai: @score'.trParams({
                  'score': score.toStringAsFixed(0),
                }),

                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              // ===========================
              // XP / GAMIFIKASI
              // ===========================
              if (xpSaved.value && xpAward.value != null) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Get.theme.colorScheme.tertiaryContainer,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    children: [
                      Text(
                        '+${xpAward.value!.xpAwarded} XP',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        'Poin dasar: @base • Bonus kualitas: @quality • Bonus pantun baru: @discovery'.trParams({
                          'base': '${xpAward.value!.baseXp}',
                          'quality': '${xpAward.value!.qualityBonusXp}',
                          'discovery': '${xpAward.value!.discoveryBonusXp}',
                        }),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Total XP: @xp'.trParams({
                          'xp': '${xpAward.value!.totalXp}',
                        }),
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ] else ...[
                Text(
                  'XP belum tersinkron.'.tr,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
              ],

              // ===========================
              // STATUS LULUS
              // ===========================
              if (isPassed)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,

                  children: [
                    Icon(Icons.check_circle),

                    SizedBox(width: 7),

                    Text(
                      'LULUS'.tr,

                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                )
              else
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,

                  children: [
                    Icon(Icons.info_outline),

                    SizedBox(width: 7),

                    Text(
                      'LUM LULUS'.tr,

                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),

              const SizedBox(height: 10),

              Text(
                isPassed
                    ? 'Pantun ini telah diselesaikan.'.tr
                    : 'Nilai minimal kelulusan @score. Silakan coba lagi.'.trParams({
                        'score': ProgressService.passingScore.toStringAsFixed(0),
                      }),

                textAlign: TextAlign.center,
              ),

              // ===========================
              // INFORMASI PROGRESS LEVEL
              // ===========================
              if (isPassed) ...[
                const SizedBox(height: 8),

                Text(
                  category.totalPantun <= 1
                      ? 'Jika seluruh pantun pada Level @level telah selesai, level berikutnya akan terbuka.'.trParams({
                          'level': '${category.order}',
                        })
                      : 'Selesaikan @total pantun pada Level @level untuk membuka level berikutnya.'.trParams({
                          'total': '${category.totalPantun}',
                          'level': '${category.order}',
                        }),

                  textAlign: TextAlign.center,
                ),
              ],

              // ===========================
              // ALASAN TOMBOL LANJUTKAN NONAKTIF
              // ===========================
              if (nextPantun != null &&
                  !canContinueToNextPantun &&
                  continueDisabledReason != null) ...[
                const SizedBox(height: 10),
                Text(
                  continueDisabledReason ==
                          'Nilai minimal @score diperlukan untuk membuka pantun berikutnya.'
                      ? continueDisabledReason!.trParams({
                          'score': ProgressService.passingScore
                              .toStringAsFixed(0),
                        })
                      : continueDisabledReason!.tr,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Get.theme.colorScheme.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
              ],

              // ===========================
              // STATUS SAVE
              // ===========================
              if (resultSaved.value) ...[
                const SizedBox(height: 12),

                Text(
                  'Riwayat latihan telah tersimpan.'.tr,

                  textAlign: TextAlign.center,
                ),
              ],

              if (progressSaved.value) ...[
                const SizedBox(height: 5),

                Text(
                  'Progres belajar telah diperbarui.'.tr,

                  textAlign: TextAlign.center,
                ),
              ],
            ],
          ),
        ),

        actions: [
          if (!xpSaved.value)
            TextButton(
              onPressed: retryGamification,
              child: Text('Sinkronkan XP'.tr),
            ),

          // =============================
          // ULANGI
          // =============================
          TextButton(
            onPressed: () {
              Get.back();

              restartQuiz();
            },

            child: Text('Ulangi'.tr),
          ),

          // =============================
          // LIHAT TERJEMAHAN
          // =============================
          TextButton(
            onPressed: () {
              Get.back();

              Get.offNamed(Routes.materi, arguments: pantun);
            },

            child: Text('Lihat Terjemahan'.tr),
          ),

          // =============================
          // LANJUTKAN KE PANTUN BERIKUTNYA
          // =============================
          if (nextPantun != null)
            TextButton.icon(
              onPressed: canContinueToNextPantun
                  ? continueToNextPantun
                  : null,
              icon: const Icon(Icons.arrow_forward_rounded),
              label: Text('Lanjutkan'.tr),
            ),

          // =============================
          // KEMBALI KE LEVEL
          // =============================
          ElevatedButton(onPressed: backToCategory, child: Text('Level'.tr)),
        ],
      ),

      barrierDismissible: false,
    );
  }

  // =====================================
  // KEMBALI KE HALAMAN LEVEL
  // =====================================

  Future<void> backToCategory() async {
    // Tutup dialog hasil.
    Get.back();

    // Kembali ke halaman level.
    Get.until((route) => route.settings.name == Routes.kategori);

    if (Get.isRegistered<KategoriController>()) {
      final kategoriController = Get.find<KategoriController>();

      await kategoriController.loadData();

      debugPrint('Kembali ke halaman level.');

      debugPrint(
        'Level terbuka sampai: '
        '${kategoriController.highestUnlockedCategory.value}',
      );
    }
  }

  // =====================================
  // ULANGI LATIHAN
  // =====================================

  void restartQuiz() {
    currentIndex.value = 0;

    correctCount.value = 0;

    wrongCount.value = 0;

    answerHistory.clear();

    resultSaved.value = false;

    progressSaved.value = false;

    xpSaved.value = false;
    xpAward.value = null;
    xpError.value = '';

    nextPantun = null;
    nextPantunCategory = null;
    canContinueToNextPantun = false;
    continueDisabledReason = null;

    attemptId = _createAttemptId();

    selectedAnswer.value = '';

    typedAnswerController.clear();

    isAnswered.value = false;

    isCorrect.value = false;

    isChecking.value = false;

    isSavingResult.value = false;

    nlpResult.value = null;

    _prepareCurrentQuestion();
  }
}
