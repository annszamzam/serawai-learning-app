import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/splash_controller.dart';

class SplashView extends GetView<SplashController> {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colors.surface,
      body: SafeArea(
        child: Obx(() {
          Widget page;

          switch (controller.stage.value) {
            case SplashStage.checking:
              page = _buildCheckingView(context);
              break;

            case SplashStage.welcome:
              page = _buildWelcomeView(context);
              break;

            case SplashStage.tutorial:
              page = _buildTutorialView(context);
              break;
          }

          return AnimatedSwitcher(
            duration: const Duration(milliseconds: 280),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            child: KeyedSubtree(
              key: ValueKey(controller.stage.value),
              child: page,
            ),
          );
        }),
      ),
    );
  }

  // =====================================
  // CHECKING
  // =====================================

  Widget _buildCheckingView(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // =================================
            // LOGO
            // =================================
            Container(
              width: 92,
              height: 92,
              decoration: BoxDecoration(
                color: colors.primaryContainer,
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                    color: colors.shadow.withValues(alpha: 0.08),
                    blurRadius: 24,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Icon(
                Icons.menu_book_rounded,
                size: 47,
                color: colors.onPrimaryContainer,
              ),
            ),

            const SizedBox(height: 28),

            Text(
              'SERAWAI',
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w900,
                letterSpacing: 1.5,
              ),
            ),

            const SizedBox(height: 7),

            Text(
              'Belajagh Baso Serawai',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: colors.onSurfaceVariant,
              ),
            ),

            const SizedBox(height: 5),

            Text(
              'Bengkulu Selatan',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),

            const SizedBox(height: 36),

            SizedBox(
              width: 92,
              child: LinearProgressIndicator(
                minHeight: 3,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =====================================
  // WELCOME
  // =====================================

  Widget _buildWelcomeView(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // =================================
            // BRAND
            // =================================
            _buildBrandHeader(context),

            const SizedBox(height: 28),

            // =================================
            // HERO
            // =================================
            _buildWelcomeHero(context),

            const SizedBox(height: 26),

            // =================================
            // INTRO
            // =================================
            Text(
              'Belajagh liwat pantun',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w900,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              'Kenali Baso Serawai Bengkulu Selatan '
              'liwat pantun, latihan, ngan tingkat '
              'belajagh yang disusun bertahap.',
              style: theme.textTheme.bodyLarge?.copyWith(
                height: 1.55,
                color: colors.onSurfaceVariant,
              ),
            ),

            const SizedBox(height: 26),

            // =================================
            // QUICK FACTS
            // =================================
            _buildQuickFacts(context),

            const SizedBox(height: 36),

            // =================================
            // CONTINUE
            // =================================
            SizedBox(
              height: 56,
              child: FilledButton.icon(
                onPressed: controller.isNavigating.value
                    ? null
                    : controller.continueToTutorial,
                icon: const Icon(Icons.arrow_forward_rounded),
                label: const Text(
                  'Terus',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                style: FilledButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 11),

            // =================================
            // SKIP
            // =================================
            SizedBox(
              height: 54,
              child: OutlinedButton.icon(
                onPressed: controller.isNavigating.value
                    ? null
                    : controller.skipOnboarding,
                icon: controller.isNavigating.value
                    ? const SizedBox(
                        width: 19,
                        height: 19,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.login_rounded),
                label: const Text(
                  'Masuak Langsung',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                style: OutlinedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  side: BorderSide(color: colors.outlineVariant),
                ),
              ),
            ),

            const SizedBox(height: 20),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  size: 15,
                  color: colors.onSurfaceVariant,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    'Panduan ni cuma keluar sekali di awal.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // =====================================
  // BRAND
  // =====================================

  Widget _buildBrandHeader(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: colors.primaryContainer,
            borderRadius: BorderRadius.circular(15),
          ),
          child: Icon(
            Icons.menu_book_rounded,
            size: 26,
            color: colors.onPrimaryContainer,
          ),
        ),

        const SizedBox(width: 12),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'SERAWAI',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.3,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Belajagh Baso Serawai',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // =====================================
  // HERO WELCOME
  // =====================================

  Widget _buildWelcomeHero(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            colors.primaryContainer,
            colors.secondaryContainer.withValues(alpha: 0.70),
          ],
        ),
        borderRadius: BorderRadius.circular(26),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Belajagh Baso\nSerawai',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w900,
                    height: 1.15,
                    color: colors.onPrimaryContainer,
                  ),
                ),

                const SizedBox(height: 10),

                Text(
                  'Melajaghi Baso Serawai '
                  'Bengkulu Selatan liwat '
                  'pantun carau mudah ngan '
                  'bertahap.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    height: 1.5,
                    color: colors.onPrimaryContainer.withValues(alpha: 0.85),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 14),

          Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              color: colors.surface.withValues(alpha: 0.78),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Icon(
              Icons.auto_stories_rounded,
              size: 39,
              color: colors.primary,
            ),
          ),
        ],
      ),
    );
  }

  // =====================================
  // QUICK FACTS
  // =====================================

  Widget _buildQuickFacts(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Column(
        children: [
          _buildQuickFactRow(
            context: context,
            icon: Icons.stairs_outlined,
            title: '30 Tingkat Belajagh',
            subtitle: 'Pemula sampai Mahir',
          ),

          Padding(
            padding: const EdgeInsets.symmetric(vertical: 13),
            child: Divider(height: 1, color: colors.outlineVariant),
          ),

          _buildQuickFactRow(
            context: context,
            icon: Icons.auto_stories_outlined,
            title: 'Pantun Serawai',
            subtitle: 'Nasihat, Jenaka, Teka-Teki, Kiasan, ngan Agama',
          ),
        ],
      ),
    );
  }

  Widget _buildQuickFactRow({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: colors.secondaryContainer,
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(icon, size: 21, color: colors.onSecondaryContainer),
        ),

        const SizedBox(width: 13),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: theme.textTheme.bodySmall?.copyWith(
                  height: 1.4,
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // =====================================
  // TUTORIAL
  // =====================================

  Widget _buildTutorialView(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Column(
      children: [
        // =================================
        // HEADER
        // =================================
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 6, 20, 6),
          child: Row(
            children: [
              IconButton(
                onPressed: controller.backToWelcome,
                tooltip: 'Baliak',
                icon: const Icon(Icons.arrow_back_rounded),
              ),

              const SizedBox(width: 4),

              Expanded(
                child: Text(
                  'Carau Makai Aplikasi',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),

        Divider(height: 1, color: colors.outlineVariant),

        // =================================
        // CONTENT
        // =================================
        Expanded(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // =============================
                  // INTRO CARD
                  // =============================
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: colors.primaryContainer,
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Carau Mudah',
                                style: theme.textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.w900,
                                  color: colors.onPrimaryContainer,
                                ),
                              ),

                              const SizedBox(height: 7),

                              Text(
                                'Ikuti langkah ni batan '
                                'mulai belajagh Baso Serawai.',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  height: 1.5,
                                  color: colors.onPrimaryContainer.withValues(
                                    alpha: 0.85,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(width: 14),

                        Icon(
                          Icons.route_outlined,
                          size: 42,
                          color: colors.onPrimaryContainer,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 30),

                  // =============================
                  // STEP 1
                  // =============================
                  _buildTutorialStep(
                    context: context,
                    number: 1,
                    icon: Icons.login_rounded,
                    title: 'Masuak / Daftar',
                    description:
                        'Masuak pakai akun. '
                        'Amun lum adau akun, '
                        'daftar kudai.',
                  ),

                  _buildStepConnector(context),

                  // =============================
                  // STEP 2
                  // =============================
                  _buildTutorialStep(
                    context: context,
                    number: 2,
                    icon: Icons.play_circle_outline_rounded,
                    title: 'Mulai Belajagh',
                    description:
                        'Pilih tingkat yang lah tebukau. '
                        'Mulai jak tingkat pertamau lalu '
                        'lanjut secara bertahap.',
                  ),

                  _buildStepConnector(context),

                  // =============================
                  // STEP 3
                  // =============================
                  _buildTutorialStep(
                    context: context,
                    number: 3,
                    icon: Icons.edit_note_rounded,
                    title: 'Lengkapi Pantun',
                    description:
                        'Lengkapi bagian pantun dengan '
                        'memilih jawaban atau mengetik '
                        'jawaban sesuai tingkat belajagh.',
                  ),

                  _buildStepConnector(context),

                  // =============================
                  // STEP 4
                  // =============================
                  _buildTutorialStep(
                    context: context,
                    number: 4,
                    icon: Icons.history_rounded,
                    title: 'Liat Riwayat ngan Progres',
                    description:
                        'Liat nilai, jawaban benar ngan '
                        'salah, serta perkembangan '
                        'belajagh yang udim dilakukan.',
                  ),

                  const SizedBox(height: 30),

                  // =============================
                  // REMINDER
                  // =============================
                  _buildReminderCard(context),

                  const SizedBox(height: 30),

                  // =============================
                  // FINISH
                  // =============================
                  SizedBox(
                    height: 56,
                    child: FilledButton.icon(
                      onPressed: controller.isNavigating.value
                          ? null
                          : controller.finishTutorial,
                      icon: controller.isNavigating.value
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.check_circle_outline_rounded),
                      label: const Text(
                        'Lah Terti',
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

                  const SizedBox(height: 14),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.login_rounded,
                        size: 15,
                        color: colors.onSurfaceVariant,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          'Udim ni, langsung ke halaman Login.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // =====================================
  // TUTORIAL STEP
  // =====================================

  Widget _buildTutorialStep({
    required BuildContext context,
    required int number,
    required IconData icon,
    required String title,
    required String description,
  }) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 42,
          height: 42,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: colors.primaryContainer,
            borderRadius: BorderRadius.circular(13),
          ),
          child: Text(
            '$number',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w900,
              color: colors.onPrimaryContainer,
            ),
          ),
        ),

        const SizedBox(width: 14),

        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(icon, size: 21, color: colors.primary),

                    const SizedBox(width: 8),

                    Expanded(
                      child: Text(
                        title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 7),

                Text(
                  description,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    height: 1.5,
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // =====================================
  // CONNECTOR
  // =====================================

  Widget _buildStepConnector(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(left: 20),
      child: SizedBox(
        height: 30,
        child: Align(
          alignment: Alignment.centerLeft,
          child: Container(width: 2, height: 18, color: colors.outlineVariant),
        ),
      ),
    );
  }

  // =====================================
  // REMINDER CARD
  // =====================================

  Widget _buildReminderCard(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: colors.secondaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.lightbulb_outline_rounded,
                  size: 20,
                  color: colors.onSecondaryContainer,
                ),
              ),

              const SizedBox(width: 11),

              Expanded(
                child: Text(
                  'Ingat Ni',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          _buildReminder(
            context: context,
            text: 'Setiap tingkat adau duau pantun.',
          ),

          _buildReminder(
            context: context,
            text:
                'Udimkah keduau pantun batan '
                'mbukau tingkat berikutau.',
          ),

          _buildReminder(
            context: context,
            text: 'Nilai paling kecik batan lulus ialah 70.',
          ),

          _buildReminder(
            context: context,
            text:
                'Udim latihan, pantun lengkap ngan '
                'terjemahan pacak dibacau.',
            showBottomSpace: false,
          ),
        ],
      ),
    );
  }

  // =====================================
  // REMINDER ITEM
  // =====================================

  Widget _buildReminder({
    required BuildContext context,
    required String text,
    bool showBottomSpace = true,
  }) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Padding(
      padding: EdgeInsets.only(bottom: showBottomSpace ? 11 : 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(
              Icons.check_circle_outline_rounded,
              size: 18,
              color: colors.primary,
            ),
          ),

          const SizedBox(width: 9),

          Expanded(
            child: Text(
              text,
              style: theme.textTheme.bodySmall?.copyWith(height: 1.5),
            ),
          ),
        ],
      ),
    );
  }
}
