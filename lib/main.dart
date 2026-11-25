import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/bindings/initial_binding.dart';
import 'app/localization/app_translations.dart';
import 'app/localization/language_controller.dart';
import 'app/routes/app_pages.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final preferences = await SharedPreferences.getInstance();
  final savedLanguageCode = LanguageController.normalizeLanguageCode(
    preferences.getString(LanguageController.storageKey),
  );

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(
    SerawaiApp(initialLanguageCode: savedLanguageCode),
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
      title: 'Belajar Bahasa Serawai',
      debugShowCheckedModeBanner: false,
      translations: AppTranslations(),
      locale: LanguageController.localeFor(initialLanguageCode),
      fallbackLocale: const Locale('id', 'ID'),
      initialBinding: InitialBinding(
        initialLanguageCode: initialLanguageCode,
      ),
      initialRoute: AppPages.initial,
      getPages: AppPages.routes,
      theme: ThemeData(useMaterial3: true),
    );
  }
}
