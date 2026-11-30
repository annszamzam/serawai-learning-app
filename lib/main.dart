import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/bindings/initial_binding.dart';
import 'app/localization/app_translations.dart';
import 'app/localization/language_controller.dart';
import 'app/routes/app_pages.dart';
import 'app/theme/serawai_theme.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // =========================================================
  // SHARED PREFERENCES / LANGUAGE
  // =========================================================
  final SharedPreferences preferences =
      await SharedPreferences.getInstance();

  final String savedLanguageCode =
      LanguageController.normalizeLanguageCode(
    preferences.getString(
      LanguageController.storageKey,
    ),
  );

  // =========================================================
  // FIREBASE
  // =========================================================
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // =========================================================
  // RUN APPLICATION
  // =========================================================
  runApp(
    SerawaiApp(
      initialLanguageCode: savedLanguageCode,
    ),
  );
}

class SerawaiApp extends StatelessWidget {
  const SerawaiApp({
    super.key,
    required this.initialLanguageCode,
  });

  final String initialLanguageCode;

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      // =======================================================
      // APPLICATION
      // =======================================================
      title: 'Pantun Serawai Bengkulu Selatan',

      debugShowCheckedModeBanner: false,

      // =======================================================
      // MODERN CULTURAL EDUCATION THEME
      // =======================================================
      theme: SerawaiTheme.light(),

      // =======================================================
      // LOCALIZATION
      // =======================================================
      translations: AppTranslations(),

      locale: LanguageController.localeFor(
        initialLanguageCode,
      ),

      fallbackLocale: const Locale(
        'id',
        'ID',
      ),

      // =======================================================
      // GETX DEPENDENCY INJECTION
      // =======================================================
      initialBinding: InitialBinding(
        initialLanguageCode: initialLanguageCode,
      ),

      // =======================================================
      // ROUTING
      // =======================================================
      initialRoute: AppPages.initial,

      getPages: AppPages.routes,
    );
  }
}