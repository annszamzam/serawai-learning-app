import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/services/auth_service.dart';
import '../../../routes/app_routes.dart';

class AuthController extends GetxController {
  final AuthService _authService = Get.find<AuthService>();

  final loginFormKey = GlobalKey<FormState>();
  final registerFormKey = GlobalKey<FormState>();

  // Login
  final loginEmailController = TextEditingController();
  final loginPasswordController = TextEditingController();

  // Register
  final namaController = TextEditingController();
  final registerEmailController = TextEditingController();
  final registerPasswordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  final isLoading = false.obs;

  String? validateNama(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Nama wajib diisi'.tr;
    }

    if (value.trim().length < 3) {
      return 'Nama minimal 3 karakter'.tr;
    }

    return null;
  }

  String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email wajib diisi'.tr;
    }

    if (!GetUtils.isEmail(value.trim())) {
      return 'Format email tidak valid'.tr;
    }

    return null;
  }

  String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password wajib diisi'.tr;
    }

    if (value.length < 6) {
      return 'Password minimal 6 karakter'.tr;
    }

    return null;
  }

  String? validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Konfirmasi password wajib diisi'.tr;
    }

    if (value != registerPasswordController.text) {
      return 'Password tidak sama'.tr;
    }

    return null;
  }

  Future<void> register() async {
    if (!(registerFormKey.currentState?.validate() ?? false)) {
      return;
    }

    try {
      isLoading.value = true;

      await _authService.register(
        nama: namaController.text,
        email: registerEmailController.text,
        password: registerPasswordController.text,
      );

      Get.offAllNamed(Routes.home);

      Get.snackbar(
        'Berhasil'.tr,
        'Akun berhasil dibuat'.tr,
        snackPosition: SnackPosition.BOTTOM,
      );
    } on FirebaseAuthException catch (e) {
      Get.snackbar(
        'Registrasi gagal'.tr,
        _firebaseError(e.code),
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'Terjadi kesalahan'.tr,
        'Terjadi kesalahan. Silakan coba lagi.'.tr,
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> login() async {
    if (!(loginFormKey.currentState?.validate() ?? false)) {
      return;
    }

    try {
      isLoading.value = true;

      await _authService.login(
        email: loginEmailController.text,
        password: loginPasswordController.text,
      );

      Get.offAllNamed(Routes.home);

      Get.snackbar(
        'Berhasil'.tr,
        'Login berhasil'.tr,
        snackPosition: SnackPosition.BOTTOM,
      );
    } on FirebaseAuthException catch (e) {
      Get.snackbar(
        'Login gagal'.tr,
        _firebaseError(e.code),
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'Terjadi kesalahan'.tr,
        'Terjadi kesalahan. Silakan coba lagi.'.tr,
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  String _firebaseError(String code) {
    switch (code) {
      case 'email-already-in-use':
        return 'Email sudah digunakan.'.tr;
      case 'invalid-email':
        return 'Format email tidak valid.'.tr;
      case 'weak-password':
        return 'Password terlalu lemah.'.tr;
      case 'user-not-found':
        return 'Akun tidak ditemukan.'.tr;
      case 'wrong-password':
        return 'Password salah.'.tr;
      case 'invalid-credential':
        return 'Email atau password salah.'.tr;
      case 'user-disabled':
        return 'Akun ini telah dinonaktifkan.'.tr;
      case 'too-many-requests':
        return 'Terlalu banyak percobaan. Coba kembali nanti.'.tr;
      case 'network-request-failed':
        return 'Periksa koneksi internet Anda.'.tr;
      default:
        return 'Terjadi kesalahan autentikasi.'.tr;
    }
  }

  @override
  void onClose() {
    loginEmailController.dispose();
    loginPasswordController.dispose();

    namaController.dispose();
    registerEmailController.dispose();
    registerPasswordController.dispose();
    confirmPasswordController.dispose();

    super.onClose();
  }
}
