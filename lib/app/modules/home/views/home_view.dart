import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../widgets/language_switcher.dart';

import '../../../routes/app_routes.dart';
import '../controllers/home_controller.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colors.surface,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(22, 18, 22, 28),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 500),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // =====================================
                  // HEADER
                  // =====================================
                  _buildHeader(context),

                  const SizedBox(height: 38),

                  // =====================================
                  // SAPAAN
                  // =====================================
                  _buildGreeting(context),

                  const SizedBox(height: 30),

                  // =====================================
                  // BELAJAR
                  // =====================================
                  _buildLearningCard(context),

                  const SizedBox(height: 16),

                  // =====================================
                  // RIWAYAT
                  // =====================================
                  _buildHistoryCard(context),

                  const SizedBox(height: 38),

                  // =====================================
                  // FOOTER
                  // =====================================
                  _buildFooter(context),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // =====================================
  // HEADER
  // =====================================

  Widget _buildHeader(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Row(
      children: [
        // =================================
        // LOGO
        // =================================
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: colors.primaryContainer,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(
            Icons.menu_book_rounded,
            size: 25,
            color: colors.onPrimaryContainer,
          ),
        ),

        const SizedBox(width: 12),

        // =================================
        // BRAND
        // =================================
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'SERAWAI',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.4,
                ),
              ),

              const SizedBox(height: 2),

              Text(
                'Bengkulu Selatan'.tr,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(width: 8),
        const LanguageSwitcher(compact: true),
        const SizedBox(width: 8),

        // =================================
        // LOGOUT
        // =================================
        IconButton(
          onPressed: controller.logout,
          tooltip: 'Keluar'.tr,
          style: IconButton.styleFrom(
            backgroundColor: colors.surfaceContainerLow,
            foregroundColor: colors.onSurfaceVariant,
            minimumSize: const Size(46, 46),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          icon: const Icon(Icons.logout_rounded, size: 21),
        ),
      ],
    );
  }

  // =====================================
  // GREETING
  // =====================================

  Widget _buildGreeting(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Hai, @name'.trParams({'name': controller.nama}),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w900,
            height: 1.12,
          ),
        ),

        const SizedBox(height: 7),

        Text(
          'Siap belajagh hari ni?'.tr,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  // =====================================
  // MAIN LEARNING CARD
  // =====================================

  Widget _buildLearningCard(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            colors.primaryContainer,
            colors.secondaryContainer.withValues(alpha: 0.72),
          ],
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: colors.shadow.withValues(alpha: 0.07),
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // =================================
          // ICON
          // =================================
          Align(
            alignment: Alignment.centerLeft,
            child: Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                color: colors.surface.withValues(alpha: 0.78),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Icon(
                Icons.auto_stories_rounded,
                size: 30,
                color: colors.primary,
              ),
            ),
          ),

          const SizedBox(height: 24),

          // =================================
          // TITLE
          // =================================
          Text(
            'Belajagh Pantun\nSerawai'.tr,
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w900,
              height: 1.12,
              color: colors.onPrimaryContainer,
            ),
          ),

          const SizedBox(height: 12),

          // =================================
          // DESCRIPTION
          // =================================
          Text(
            ('Melajaghi Baso Serawai ' 'Bengkulu Selatan liwat pantun ' 'carau mudah ngan bertahap.').tr,
            style: theme.textTheme.bodyMedium?.copyWith(
              height: 1.55,
              color: colors.onPrimaryContainer.withValues(alpha: 0.84),
            ),
          ),

          const SizedBox(height: 28),

          // =================================
          // BUTTON
          // =================================
          SizedBox(
            height: 56,
            child: FilledButton.icon(
              onPressed: () {
                Get.toNamed(Routes.kategori);
              },
              icon: const Icon(Icons.play_arrow_rounded, size: 25),
              label: Text(
                'Mulai Belajagh'.tr,
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              style: FilledButton.styleFrom(
                backgroundColor: colors.primary,
                foregroundColor: colors.onPrimary,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // =====================================
  // HISTORY
  // =====================================

  Widget _buildHistoryCard(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Material(
      color: colors.surfaceContainerLow,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () {
          Get.toNamed(Routes.riwayat);
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 17),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: colors.outlineVariant),
          ),
          child: Row(
            children: [
              // =================================
              // ICON
              // =================================
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: colors.secondaryContainer,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  Icons.history_rounded,
                  size: 24,
                  color: colors.onSecondaryContainer,
                ),
              ),

              const SizedBox(width: 14),

              // =================================
              // TEXT
              // =================================
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Riwayat Belajagh'.tr,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      ('Liat hasil ngan progres ' 'latihan yang udim dikerjau.').tr,
                      style: theme.textTheme.bodySmall?.copyWith(
                        height: 1.4,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 8),

              Icon(Icons.chevron_right_rounded, color: colors.onSurfaceVariant),
            ],
          ),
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
        Icon(Icons.auto_stories_outlined, size: 21, color: colors.primary),

        const SizedBox(height: 8),

        Text(
          'Baso daerah, warisan kitau.'.tr,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),

        const SizedBox(height: 4),

        Text(
          'Pantun Serawai • Bengkulu Selatan'.tr,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
