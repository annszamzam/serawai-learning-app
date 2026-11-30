import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../theme/serawai_theme.dart';
import '../../../widgets/serawai_page_scaffold.dart';
import '../../../widgets/serawai_section_card.dart';
import '../controllers/materi_controller.dart';

class MateriView extends GetView<MateriController> {
  const MateriView({super.key});

  bool get _isSerawaiLanguage => Get.locale?.languageCode == 'srw';

  bool get _hasSerawaiTranslation =>
      controller.pantun.terjemahanSerawai.isNotEmpty;

  bool get _useSerawaiTranslation =>
      _isSerawaiLanguage && _hasSerawaiTranslation;

  List<String> get _activeTranslations =>
      _useSerawaiTranslation
          ? controller.pantun.terjemahanSerawai
          : controller.pantun.terjemahan;

  @override
  Widget build(BuildContext context) {
    return SerawaiPageScaffold(
      title: 'Pelajaghi Pantun'.tr,
      onBack: Get.back,
      child: Obx(() {
        if (controller.errorMessage.value.isNotEmpty) {
          return _buildError();
        }

        return RefreshIndicator(
          color: SerawaiColors.blue,
          onRefresh: controller.refreshVocabulary,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 34),
            children: [
              _buildHero(),
              const SizedBox(height: 22),

              SerawaiSectionTitle(
                icon: Icons.auto_stories_rounded,
                title: 'Pantun Serawai'.tr,
                subtitle:
                    'Baca pantun asli dan perhatikan pola rimanya.'.tr,
              ),
              const SizedBox(height: 11),
              _buildPantunCard(),

              const SizedBox(height: 22),

              SerawaiSectionTitle(
                icon: Icons.translate_rounded,
                title: _useSerawaiTranslation
                    ? 'Arti Baso Serawai'.tr
                    : 'Arti Baso Indonesia'.tr,
                subtitle: 'Pahami makna setiap baris pantun.'.tr,
              ),
              const SizedBox(height: 11),

              if (_isSerawaiLanguage &&
                  !_hasSerawaiTranslation) ...[
                _buildTranslationNotice(),
                const SizedBox(height: 10),
              ],

              _buildTranslationCard(),

              const SizedBox(height: 22),

              SerawaiSectionTitle(
                icon: Icons.menu_book_rounded,
                title: 'Kosakatau Serawai'.tr,
                subtitle:
                    'Pelajari kosakata penting dari pantun ini.'.tr,
              ),
              const SizedBox(height: 11),
              _buildVocabularySection(),

              const SizedBox(height: 26),
              _buildFinishButton(),
              const SizedBox(height: 24),
              _buildFooter(),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildHero() {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF0E73D7),
            Color(0xFF0755B8),
            Color(0xFF063984),
          ],
        ),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: SerawaiColors.gold,
          width: 1.8,
        ),
        boxShadow: [
          BoxShadow(
            color: SerawaiColors.navy.withValues(alpha: 0.20),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -15,
            top: -18,
            child: Icon(
              Icons.auto_stories_rounded,
              color: Colors.white.withValues(alpha: 0.10),
              size: 120,
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFFFFF3B8),
                          Color(0xFFFFCF49),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(17),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.75),
                      ),
                    ),
                    child: const Icon(
                      Icons.auto_stories_rounded,
                      color: SerawaiColors.navy,
                      size: 28,
                    ),
                  ),
                  const Spacer(),
                  SerawaiPill(
                    icon: Icons.music_note_rounded,
                    label: controller.pantun.polaRima,
                    color: SerawaiColors.goldDark,
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                controller.pantun.judul,
                style: GoogleFonts.breeSerif(
                  color: Colors.white,
                  fontSize: 28,
                  height: 1.04,
                  shadows: const [
                    Shadow(
                      color: Color(0x66001A52),
                      blurRadius: 4,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  SerawaiPill(
                    icon: Icons.category_rounded,
                    label: controller.pantun.kategori,
                  ),
                  SerawaiPill(
                    icon: Icons.stairs_rounded,
                    label: controller.pantun.level,
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPantunCard() {
    return SerawaiCulturalCard(
      child: Column(
        children: List.generate(
          controller.pantun.baris.length,
          (index) {
            final line = controller.pantun.baris[index];

            return Padding(
              padding: EdgeInsets.only(
                bottom: index == controller.pantun.baris.length - 1
                    ? 0
                    : 13,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _NumberBadge(
                    number: index + 1,
                    color: SerawaiColors.blue,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      line,
                      style: GoogleFonts.nunito(
                        color: SerawaiColors.navy,
                        fontSize: 17,
                        height: 1.52,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildTranslationNotice() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: SerawaiColors.goldSoft.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: SerawaiColors.gold),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.info_outline_rounded,
            color: SerawaiColors.goldDark,
            size: 22,
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              'Terjemahan Serawai belum tersedia. Saat ini ditampilkan terjemahan Bahasa Indonesia.'
                  .tr,
              style: GoogleFonts.nunito(
                color: SerawaiColors.navy,
                fontSize: 12.5,
                height: 1.35,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTranslationCard() {
    return SerawaiCulturalCard(
      borderColor: const Color(0xFF8E7AE7),
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white.withValues(alpha: 0.98),
          SerawaiColors.purpleSoft.withValues(alpha: 0.68),
        ],
      ),
      child: Column(
        children: List.generate(
          _activeTranslations.length,
          (index) {
            final translation = _activeTranslations[index];

            return Padding(
              padding: EdgeInsets.only(
                bottom:
                    index == _activeTranslations.length - 1 ? 0 : 13,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _NumberBadge(
                    number: index + 1,
                    color: SerawaiColors.purple,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      translation,
                      style: GoogleFonts.nunito(
                        color: SerawaiColors.navy,
                        fontSize: 16,
                        height: 1.50,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildVocabularySection() {
    if (controller.isLoading.value) {
      return SerawaiCulturalCard(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Column(
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 12),
              Text(
                'Ngambik kosakatau...'.tr,
                style: GoogleFonts.nunito(
                  color: SerawaiColors.textMuted,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (controller.vocabularyList.isEmpty) {
      return SerawaiCulturalCard(
        child: Column(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: SerawaiColors.blueSoft,
                borderRadius: BorderRadius.circular(17),
              ),
              child: const Icon(
                Icons.menu_book_rounded,
                color: SerawaiColors.blue,
                size: 28,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Lum adau kosakatau batan pantun ni.'.tr,
              textAlign: TextAlign.center,
              style: GoogleFonts.nunito(
                color: SerawaiColors.textMuted,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      );
    }

    return SerawaiCulturalCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: List.generate(
          controller.vocabularyList.length,
          (index) {
            final vocabulary = controller.vocabularyList[index];
            final isLast =
                index == controller.vocabularyList.length - 1;

            return Column(
              children: [
                _buildVocabularyItem(
                  serawai: vocabulary.serawai,
                  indonesia: vocabulary.indonesia,
                  keterangan: vocabulary.keterangan,
                ),
                if (!isLast)
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 18),
                    child: Divider(),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildVocabularyItem({
    required String serawai,
    required String indonesia,
    required String keterangan,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 17,
        vertical: 15,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  Color(0xFFE8F4FF),
                  Color(0xFFD8EBFF),
                ],
              ),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: SerawaiColors.blue.withValues(alpha: 0.25),
              ),
            ),
            child: const Icon(
              Icons.translate_rounded,
              color: SerawaiColors.blue,
              size: 21,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  serawai,
                  style: GoogleFonts.nunito(
                    color: SerawaiColors.navy,
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  indonesia,
                  style: GoogleFonts.nunito(
                    color: SerawaiColors.blueDark,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (keterangan.trim().isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    keterangan,
                    style: GoogleFonts.nunito(
                      color: SerawaiColors.textMuted,
                      fontSize: 12.5,
                      height: 1.4,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFinishButton() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: SerawaiColors.blue.withValues(alpha: 0.25),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: FilledButton.icon(
        onPressed: Get.back,
        icon: const Icon(Icons.check_circle_rounded),
        label: Text(
          'Udim Belajagh'.tr,
          style: GoogleFonts.nunito(
            fontSize: 16,
            fontWeight: FontWeight.w900,
          ),
        ),
        style: FilledButton.styleFrom(
          backgroundColor: SerawaiColors.blue,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(56),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
      ),
    );
  }

  Widget _buildFooter() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Container(
                height: 2,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Colors.transparent,
                      SerawaiColors.gold,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 12),
              child: Icon(
                Icons.auto_stories_rounded,
                color: SerawaiColors.blue,
                size: 28,
              ),
            ),
            Expanded(
              child: Container(
                height: 2,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      SerawaiColors.gold,
                      Colors.transparent,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'Pantun Serawai • Bengkulu Selatan'.tr,
          textAlign: TextAlign.center,
          style: GoogleFonts.nunito(
            color: SerawaiColors.navy,
            fontSize: 13.5,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }

  Widget _buildError() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: SerawaiCulturalCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 62,
                height: 62,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFE8E6),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(
                  Icons.error_outline_rounded,
                  color: SerawaiColors.danger,
                  size: 32,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Materi lum pacak dibukau'.tr,
                textAlign: TextAlign.center,
                style: GoogleFonts.breeSerif(
                  color: SerawaiColors.navy,
                  fontSize: 24,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                controller.errorMessage.value.tr,
                textAlign: TextAlign.center,
                style: GoogleFonts.nunito(
                  color: SerawaiColors.textMuted,
                  height: 1.45,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: controller.loadVocabulary,
                icon: const Icon(Icons.refresh_rounded),
                label: Text('Cubau Lagi'.tr),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NumberBadge extends StatelessWidget {
  const _NumberBadge({
    required this.number,
    required this.color,
  });

  final int number;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 29,
      height: 29,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(9),
        border: Border.all(
          color: color.withValues(alpha: 0.32),
        ),
      ),
      child: Text(
        '$number',
        style: GoogleFonts.nunito(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}
