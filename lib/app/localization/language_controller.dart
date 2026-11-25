
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LanguageController extends GetxController {
  static const String storageKey = 'serawai_app_language';

  LanguageController({
    required this.initialLanguageCode,
  });

  final String initialLanguageCode;

  final RxString languageCode = 'id'.obs;

  @override
  void onInit() {
    super.onInit();

    languageCode.value = normalizeLanguageCode(
      initialLanguageCode,
    );
  }

  static String normalizeLanguageCode(String? code) {
    return code == 'srw' ? 'srw' : 'id';
  }

  static Locale localeFor(String? code) {
    final normalized = normalizeLanguageCode(code);

    return normalized == 'srw'
        ? const Locale('srw', 'ID')
        : const Locale('id', 'ID');
  }

  Future<void> changeLanguage(String code) async {
    final normalized = normalizeLanguageCode(code);

    if (languageCode.value == normalized) {
      return;
    }

    languageCode.value = normalized;

    Get.updateLocale(
      localeFor(normalized),
    );

    try {
      final preferences =
          await SharedPreferences.getInstance();

      await preferences.setString(
        storageKey,
        normalized,
      );
    } catch (error) {
      debugPrint(
        'Gagal menyimpan bahasa aplikasi: $error',
      );
    }
  }
}
