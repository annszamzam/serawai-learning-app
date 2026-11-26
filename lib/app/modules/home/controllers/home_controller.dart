import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../../../data/models/gamification_summary_model.dart';
import '../../../data/services/auth_service.dart';
import '../../../data/services/gamification_service.dart';
import '../../../routes/app_routes.dart';

class HomeController extends GetxController {
  final AuthService _authService = Get.find<AuthService>();
  final GamificationService _gamificationService =
      Get.find<GamificationService>();

  final gamification = Rxn<GamificationSummaryModel>();
  final isLoadingGamification = false.obs;
  final gamificationError = ''.obs;

  String get nama {
    return _authService.currentUser?.displayName ?? 'Pengguna';
  }

  String get email {
    return _authService.currentUser?.email ?? '';
  }

  @override
  void onInit() {
    super.onInit();
    loadGamification();
  }

  Future<void> loadGamification() async {
    try {
      isLoadingGamification.value = true;
      gamificationError.value = '';
      gamification.value = await _gamificationService.getSummary();
    } catch (error) {
      debugPrint('ERROR GAMIFICATION HOME: $error');
      gamificationError.value = 'Gagal memuat data gamifikasi.'.tr;
    } finally {
      isLoadingGamification.value = false;
    }
  }

  Future<void> openLearning() async {
    await Get.toNamed(Routes.kategori);
    await loadGamification();
  }

  Future<void> openLeaderboard() async {
    await Get.toNamed(Routes.leaderboard);
    await loadGamification();
  }

  Future<void> openCulture() async {
    await Get.toNamed(Routes.budaya);
  }

  Future<void> logout() async {
    try {
      await _authService.logout();
      Get.offAllNamed(Routes.login);
    } catch (e) {
      Get.snackbar(
        'Gagal'.tr,
        'Tidak dapat logout'.tr,
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }
}
