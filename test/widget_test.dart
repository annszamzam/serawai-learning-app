
import 'package:flutter_test/flutter_test.dart';

import 'package:serawai_learning_app/app/localization/language_controller.dart';

void main() {
  group('LanguageController', () {
    test('Bahasa default adalah Indonesia', () {
      expect(
        LanguageController.normalizeLanguageCode(null),
        'id',
      );
    });

    test('Kode bahasa Serawai dikenali', () {
      expect(
        LanguageController.normalizeLanguageCode('srw'),
        'srw',
      );
    });

    test('Kode bahasa tidak dikenal kembali ke Indonesia', () {
      expect(
        LanguageController.normalizeLanguageCode('en'),
        'id',
      );
    });

    test('Locale Indonesia benar', () {
      final locale = LanguageController.localeFor('id');

      expect(locale.languageCode, 'id');
      expect(locale.countryCode, 'ID');
    });

    test('Locale Serawai benar', () {
      final locale = LanguageController.localeFor('srw');

      expect(locale.languageCode, 'srw');
      expect(locale.countryCode, 'ID');
    });
  });
}
