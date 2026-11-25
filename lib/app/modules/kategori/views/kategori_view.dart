import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/models/category_model.dart';
import '../../../data/services/progress_service.dart';
import '../controllers/kategori_controller.dart';

class KategoriView extends GetView<KategoriController> {
  const KategoriView({super.key});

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
        titleSpacing: 20,
        title: Text(
          'Tingkat Belajagh'.tr,
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),

      // =====================================
      // BODY
      // =====================================
      body: SafeArea(
        top: false,
        child: Obx(() {
          if (controller.isLoading.value) {
            return _buildLoading(context);
          }

          if (controller.errorMessage.value.isNotEmpty) {
            return _buildError(context);
          }

          if (controller.categories.isEmpty) {
            return _buildEmpty(context);
          }

          return RefreshIndicator(
            onRefresh: controller.loadData,
            child: ListView(
              // =================================
              // POSISI SCROLL TETAP DISIMPAN
              // =================================
              key: const PageStorageKey<String>('kategori_level_scroll'),

              controller: controller.levelScrollController,

              physics: const AlwaysScrollableScrollPhysics(),

              padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),

              children: [
                // =================================
                // PROGRESS
                // =================================
                _buildProgressHeader(context),

                const SizedBox(height: 32),

                // =================================
                // PEMULA
                // =================================
                _buildLevelSection(
                  context: context,
                  title: 'Pemula'.tr,
                  subtitle: 'Level 1–10 • Pilih jawaban'.tr,
                  minLevel: 1,
                  maxLevel: 10,
                  icon: Icons.looks_one_outlined,
                ),

                const SizedBox(height: 32),

                // =================================
                // MENENGAH
                // =================================
                _buildLevelSection(
                  context: context,
                  title: 'Menengah'.tr,
                  subtitle: 'Level 11–20 • Tulis jawaban'.tr,
                  minLevel: 11,
                  maxLevel: 20,
                  icon: Icons.edit_note_rounded,
                ),

                const SizedBox(height: 32),

                // =================================
                // MAHIR
                // =================================
                _buildLevelSection(
                  context: context,
                  title: 'Mahir'.tr,
                  subtitle: 'Level 21–30 • Tingkat lanjutan'.tr,
                  minLevel: 21,
                  maxLevel: 30,
                  icon: Icons.workspace_premium_outlined,
                ),

                const SizedBox(height: 16),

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
  // PROGRESS HEADER
  // =====================================

  Widget _buildProgressHeader(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final currentLevel = controller.currentLevel.value;

    final unlocked = controller.highestUnlockedCategory.value;

    final userLevel = _capitalize(controller.userLevel.value).tr;

    final progress = (unlocked / ProgressService.maxLevel)
        .clamp(0.0, 1.0)
        .toDouble();

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(26),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // =================================
          // LEVEL CURRENT
          // =================================
          Row(
            children: [
              Container(
                width: 58,
                height: 58,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Text(
                  '$currentLevel',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w900,
                    color: colors.primary,
                  ),
                ),
              ),

              const SizedBox(width: 14),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tingkat @level'.trParams({'level': userLevel}),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onPrimaryContainer,
                      ),
                    ),

                    const SizedBox(height: 3),

                    Text(
                      'Level @number'.trParams({'number': '$currentLevel'}),
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w900,
                        color: colors.onPrimaryContainer,
                      ),
                    ),
                  ],
                ),
              ),

              Icon(
                Icons.auto_stories_rounded,
                size: 30,
                color: colors.onPrimaryContainer,
              ),
            ],
          ),

          const SizedBox(height: 24),

          // =================================
          // PROGRESS INFO
          // =================================
          Row(
            children: [
              Expanded(
                child: Text(
                  'Progres Belajagh'.tr,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: colors.onPrimaryContainer,
                  ),
                ),
              ),

              Text(
                '$unlocked / ${ProgressService.maxLevel}',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: colors.onPrimaryContainer,
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          LinearProgressIndicator(
            value: progress,
            minHeight: 7,
            borderRadius: BorderRadius.circular(10),
            backgroundColor: colors.surface,
          ),

          const SizedBox(height: 11),

          Text(
            unlocked >= ProgressService.maxLevel
                ? 'Semua tingkat lah tebukau.'.tr
                : ('Udimkah duau pantun batan ' 'mbukau tingkat berikutau.').tr,
            style: theme.textTheme.bodySmall?.copyWith(
              height: 1.45,
              color: colors.onPrimaryContainer,
            ),
          ),
        ],
      ),
    );
  }

  // =====================================
  // LEVEL SECTION
  // =====================================

  Widget _buildLevelSection({
    required BuildContext context,
    required String title,
    required String subtitle,
    required int minLevel,
    required int maxLevel,
    required IconData icon,
  }) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final categories = controller.categoriesInRange(minLevel, maxLevel);

    if (categories.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // =================================
        // SECTION HEADER
        // =================================
        Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: colors.secondaryContainer,
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(icon, size: 21, color: colors.onSecondaryContainer),
            ),

            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),

                  const SizedBox(height: 2),

                  Text(
                    subtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: 16),

        // =================================
        // LEVELS
        // =================================
        ...categories.map((category) => _buildLevelCard(context, category)),
      ],
    );
  }

  // =====================================
  // LEVEL CARD
  // =====================================

  Widget _buildLevelCard(BuildContext context, CategoryModel category) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final unlocked = controller.isUnlocked(category);

    final completed = controller.isCompleted(category);

    final current = controller.isCurrentLevel(category);

    final completedPantun = controller.completedPantunCount(category);

    final progress = controller.progressValue(category);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: unlocked
            ? colors.surfaceContainerLow
            : colors.surfaceContainerLowest,

        borderRadius: BorderRadius.circular(18),

        child: InkWell(
          borderRadius: BorderRadius.circular(18),

          onTap: () {
            controller.openCategory(category);
          },

          child: Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: current ? colors.primary : colors.outlineVariant,
                width: current ? 1.5 : 1,
              ),
            ),
            child: Row(
              children: [
                // =================================
                // LEVEL NUMBER
                // =================================
                Container(
                  width: 48,
                  height: 48,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: completed
                        ? colors.primary
                        : unlocked
                        ? colors.primaryContainer
                        : colors.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: completed
                      ? Icon(
                          Icons.check_rounded,
                          size: 24,
                          color: colors.onPrimary,
                        )
                      : Text(
                          '${category.order}',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w900,
                            color: unlocked
                                ? colors.onPrimaryContainer
                                : colors.onSurfaceVariant,
                          ),
                        ),
                ),

                const SizedBox(width: 14),

                // =================================
                // CONTENT
                // =================================
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // =============================
                      // TITLE
                      // =============================
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              category.pantunTypeLabel.tr,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: unlocked
                                    ? null
                                    : colors.onSurfaceVariant,
                              ),
                            ),
                          ),

                          const SizedBox(width: 8),

                          _buildStatus(
                            context: context,
                            completed: completed,
                            unlocked: unlocked,
                            current: current,
                          ),
                        ],
                      ),

                      const SizedBox(height: 5),

                      // =============================
                      // MODE
                      // =============================
                      Row(
                        children: [
                          Icon(
                            category.isTextInput
                                ? Icons.keyboard_alt_outlined
                                : Icons.touch_app_outlined,
                            size: 15,
                            color: colors.onSurfaceVariant,
                          ),

                          const SizedBox(width: 5),

                          Text(
                            category.isTextInput
                                ? 'Tulis Jawaban'.tr
                                : 'Pilih Jawaban'.tr,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),

                          const SizedBox(width: 8),

                          Text(
                            '•',
                            style: TextStyle(color: colors.onSurfaceVariant),
                          ),

                          const SizedBox(width: 8),

                          Icon(
                            Icons.auto_stories_outlined,
                            size: 14,
                            color: colors.onSurfaceVariant,
                          ),

                          const SizedBox(width: 4),

                          Text(
                            '$completedPantun/'
                            '${category.totalPantun}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),

                      // =============================
                      // PROGRESS
                      // =============================
                      if (unlocked) ...[
                        const SizedBox(height: 10),

                        LinearProgressIndicator(
                          value: progress,
                          minHeight: 4,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ],
                    ],
                  ),
                ),

                const SizedBox(width: 8),

                // =================================
                // END ICON
                // =================================
                Icon(
                  completed
                      ? Icons.check_circle_rounded
                      : unlocked
                      ? Icons.chevron_right_rounded
                      : Icons.lock_outline_rounded,
                  size: 22,
                  color: completed ? colors.primary : colors.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // =====================================
  // STATUS
  // =====================================

  Widget _buildStatus({
    required BuildContext context,
    required bool completed,
    required bool unlocked,
    required bool current,
  }) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    String text;

    if (completed) {
      text = 'UDIM'.tr;
    } else if (current && unlocked) {
      text = 'SAAT NI'.tr;
    } else if (unlocked) {
      text = 'TEBUKAU'.tr;
    } else {
      text = 'BELUM'.tr;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
      decoration: BoxDecoration(
        color: current
            ? colors.primaryContainer
            : colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: theme.textTheme.labelSmall?.copyWith(
          fontSize: 9,
          fontWeight: FontWeight.w800,
          color: current ? colors.onPrimaryContainer : colors.onSurfaceVariant,
        ),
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
  // LOADING
  // =====================================

  Widget _buildLoading(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),

          const SizedBox(height: 16),

          Text(
            'Ngambik data belajagh...'.tr,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  // =====================================
  // EMPTY
  // =====================================

  Widget _buildEmpty(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return RefreshIndicator(
      onRefresh: controller.loadData,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        children: [
          const SizedBox(height: 150),

          Icon(
            Icons.auto_stories_outlined,
            size: 54,
            color: colors.onSurfaceVariant,
          ),

          const SizedBox(height: 16),

          Text(
            'Lum adau tingkat belajagh.'.tr,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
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
              'Data lum pacak dibukau'.tr,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),

            const SizedBox(height: 7),

            Text(
              controller.errorMessage.value.tr,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),

            const SizedBox(height: 20),

            FilledButton.icon(
              onPressed: controller.loadData,
              icon: const Icon(Icons.refresh_rounded),
              label: Text('Cubau Lagi'.tr),
            ),
          ],
        ),
      ),
    );
  }

  // =====================================
  // CAPITALIZE
  // =====================================

  String _capitalize(String value) {
    if (value.isEmpty) {
      return value;
    }

    return '${value[0].toUpperCase()}'
        '${value.substring(1).toLowerCase()}';
  }
}
