import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/materi_controller.dart';

class MateriView extends GetView<MateriController> {
  const MateriView({super.key});

  bool get _isSerawaiLanguage => Get.locale?.languageCode == 'srw';

  bool get _hasSerawaiTranslation =>
      controller.pantun.terjemahanSerawai.isNotEmpty;

  bool get _useSerawaiTranslation =>
      _isSerawaiLanguage && _hasSerawaiTranslation;

  List<String> get _activeTranslations => _useSerawaiTranslation
      ? controller.pantun.terjemahanSerawai
      : controller.pantun.terjemahan;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colors.surface,

      // =====================================
      // APP BAR
      // =====================================
      appBar: AppBar(
        elevation: 0,
        backgroundColor: colors.surface,
        surfaceTintColor: Colors.transparent,
        title: Text(
          'Pelajaghi Pantun'.tr,
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),

      // =====================================
      // BODY
      // =====================================
      body: SafeArea(
        top: false,
        child: Obx(() {
          if (controller.errorMessage.value.isNotEmpty) {
            return _buildError(context);
          }

          return RefreshIndicator(
            onRefresh: controller.refreshVocabulary,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
              children: [
                // =================================
                // HEADER MATERI
                // =================================
                _buildHeader(context),

                const SizedBox(height: 28),

                // =================================
                // PANTUN
                // =================================
                _buildSectionTitle(
                  context: context,
                  icon: Icons.auto_stories_outlined,
                  title: 'Pantun Serawai'.tr,
                ),

                const SizedBox(height: 12),

                _buildPantunCard(context),

                const SizedBox(height: 28),

                // =================================
                // TERJEMAHAN
                // =================================
                _buildSectionTitle(
                  context: context,
                  icon: Icons.translate_rounded,
                  title: _useSerawaiTranslation
                      ? 'Arti Baso Serawai'.tr
                      : 'Arti Baso Indonesia'.tr,
                ),

                const SizedBox(height: 12),

                if (_isSerawaiLanguage && !_hasSerawaiTranslation)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Text(
                      'Terjemahan Serawai belum tersedia. Saat ini ditampilkan terjemahan Bahasa Indonesia.'.tr,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ),

                _buildTranslationCard(context),

                const SizedBox(height: 28),

                // =================================
                // KOSAKATA
                // =================================
                _buildSectionTitle(
                  context: context,
                  icon: Icons.menu_book_outlined,
                  title: 'Kosakatau Serawai'.tr,
                ),

                const SizedBox(height: 12),

                _buildVocabularySection(context),

                const SizedBox(height: 30),

                // =================================
                // SELESAI
                // =================================
                SizedBox(
                  height: 56,
                  child: FilledButton.icon(
                    onPressed: () {
                      Get.back();
                    },
                    icon: const Icon(Icons.check_circle_outline_rounded),
                    label: Text(
                      'Udim Belajagh'.tr,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    style: FilledButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 26),

                // =================================
                // FOOTER
                // =================================
                _buildFooter(context),
              ],
            ),
          );
        }),
      ),
    );
  }

  // =====================================
  // HEADER
  // =====================================

  Widget _buildHeader(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(26),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // =================================
          // ICON + RIMA
          // =================================
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(
                  Icons.auto_stories_rounded,
                  size: 25,
                  color: colors.primary,
                ),
              ),

              const Spacer(),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: colors.surface.withValues(alpha: 0.78),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.music_note_rounded,
                      size: 16,
                      color: colors.primary,
                    ),

                    const SizedBox(width: 5),

                    Text(
                      controller.pantun.polaRima,
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: colors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 22),

          // =================================
          // TITLE
          // =================================
          Text(
            controller.pantun.judul,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w900,
              height: 1.2,
              color: colors.onPrimaryContainer,
            ),
          ),

          const SizedBox(height: 12),

          // =================================
          // META
          // =================================
          Row(
            children: [
              Icon(
                Icons.category_outlined,
                size: 16,
                color: colors.onPrimaryContainer.withValues(alpha: 0.75),
              ),

              const SizedBox(width: 6),

              Expanded(
                child: Text(
                  controller.pantun.kategori,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onPrimaryContainer.withValues(alpha: 0.82),
                  ),
                ),
              ),

              const SizedBox(width: 12),

              Icon(
                Icons.stairs_outlined,
                size: 16,
                color: colors.onPrimaryContainer.withValues(alpha: 0.75),
              ),

              const SizedBox(width: 5),

              Text(
                controller.pantun.level,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: colors.onPrimaryContainer.withValues(alpha: 0.82),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // =====================================
  // SECTION TITLE
  // =====================================

  Widget _buildSectionTitle({
    required BuildContext context,
    required IconData icon,
    required String title,
  }) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Row(
      children: [
        Icon(icon, size: 21, color: colors.primary),

        const SizedBox(width: 8),

        Expanded(
          child: Text(
            title,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ],
    );
  }

  // =====================================
  // PANTUN
  // =====================================

  Widget _buildPantunCard(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: List.generate(controller.pantun.baris.length, (index) {
          final line = controller.pantun.baris[index];

          return Padding(
            padding: EdgeInsets.only(
              bottom: index == controller.pantun.baris.length - 1 ? 0 : 12,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 26,
                  height: 26,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${index + 1}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: colors.onPrimaryContainer,
                    ),
                  ),
                ),

                const SizedBox(width: 11),

                Expanded(
                  child: Text(
                    line,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontSize: 17,
                      height: 1.55,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  // =====================================
  // TRANSLATION
  // =====================================

  Widget _buildTranslationCard(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: List.generate(_activeTranslations.length, (index) {
          final translation = _activeTranslations[index];

          return Padding(
            padding: EdgeInsets.only(
              bottom: index == _activeTranslations.length - 1 ? 0 : 12,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 26,
                  height: 26,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: colors.secondaryContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${index + 1}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: colors.onSecondaryContainer,
                    ),
                  ),
                ),

                const SizedBox(width: 11),

                Expanded(
                  child: Text(
                    translation,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontSize: 16,
                      height: 1.55,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  // =====================================
  // VOCABULARY SECTION
  // =====================================

  Widget _buildVocabularySection(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    if (controller.isLoading.value) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 28),
        child: Column(
          children: [
            const CircularProgressIndicator(),

            const SizedBox(height: 13),

            Text(
              'Ngambik kosakatau...'.tr,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      );
    }

    if (controller.vocabularyList.isEmpty) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 22),
        decoration: BoxDecoration(
          color: colors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: colors.outlineVariant),
        ),
        child: Column(
          children: [
            Icon(
              Icons.menu_book_outlined,
              size: 30,
              color: colors.onSurfaceVariant,
            ),

            const SizedBox(height: 10),

            Text(
              'Lum adau kosakatau batan pantun ni.'.tr,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Column(
        children: List.generate(controller.vocabularyList.length, (index) {
          final vocabulary = controller.vocabularyList[index];

          final isLast = index == controller.vocabularyList.length - 1;

          return Column(
            children: [
              _buildVocabularyItem(
                context: context,
                serawai: vocabulary.serawai,
                indonesia: vocabulary.indonesia,
                keterangan: vocabulary.keterangan,
              ),

              if (!isLast)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: Divider(height: 1, color: colors.outlineVariant),
                ),
            ],
          );
        }),
      ),
    );
  }

  // =====================================
  // VOCABULARY ITEM
  // =====================================

  Widget _buildVocabularyItem({
    required BuildContext context,
    required String serawai,
    required String indonesia,
    required String keterangan,
  }) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: colors.primaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.translate_rounded,
              size: 19,
              color: colors.onPrimaryContainer,
            ),
          ),

          const SizedBox(width: 13),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  serawai,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  indonesia,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),

                if (keterangan.trim().isNotEmpty) ...[
                  const SizedBox(height: 6),

                  Text(
                    keterangan,
                    style: theme.textTheme.bodySmall?.copyWith(
                      height: 1.4,
                      color: colors.onSurfaceVariant,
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

  // =====================================
  // FOOTER
  // =====================================

  Widget _buildFooter(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Column(
      children: [
        Icon(Icons.auto_stories_outlined, size: 20, color: colors.primary),

        const SizedBox(height: 7),

        Text(
          'Pantun Serawai • Bengkulu Selatan'.tr,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall?.copyWith(
            color: colors.onSurfaceVariant,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  // =====================================
  // ERROR
  // =====================================

  Widget _buildError(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                color: colors.errorContainer,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Icon(
                Icons.error_outline_rounded,
                color: colors.onErrorContainer,
              ),
            ),

            const SizedBox(height: 18),

            Text(
              'Materi lum pacak dibukau'.tr,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              controller.errorMessage.value.tr,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),

            const SizedBox(height: 22),

            FilledButton.icon(
              onPressed: controller.loadVocabulary,
              icon: const Icon(Icons.refresh_rounded),
              label: Text('Cubau Lagi'.tr),
            ),
          ],
        ),
      ),
    );
  }
}
