import 'package:get/get.dart';

import '../../../data/services/auth_service.dart';
import '../../../routes/app_routes.dart';

class HomeController extends GetxController {
  final AuthService _authService = Get.find<AuthService>();

  String get nama {
    final displayName = _authService.currentUser?.displayName?.trim() ?? '';
    return displayName.isEmpty ? 'Pengguna' : displayName;
  }

  String get email {
    return _authService.currentUser?.email ?? '';
  }

  Future<void> refreshHome() async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
  }

  Future<void> openLearning() async {
    await Get.toNamed(Routes.kategori);
  }

  Future<void> openLeaderboard() async {
    await Get.toNamed(Routes.leaderboard);
  }

  Future<void> openCulture() async {
    await Get.toNamed(Routes.budaya);
  }

  Future<void> logout() async {
    try {
      await _authService.logout();
      Get.offAllNamed(Routes.login);
    } catch (_) {
      Get.snackbar(
        'Gagal'.tr,
        'Tidak dapat logout'.tr,
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }
}
