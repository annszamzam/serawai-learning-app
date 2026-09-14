import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/models/category_model.dart';
import '../../../data/models/pantun_model.dart';
import '../../../routes/app_routes.dart';

class PantunDetailView extends StatelessWidget {
  const PantunDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    final arguments = Get.arguments;

    // =====================================
    // VALIDASI DATA
    // =====================================

    if (arguments is! Map ||
        arguments['pantun'] is! PantunModel ||
        arguments['category'] is! CategoryModel) {
      return _buildInvalidData(context);
    }

    final pantun = arguments['pantun'] as PantunModel;

    final category = arguments['category'] as CategoryModel;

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
        title: const Text(
          'Pantun',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),

      // =====================================
      // BODY
      // =====================================
      body: SafeArea(
        top: false,
        child: Center(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // =================================
                  // HERO
                  // =================================
                  _buildHero(
                    context: context,
                    pantun: pantun,
                    category: category,
                  ),

                  const SizedBox(height: 24),

                  // =================================
                  // CARA MENJAWAB
                  // =================================
                  _buildAnswerInfo(context: context, category: category),

                  const SizedBox(height: 18),

                  // =================================
                  // CATATAN
                  // =================================
                  _buildNote(context),

                  const SizedBox(height: 28),

                  // =================================
                  // MULAI
                  // =================================
                  SizedBox(
                    height: 56,
                    child: FilledButton.icon(
                      onPressed: () {
                        Get.toNamed(
                          Routes.latihan,
                          arguments: {'pantun': pantun, 'category': category},
                        );
                      },
                      icon: const Icon(Icons.play_arrow_rounded, size: 25),
                      label: const Text(
                        'Mulai Latihan',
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

                  const SizedBox(height: 28),

                  // =================================
                  // FOOTER
                  // =================================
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
  // HERO
  // =====================================

  Widget _buildHero({
    required BuildContext context,
    required PantunModel pantun,
    required CategoryModel category,
  }) {
    final theme = Theme.of(context);

    final colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [colors.primaryContainer, colors.secondaryContainer],
        ),
        borderRadius: BorderRadius.circular(26),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // =================================
          // ICON + PANTUN NUMBER
          // =================================
          Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(
                  Icons.auto_stories_rounded,
                  size: 26,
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
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Pantun '
                  '${pantun.orderInCategory}'
                  '/'
                  '${category.totalPantun}',
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: colors.primary,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 22),

          // =================================
          // TITLE
          // =================================
          Text(
            pantun.judul,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w900,
              height: 1.2,
              color: colors.onPrimaryContainer,
            ),
          ),

          const SizedBox(height: 14),

          // =================================
          // META
          // =================================
          Wrap(
            spacing: 14,
            runSpacing: 8,
            children: [
              _buildMetaItem(
                context: context,
                icon: Icons.stairs_outlined,
                text: 'Level ${category.order}',
              ),

              _buildMetaItem(
                context: context,
                icon: Icons.auto_stories_outlined,
                text: category.pantunTypeLabel,
              ),

              _buildMetaItem(
                context: context,
                icon: Icons.school_outlined,
                text: category.levelLabel,
              ),
            ],
          ),
        ],
      ),
    );
  }

  // =====================================
  // META ITEM
  // =====================================

  Widget _buildMetaItem({
    required BuildContext context,
    required IconData icon,
    required String text,
  }) {
    final theme = Theme.of(context);

    final colors = theme.colorScheme;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: colors.onPrimaryContainer),

        const SizedBox(width: 5),

        Text(
          text,
          style: theme.textTheme.bodySmall?.copyWith(
            fontWeight: FontWeight.w600,
            color: colors.onPrimaryContainer,
          ),
        ),
      ],
    );
  }

  // =====================================
  // ANSWER INFO
  // =====================================

  Widget _buildAnswerInfo({
    required BuildContext context,
    required CategoryModel category,
  }) {
    final theme = Theme.of(context);

    final colors = theme.colorScheme;

    final isTextInput = category.isTextInput;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // =================================
          // ICON
          // =================================
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: colors.primaryContainer,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              isTextInput
                  ? Icons.keyboard_alt_outlined
                  : Icons.touch_app_outlined,
              size: 23,
              color: colors.onPrimaryContainer,
            ),
          ),

          const SizedBox(width: 13),

          // =================================
          // TEXT
          // =================================
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isTextInput ? 'Tulis Jawaban' : 'Pilih Jawaban',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  isTextInput
                      ? 'Tulis kata Serawai '
                            'yang paling pas '
                            'batan melengkapi pantun.'
                      : 'Pilih kata yang paling '
                            'pas batan melengkapi '
                            'pantun.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    height: 1.5,
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // =====================================
  // NOTE
  // =====================================

  Widget _buildNote(BuildContext context) {
    final theme = Theme.of(context);

    final colors = theme.colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          Icons.info_outline_rounded,
          size: 20,
          color: colors.onSurfaceVariant,
        ),

        const SizedBox(width: 10),

        Expanded(
          child: Text(
            'Pantun lengkap, arti Baso '
            'Indonesia, rima, ngan kosakatau '
            'pacak diliat udim latihan.',
            style: theme.textTheme.bodySmall?.copyWith(
              height: 1.5,
              color: colors.onSurfaceVariant,
            ),
          ),
        ),
      ],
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
          'Pantun Serawai • Bengkulu Selatan',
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
  // INVALID DATA
  // =====================================

  Widget _buildInvalidData(BuildContext context) {
    final theme = Theme.of(context);

    final colors = theme.colorScheme;

    return Scaffold(
      backgroundColor: colors.surface,

      appBar: AppBar(
        backgroundColor: colors.surface,
        surfaceTintColor: Colors.transparent,
        title: const Text(
          'Pantun',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),

      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: colors.errorContainer,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(
                  Icons.error_outline_rounded,
                  size: 29,
                  color: colors.onErrorContainer,
                ),
              ),

              const SizedBox(height: 18),

              Text(
                'Pantun lum pacak dibukau',
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),

              const SizedBox(height: 7),

              Text(
                'Data pantun atau tingkat '
                'belajagh lum lengkap.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),

              const SizedBox(height: 22),

              FilledButton.icon(
                onPressed: () {
                  Get.back();
                },
                icon: const Icon(Icons.arrow_back_rounded),
                label: const Text('Baliak'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
