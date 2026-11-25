import 'package:get/get.dart';

import 'app_id.dart';
import 'app_srw.dart';

class AppTranslations extends Translations {
  @override
  Map<String, Map<String, String>> get keys => {
    'id_ID': AppId.translations,
    'srw_ID': AppSrw.translations,
  };
}

/// Menyusun ulang penjelasan NLP berdasarkan skor yang disimpan.
/// Dengan cara ini, riwayat lama juga mengikuti bahasa UI yang aktif.
String localizedNlpExplanation({
  required double semanticScore,
  required double contextScore,
  required double rhymeScore,
  required bool isCorrect,
}) {
  final prefix = isCorrect
      ? 'Jawaban dapat diterima karena'.tr
      : 'Jawaban belum tepat karena'.tr;

  final semantic = semanticScore >= 0.80
      ? 'maknanya sangat sesuai'.tr
      : semanticScore >= 0.60
          ? 'maknanya cukup sesuai'.tr
          : 'maknanya kurang sesuai'.tr;

  final context = contextScore >= 0.80
      ? 'sesuai dengan konteks pantun'.tr
      : contextScore >= 0.60
          ? 'cukup sesuai dengan konteks pantun'.tr
          : 'kurang sesuai dengan konteks pantun'.tr;

  final rhyme = rhymeScore >= 0.80
      ? 'memenuhi pola rima'.tr
      : rhymeScore >= 0.50
          ? 'cukup mendekati pola rima'.tr
          : 'belum sesuai dengan pola rima'.tr;

  return '$prefix $semantic, $context, $rhyme.';
}
