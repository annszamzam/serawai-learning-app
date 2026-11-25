import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/models/category_model.dart';
import '../../../data/models/category_progress_model.dart';
import '../../../data/services/category_service.dart';
import '../../../data/services/progress_service.dart';
import '../../../routes/app_routes.dart';

class KategoriController extends GetxController {
  // =====================================
  // SERVICES
  // =====================================

  final CategoryService _categoryService = Get.find<CategoryService>();

  final ProgressService _progressService = Get.find<ProgressService>();

  // =====================================
  // DATA
  // =====================================

  final categories = <CategoryModel>[].obs;

  final categoryProgress = <String, CategoryProgressModel?>{}.obs;

  // =====================================
  // SCROLL POSITION
  // =====================================

  /// ScrollController halaman daftar level.
  ///
  /// Controller ini sengaja diletakkan di
  /// KategoriController supaya posisi scroll
  /// tidak hilang ketika pengguna masuk ke
  /// halaman pantun kemudian kembali lagi.
  final ScrollController levelScrollController = ScrollController();

  /// Offset scroll terakhir.
  double _savedScrollOffset = 0.0;

  // =====================================
  // UI STATE
  // =====================================

  final isLoading = false.obs;

  final errorMessage = ''.obs;

  // =====================================
  // USER LEARNING STATE
  // =====================================

  final highestUnlockedCategory = 1.obs;

  final currentLevel = 1.obs;

  final userLevel = 'pemula'.obs;

  // =====================================
  // INIT
  // =====================================

  @override
  void onInit() {
    super.onInit();

    // Simpan posisi setiap kali
    // pengguna melakukan scroll.
    levelScrollController.addListener(_rememberScrollPosition);

    loadData();
  }

  // =====================================
  // CLOSE
  // =====================================

  @override
  void onClose() {
    levelScrollController.removeListener(_rememberScrollPosition);

    levelScrollController.dispose();

    super.onClose();
  }

  // =====================================
  // SIMPAN POSISI SCROLL
  // =====================================

  void _rememberScrollPosition() {
    if (!levelScrollController.hasClients) {
      return;
    }

    _savedScrollOffset = levelScrollController.offset;
  }

  /// Dipanggil sebelum berpindah halaman.
  void saveScrollPosition() {
    if (!levelScrollController.hasClients) {
      return;
    }

    _savedScrollOffset = levelScrollController.offset;

    debugPrint(
      'Posisi level disimpan: '
      '$_savedScrollOffset',
    );
  }

  // =====================================
  // KEMBALIKAN POSISI SCROLL
  // =====================================

  void restoreScrollPosition() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!levelScrollController.hasClients) {
        return;
      }

      final position = levelScrollController.position;

      final safeOffset = _savedScrollOffset
          .clamp(position.minScrollExtent, position.maxScrollExtent)
          .toDouble();

      // Jangan melakukan jump jika
      // posisi memang sudah sama.
      if ((levelScrollController.offset - safeOffset).abs() < 1) {
        return;
      }

      levelScrollController.jumpTo(safeOffset);

      debugPrint(
        'Posisi level dikembalikan: '
        '$safeOffset',
      );
    });
  }

  // =====================================
  // LOAD SEMUA DATA
  // =====================================

  Future<void> loadData() async {
    // Simpan posisi sebelum Obx mengganti
    // ListView menjadi loading indicator.
    saveScrollPosition();

    try {
      isLoading.value = true;
      errorMessage.value = '';

      await _progressService.ensureLearningProfile();

      final unlockedFuture = _progressService.getHighestUnlockedCategory();

      final currentLevelFuture = _progressService.getCurrentLevel();

      final categoriesFuture = _categoryService.getActiveCategories();

      final unlocked = await unlockedFuture;

      final level = await currentLevelFuture;

      final result = await categoriesFuture;

      final filteredCategories = result.where((category) {
        return category.order >= 1 &&
            category.order <= ProgressService.maxLevel;
      }).toList()..sort((a, b) => a.order.compareTo(b.order));

      highestUnlockedCategory.value = unlocked;

      currentLevel.value = level;

      userLevel.value = _progressService.calculateUserLevel(level);

      categories.assignAll(filteredCategories);

      await _loadCategoryProgress(filteredCategories);

      debugPrint('==============================');

      debugPrint('DATA LEVEL BERHASIL DIMUAT');

      debugPrint(
        'Level saat ini       : '
        '${currentLevel.value}',
      );

      debugPrint(
        'Level terbuka sampai : '
        '${highestUnlockedCategory.value}',
      );

      debugPrint(
        'Tingkat pengguna     : '
        '${userLevel.value}',
      );

      debugPrint(
        'Jumlah level aktif   : '
        '${categories.length}',
      );

      debugPrint(
        'Scroll tersimpan     : '
        '$_savedScrollOffset',
      );

      debugPrint('==============================');
    } catch (e) {
      errorMessage.value =
          'Gagal mengambil data '
          'level pembelajaran.';

      debugPrint('ERROR LOAD CATEGORY: $e');
    } finally {
      isLoading.value = false;

      // ListView sebelumnya sempat hilang
      // karena loading. Setelah kembali
      // muncul, kembalikan posisi scroll.
      restoreScrollPosition();
    }
  }

  // =====================================
  // LOAD PROGRESS SETIAP LEVEL
  // =====================================

  Future<void> _loadCategoryProgress(List<CategoryModel> categoryList) async {
    if (categoryList.isEmpty) {
      categoryProgress.clear();
      return;
    }

    try {
      final entries = await Future.wait(
        categoryList.map((category) async {
          final progress = await _progressService.getCategoryProgress(
            category.id,
          );

          return MapEntry<String, CategoryProgressModel?>(
            category.id,
            progress,
          );
        }),
      );

      categoryProgress.assignAll(
        Map<String, CategoryProgressModel?>.fromEntries(entries),
      );
    } catch (e) {
      debugPrint('ERROR LOAD CATEGORY PROGRESS: $e');

      rethrow;
    }
  }

  // =====================================
  // REFRESH PROGRESS
  // =====================================

  Future<void> refreshProgress() async {
    // Simpan posisi sebelum progress berubah.
    saveScrollPosition();

    try {
      await _progressService.ensureLearningProfile();

      final unlocked = await _progressService.getHighestUnlockedCategory();

      final level = await _progressService.getCurrentLevel();

      highestUnlockedCategory.value = unlocked;

      currentLevel.value = level;

      userLevel.value = _progressService.calculateUserLevel(level);

      await _loadCategoryProgress(categories.toList());

      debugPrint('==============================');

      debugPrint('PROGRESS LEVEL DI-REFRESH');

      debugPrint('Level saat ini       : $level');

      debugPrint(
        'Level terbuka sampai : '
        '$unlocked',
      );

      debugPrint(
        'Tingkat              : '
        '${userLevel.value}',
      );

      debugPrint(
        'Scroll               : '
        '$_savedScrollOffset',
      );

      debugPrint('==============================');
    } catch (e) {
      debugPrint(
        'ERROR REFRESH LEVEL '
        'PROGRESS: $e',
      );
    } finally {
      restoreScrollPosition();
    }
  }

  // =====================================
  // PROGRESS HELPERS
  // =====================================

  CategoryProgressModel? getProgress(CategoryModel category) {
    return categoryProgress[category.id];
  }

  int completedPantunCount(CategoryModel category) {
    final completed = getProgress(category)?.completedPantunIds.length ?? 0;

    if (category.totalPantun <= 0) {
      return completed;
    }

    return completed.clamp(0, category.totalPantun).toInt();
  }

  double progressValue(CategoryModel category) {
    if (category.totalPantun <= 0) {
      return 0;
    }

    return (completedPantunCount(category) / category.totalPantun)
        .clamp(0.0, 1.0)
        .toDouble();
  }

  bool isCompleted(CategoryModel category) {
    return getProgress(category)?.completed == true;
  }

  bool isUnlocked(CategoryModel category) {
    return category.order <= highestUnlockedCategory.value;
  }

  bool isCurrentLevel(CategoryModel category) {
    return category.order == currentLevel.value;
  }

  // =====================================
  // GROUP HELPERS
  // =====================================

  List<CategoryModel> categoriesInRange(int minLevel, int maxLevel) {
    return categories.where((category) {
      return category.order >= minLevel && category.order <= maxLevel;
    }).toList();
  }

  String getLevelGroup(int level) {
    return _progressService.calculateUserLevel(level);
  }

  // =====================================
  // BUKA LEVEL
  // =====================================

  Future<void> openCategory(CategoryModel category) async {
    if (!isUnlocked(category)) {
      Get.snackbar(
        'Level @number terkunci'.trParams({
          'number': '${category.order}',
        }),
        'Selesaikan Level @number terlebih dahulu.'.trParams({
          'number': '${category.order - 1}',
        }),
        snackPosition: SnackPosition.BOTTOM,
      );

      return;
    }

    // ===================================
    // PENTING:
    // SIMPAN POSISI SEBELUM PINDAH
    // ===================================

    saveScrollPosition();

    debugPrint(
      'Membuka Level '
      '${category.order}',
    );

    debugPrint(
      'Scroll sebelum pindah: '
      '$_savedScrollOffset',
    );

    await Get.toNamed(Routes.pantun, arguments: category);

    // ===================================
    // KEMBALI DARI LEVEL
    // ===================================

    // Refresh progress saja.
    // Jangan reset daftar level.
    await refreshProgress();

    // Pastikan posisi kembali lagi.
    restoreScrollPosition();
  }
}
