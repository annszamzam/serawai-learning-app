import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/models/category_model.dart';
import '../../../data/models/pantun_model.dart';
import '../../../data/services/pantun_service.dart';
import '../../../data/services/progress_service.dart';
import '../../../routes/app_routes.dart';

class PantunController extends GetxController {
  // =====================================
  // SERVICE
  // =====================================

  final PantunService _pantunService =
      Get.find<PantunService>();

  final ProgressService _progressService =
      Get.find<ProgressService>();

  // =====================================
  // DATA KATEGORI
  // =====================================

  late final CategoryModel category;

  // =====================================
  // STATE
  // =====================================

  final pantunList = <PantunModel>[].obs;

  final completedPantunIds = <String>[].obs;

  final isLoading = false.obs;

  final errorMessage = ''.obs;

  // =====================================
  // INIT
  // =====================================

  @override
  void onInit() {
    super.onInit();

    final arguments = Get.arguments;

    if (arguments is CategoryModel) {
      category = arguments;

      loadData();
    } else {
      errorMessage.value =
          'Data kategori tidak ditemukan.';

      debugPrint(
        'ERROR ARGUMENT PANTUN: $arguments',
      );
    }
  }

  // =====================================
  // LOAD SEMUA DATA
  // =====================================

  Future<void> loadData() async {
    try {
      isLoading.value = true;

      errorMessage.value = '';

      await Future.wait([
        _loadPantun(),
        _loadProgress(),
      ]);

      debugPrint(
        '==============================',
      );

      debugPrint(
        'DATA PANTUN BERHASIL DIMUAT',
      );

      debugPrint(
        'Kategori       : ${category.id}',
      );

      debugPrint(
        'Jumlah pantun  : ${pantunList.length}',
      );

      debugPrint(
        'Pantun selesai : '
        '${completedPantunIds.join(', ')}',
      );

      debugPrint(
        '==============================',
      );
    } catch (e) {
      errorMessage.value =
          'Gagal mengambil data pantun.';

      debugPrint(
        'ERROR LOAD DATA PANTUN: $e',
      );
    } finally {
      isLoading.value = false;
    }
  }

  // =====================================
  // LOAD PANTUN
  // =====================================

  Future<void> _loadPantun() async {
    final result =
        await _pantunService.getPantunByCategory(
      category.id,
    );

    pantunList.assignAll(result);

    // Pastikan urutan pantun konsisten.
    pantunList.sort(
      (a, b) => a.orderInCategory.compareTo(
        b.orderInCategory,
      ),
    );
  }

  // =====================================
  // LOAD PROGRESS
  // =====================================

  Future<void> _loadProgress() async {
    final progress =
        await _progressService.getCategoryProgress(
      category.id,
    );

    if (progress == null) {
      completedPantunIds.clear();

      return;
    }

    completedPantunIds.assignAll(
      progress.completedPantunIds,
    );
  }

  // =====================================
  // REFRESH
  // =====================================

  Future<void> refreshPantun() async {
    await loadData();
  }

  // =====================================
  // PANTUN SUDAH SELESAI?
  // =====================================

  bool isPantunCompleted(
    PantunModel pantun,
  ) {
    return completedPantunIds.contains(
      pantun.id,
    );
  }

  // =====================================
  // PANTUN TERBUKA?
  // =====================================

  bool isPantunUnlocked(
    int index,
  ) {
    // Pantun pertama dalam level
    // selalu terbuka.
    if (index == 0) {
      return true;
    }

    if (index < 0 ||
        index >= pantunList.length) {
      return false;
    }

    // Pantun berikutnya terbuka hanya
    // jika pantun sebelumnya selesai.
    final previousPantun =
        pantunList[index - 1];

    return completedPantunIds.contains(
      previousPantun.id,
    );
  }

  // =====================================
  // BUKA DETAIL PANTUN
  // =====================================

  Future<void> openPantun({
    required PantunModel pantun,
    required int index,
  }) async {
    final unlocked =
        isPantunUnlocked(index);

    if (!unlocked) {
      Get.snackbar(
        'Pantun Lum Tebukau'.tr,
        ('Udimkah pantun sebelumnya '
            'batan membuka pantun ni.').tr,
        snackPosition:
            SnackPosition.BOTTOM,
        margin:
            const EdgeInsets.all(16),
        duration:
            const Duration(seconds: 2),
      );

      return;
    }

    await Get.toNamed(
      Routes.pantunDetail,
      arguments: {
        'pantun': pantun,
        'category': category,
      },
    );

    // Saat kembali dari detail/latihan,
    // baca ulang progress Firestore.
    await _loadProgress();

    debugPrint(
      'Progress pantun direfresh.',
    );

    debugPrint(
      'Pantun selesai: '
      '${completedPantunIds.join(', ')}',
    );
  }
}