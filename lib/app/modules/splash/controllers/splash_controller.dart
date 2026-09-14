import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../data/services/auth_service.dart';
import '../../../routes/app_routes.dart';

// ==========================================
// TAHAP TAMPILAN SPLASH
// ==========================================

enum SplashStage { checking, welcome, tutorial }

class SplashController extends GetxController {
  // =====================================
  // SERVICE
  // =====================================

  final AuthService _authService = Get.find<AuthService>();

  // =====================================
  // LOCAL STORAGE KEY
  // =====================================

  static const String _onboardingKey = 'serawai_onboarding_completed';

  // =====================================
  // STATE
  // =====================================

  final stage = SplashStage.checking.obs;

  final isNavigating = false.obs;

  // =====================================
  // INIT
  // =====================================

  @override
  void onReady() {
    super.onReady();

    initializeSplash();
  }

  // =====================================
  // INISIALISASI
  // =====================================

  Future<void> initializeSplash() async {
    try {
      stage.value = SplashStage.checking;

      // Sedikit waktu agar splash tidak
      // terasa berkedip terlalu cepat.
      await Future.delayed(const Duration(milliseconds: 500));

      // =================================
      // CEK LOGIN
      // =================================

      final user = await _authService.authStateChanges.first;

      // =================================
      // USER SUDAH LOGIN
      // =================================

      if (user != null) {
        // Tandai bahwa pengguna lama/
        // pengguna yang sudah login
        // tidak perlu melihat onboarding.
        await _markOnboardingCompleted();

        debugPrint('Splash: user sudah login.');

        debugPrint('Splash: langsung ke Home.');

        Get.offAllNamed(Routes.home);

        return;
      }

      // =================================
      // USER BELUM LOGIN
      // =================================

      final preferences = await SharedPreferences.getInstance();

      final onboardingCompleted = preferences.getBool(_onboardingKey) ?? false;

      debugPrint(
        'Splash: onboarding selesai = '
        '$onboardingCompleted',
      );

      // =================================
      // SUDAH PERNAH ONBOARDING
      // =================================

      if (onboardingCompleted) {
        debugPrint(
          'Splash: onboarding sudah '
          'pernah dilihat.',
        );

        debugPrint('Splash: menuju Login.');

        Get.offAllNamed(Routes.login);

        return;
      }

      // =================================
      // PERTAMA KALI MEMBUKA APLIKASI
      // =================================

      stage.value = SplashStage.welcome;

      debugPrint(
        'Splash: pertama kali membuka '
        'aplikasi.',
      );

      debugPrint('Splash: tampilkan onboarding.');
    } catch (e) {
      debugPrint('ERROR INITIALIZE SPLASH: $e');

      // Jika pengecekan gagal,
      // arahkan ke login supaya user
      // tetap dapat menggunakan aplikasi.
      Get.offAllNamed(Routes.login);
    }
  }

  // =====================================
  // LANJUTKAN
  // =====================================

  void continueToTutorial() {
    if (isNavigating.value) {
      return;
    }

    stage.value = SplashStage.tutorial;

    debugPrint('Splash: membuka tutorial.');
  }

  // =====================================
  // KEMBALI KE WELCOME
  // =====================================

  void backToWelcome() {
    if (isNavigating.value) {
      return;
    }

    stage.value = SplashStage.welcome;
  }

  // =====================================
  // LEWATI ONBOARDING
  // =====================================

  Future<void> skipOnboarding() async {
    if (isNavigating.value) {
      return;
    }

    try {
      isNavigating.value = true;

      await _markOnboardingCompleted();

      debugPrint('Splash: onboarding dilewati.');

      Get.offAllNamed(Routes.login);
    } catch (e) {
      debugPrint('ERROR SKIP ONBOARDING: $e');

      Get.offAllNamed(Routes.login);
    } finally {
      isNavigating.value = false;
    }
  }

  // =====================================
  // PAHAM / SELESAI TUTORIAL
  // =====================================

  Future<void> finishTutorial() async {
    if (isNavigating.value) {
      return;
    }

    try {
      isNavigating.value = true;

      await _markOnboardingCompleted();

      debugPrint('Splash: tutorial selesai.');

      Get.offAllNamed(Routes.login);
    } catch (e) {
      debugPrint('ERROR FINISH TUTORIAL: $e');

      Get.offAllNamed(Routes.login);
    } finally {
      isNavigating.value = false;
    }
  }

  // =====================================
  // SIMPAN STATUS ONBOARDING
  // =====================================

  Future<void> _markOnboardingCompleted() async {
    final preferences = await SharedPreferences.getInstance();

    await preferences.setBool(_onboardingKey, true);
  }
}
