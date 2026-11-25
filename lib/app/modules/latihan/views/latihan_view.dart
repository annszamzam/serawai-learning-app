import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../localization/app_translations.dart';

import '../controllers/latihan_controller.dart';

class LatihanView extends GetView<LatihanController> {
  const LatihanView({super.key});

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
          'Latihan Pantun'.tr,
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

          if (controller.questions.isEmpty ||
              controller.currentQuestion == null) {
            return _buildEmpty(context);
          }

          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // =================================
                    // PROGRESS
                    // =================================
                    _buildProgress(context),

                    const SizedBox(height: 22),

                    // =================================
                    // INFO LEVEL
                    // =================================
                    _buildLevelInfo(context),

                    const SizedBox(height: 18),

                    // =================================
                    // PANTUN
                    // =================================
                    _buildPantunCard(context),

                    const SizedBox(height: 24),

                    // =================================
                    // JAWABAN
                    // =================================
                    if (controller.isMultipleChoice)
                      _buildMultipleChoiceAnswer(context)
                    else
                      _buildTextInputAnswer(context),

                    // =================================
                    // FEEDBACK
                    // =================================
                    if (controller.isAnswered.value) ...[
                      const SizedBox(height: 22),
                      _buildFeedback(context),
                    ],

                    const SizedBox(height: 24),

                    // =================================
                    // BUTTON
                    // =================================
                    _buildButton(context),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  // =====================================
  // PROGRESS
  // =====================================

  Widget _buildProgress(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final progress = controller.totalQuestions == 0
        ? 0.0
        : controller.currentNumber / controller.totalQuestions;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Soal @current dari @total'.trParams({
                  'current': '${controller.currentNumber}',
                  'total': '${controller.totalQuestions}',
                }),
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),

            Text(
              '${(progress * 100).round()}%',
              style: theme.textTheme.labelLarge?.copyWith(
                color: colors.onSurfaceVariant,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),

        const SizedBox(height: 9),

        LinearProgressIndicator(
          value: progress,
          minHeight: 6,
          borderRadius: BorderRadius.circular(10),
          backgroundColor: colors.surfaceContainerHighest,
        ),
      ],
    );
  }

  // =====================================
  // LEVEL INFO
  // =====================================

  Widget _buildLevelInfo(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Row(
      children: [
        // =================================
        // LEVEL NUMBER
        // =================================
        Container(
          width: 46,
          height: 46,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: colors.primaryContainer,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Text(
            '${controller.category.order}',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w900,
              color: colors.onPrimaryContainer,
            ),
          ),
        ),

        const SizedBox(width: 12),

        // =================================
        // INFO
        // =================================
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Level @number • @level'.trParams({
                  'number': '${controller.category.order}',
                  'level': controller.category.levelLabel.tr,
                }),
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),

              const SizedBox(height: 3),

              Row(
                children: [
                  Icon(
                    Icons.auto_stories_outlined,
                    size: 15,
                    color: colors.onSurfaceVariant,
                  ),

                  const SizedBox(width: 5),

                  Flexible(
                    child: Text(
                      '${controller.category.pantunTypeLabel.tr} • '
                      '${controller.isTextInput ? 'Tulis Jawaban'.tr : 'Pilih Jawaban'.tr}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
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
      ],
    );
  }

  // =====================================
  // PANTUN
  // =====================================

  Widget _buildPantunCard(BuildContext context) {
    final question = controller.currentQuestion;

    if (question == null) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(26),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  Icons.auto_stories_rounded,
                  size: 22,
                  color: colors.primary,
                ),
              ),

              const SizedBox(width: 11),

              Expanded(
                child: Text(
                  controller.pantun.judul,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: colors.onPrimaryContainer,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 22),

          Text(
            question.template,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium?.copyWith(
              fontSize: 18,
              height: 1.75,
              fontWeight: FontWeight.w600,
              color: colors.onPrimaryContainer,
            ),
          ),
        ],
      ),
    );
  }

  // =====================================
  // PILIH JAWABAN
  // =====================================

  Widget _buildMultipleChoiceAnswer(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final options = controller.displayedOptions;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(Icons.touch_app_outlined, size: 21, color: colors.primary),

            const SizedBox(width: 8),

            Text(
              'Pilih Jawaban'.tr,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),

        const SizedBox(height: 6),

        Text(
          ('Pilih satu kata yang paling pas ' 'batan melengkapi pantun.').tr,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colors.onSurfaceVariant,
            height: 1.45,
          ),
        ),

        const SizedBox(height: 16),

        if (options.isEmpty)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colors.errorContainer,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.warning_amber_rounded,
                  color: colors.onErrorContainer,
                ),

                const SizedBox(width: 10),

                Expanded(
                  child: Text(
                    ('Pilihan jawaban lum adau. ' 'Data soal perlu dicek.').tr,
                    style: TextStyle(color: colors.onErrorContainer),
                  ),
                ),
              ],
            ),
          )
        else
          LayoutBuilder(
            builder: (context, constraints) {
              int columns = 1;

              if (constraints.maxWidth >= 720) {
                columns = 3;
              } else if (constraints.maxWidth >= 380) {
                columns = 2;
              }

              const spacing = 10.0;

              final itemWidth =
                  (constraints.maxWidth - spacing * (columns - 1)) / columns;

              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: options
                    .map(
                      (option) => SizedBox(
                        width: itemWidth,
                        child: _buildOption(context, option),
                      ),
                    )
                    .toList(),
              );
            },
          ),
      ],
    );
  }

  // =====================================
  // OPTION
  // =====================================

  Widget _buildOption(BuildContext context, String option) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final selected = controller.selectedAnswer.value == option;

    final answered = controller.isAnswered.value;

    final question = controller.currentQuestion;

    final referenceOption =
        question != null &&
        option.trim().toLowerCase() ==
            question.referenceAnswer.trim().toLowerCase();

    IconData icon = Icons.radio_button_unchecked_rounded;

    Color? backgroundColor;
    Color borderColor = colors.outlineVariant;
    Color iconColor = colors.onSurfaceVariant;

    if (!answered && selected) {
      icon = Icons.radio_button_checked_rounded;

      backgroundColor = colors.primaryContainer;

      borderColor = colors.primary;

      iconColor = colors.primary;
    }

    if (answered && selected && controller.isCorrect.value) {
      icon = Icons.check_circle_rounded;

      backgroundColor = colors.primaryContainer;

      borderColor = colors.primary;

      iconColor = colors.primary;
    }

    if (answered && selected && !controller.isCorrect.value) {
      icon = Icons.cancel_rounded;

      backgroundColor = colors.errorContainer;

      borderColor = colors.error;

      iconColor = colors.error;
    }

    if (answered &&
        !controller.isCorrect.value &&
        referenceOption &&
        !selected) {
      icon = Icons.check_circle_outline_rounded;

      backgroundColor = colors.primaryContainer;

      borderColor = colors.primary;

      iconColor = colors.primary;
    }

    return Material(
      color: backgroundColor ?? colors.surfaceContainerLow,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: answered || controller.isChecking.value
            ? null
            : () {
                controller.selectAnswer(option);
              },
        child: Container(
          constraints: const BoxConstraints(minHeight: 54),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: borderColor, width: selected ? 1.5 : 1),
          ),
          child: Row(
            children: [
              Icon(icon, size: 21, color: iconColor),

              const SizedBox(width: 9),

              Expanded(
                child: Text(
                  option,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // =====================================
  // TULIS JAWABAN
  // =====================================

  Widget _buildTextInputAnswer(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(Icons.keyboard_alt_outlined, size: 21, color: colors.primary),

            const SizedBox(width: 8),

            Text(
              'Tulis Jawaban'.tr,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),

        const SizedBox(height: 6),

        Text(
          ('Tulis kata Serawai yang paling pas ' 'batan melengkapi pantun.').tr,
          style: theme.textTheme.bodyMedium?.copyWith(
            height: 1.45,
            color: colors.onSurfaceVariant,
          ),
        ),

        const SizedBox(height: 16),

        TextField(
          controller: controller.typedAnswerController,

          enabled: !controller.isAnswered.value && !controller.isChecking.value,

          textInputAction: TextInputAction.done,

          autocorrect: false,

          enableSuggestions: false,

          onChanged: controller.setTypedAnswer,

          onSubmitted: (_) {
            if (controller.hasAnswer &&
                !controller.isAnswered.value &&
                !controller.isChecking.value) {
              controller.checkAnswer();
            }
          },

          decoration: InputDecoration(
            hintText: 'Tulis jawaban di sini...'.tr,

            prefixIcon: const Icon(Icons.edit_outlined),

            suffixIcon: controller.isAnswered.value
                ? Icon(
                    controller.isCorrect.value
                        ? Icons.check_circle_rounded
                        : Icons.cancel_rounded,
                    color: controller.isCorrect.value
                        ? colors.primary
                        : colors.error,
                  )
                : null,

            filled: true,

            fillColor: colors.surfaceContainerLow,

            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 18,
            ),

            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),

            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: colors.outlineVariant),
            ),

            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: colors.primary, width: 1.6),
            ),
          ),
        ),
      ],
    );
  }

  // =====================================
  // FEEDBACK
  // =====================================

  Widget _buildFeedback(BuildContext context) {
    final question = controller.currentQuestion;

    final result = controller.nlpResult.value;

    if (question == null || result == null) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: result.isCorrect
            ? colors.primaryContainer
            : colors.errorContainer,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // =================================
          // RESULT HEADER
          // =================================
          Row(
            children: [
              Icon(
                result.isCorrect
                    ? Icons.check_circle_rounded
                    : Icons.cancel_rounded,
                size: 28,
                color: result.isCorrect
                    ? colors.onPrimaryContainer
                    : colors.onErrorContainer,
              ),

              const SizedBox(width: 10),

              Expanded(
                child: Text(
                  result.isCorrect ? 'Jawaban Benagh'.tr : 'Jawaban Lum Tepat'.tr,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w900,
                    color: result.isCorrect
                        ? colors.onPrimaryContainer
                        : colors.onErrorContainer,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          // =================================
          // SCORES
          // =================================
          _buildScoreItem(
            context: context,
            title: 'Makna'.tr,
            score: result.semanticScore,
          ),

          const SizedBox(height: 13),

          _buildScoreItem(
            context: context,
            title: 'Konteks'.tr,
            score: result.contextScore,
          ),

          const SizedBox(height: 13),

          _buildScoreItem(
            context: context,
            title: 'Rima'.tr,
            score: result.rhymeScore,
          ),

          const SizedBox(height: 18),

          Divider(
            color: result.isCorrect
                ? colors.onPrimaryContainer.withValues(alpha: 0.20)
                : colors.onErrorContainer.withValues(alpha: 0.20),
          ),

          const SizedBox(height: 12),

          // =================================
          // FINAL SCORE
          // =================================
          Row(
            children: [
              Expanded(
                child: Text(
                  'Nilai Akhir'.tr,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: result.isCorrect
                        ? colors.onPrimaryContainer
                        : colors.onErrorContainer,
                  ),
                ),
              ),

              Text(
                '${(result.finalScore * 100).toStringAsFixed(0)}%',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: result.isCorrect
                      ? colors.onPrimaryContainer
                      : colors.onErrorContainer,
                ),
              ),
            ],
          ),

          // =================================
          // EXPLANATION
          // =================================
          if (result.explanation.trim().isNotEmpty) ...[
            const SizedBox(height: 18),

            Text(
              localizedNlpExplanation(
                semanticScore: result.semanticScore,
                contextScore: result.contextScore,
                rhymeScore: result.rhymeScore,
                isCorrect: result.isCorrect,
              ),
              style: theme.textTheme.bodyMedium?.copyWith(
                height: 1.5,
                color: result.isCorrect
                    ? colors.onPrimaryContainer
                    : colors.onErrorContainer,
              ),
            ),
          ],

          // =================================
          // REFERENCE ANSWER
          // =================================
          if (!result.isCorrect) ...[
            const SizedBox(height: 18),

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: colors.surface.withValues(alpha: 0.68),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.lightbulb_outline_rounded,
                    size: 20,
                    color: colors.primary,
                  ),

                  const SizedBox(width: 9),

                  Expanded(
                    child: Text(
                      'Jawaban yang tepat: '.tr + question.referenceAnswer,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  // =====================================
  // SCORE ITEM
  // =====================================

  Widget _buildScoreItem({
    required BuildContext context,
    required String title,
    required double score,
  }) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final safeScore = score.clamp(0.0, 1.0).toDouble();

    final percentage = safeScore * 100;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),

            Text(
              '${percentage.toStringAsFixed(0)}%',
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),

        const SizedBox(height: 7),

        LinearProgressIndicator(
          value: safeScore,
          minHeight: 5,
          borderRadius: BorderRadius.circular(8),
          backgroundColor: colors.surface.withValues(alpha: 0.55),
        ),
      ],
    );
  }

  // =====================================
  // BUTTON
  // =====================================

  Widget _buildButton(BuildContext context) {
    if (!controller.isAnswered.value) {
      final canCheck =
          controller.hasAnswer &&
          !controller.isChecking.value &&
          (!controller.isMultipleChoice ||
              controller.displayedOptions.isNotEmpty);

      return SizedBox(
        height: 56,
        child: FilledButton.icon(
          onPressed: canCheck ? controller.checkAnswer : null,

          icon: controller.isChecking.value
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.check_circle_outline_rounded),

          label: Text(
            controller.isChecking.value ? 'Meriksau...'.tr : 'Periksau Jawaban'.tr,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),

          style: FilledButton.styleFrom(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
      );
    }

    return SizedBox(
      height: 56,
      child: FilledButton.icon(
        onPressed: controller.isSavingResult.value
            ? null
            : controller.nextQuestion,

        icon: controller.isSavingResult.value
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Icon(
                controller.isLastQuestion
                    ? Icons.flag_outlined
                    : Icons.arrow_forward_rounded,
              ),

        label: Text(
          controller.isSavingResult.value
              ? 'Nyimpan...'.tr
              : controller.isLastQuestion
              ? 'Liat Hasil'.tr
              : 'Lanjut Soal'.tr,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),

        style: FilledButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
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
            'Ngambik soal...'.tr,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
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
              'Soal lum pacak dibukau'.tr,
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
              onPressed: controller.loadQuestions,
              icon: const Icon(Icons.refresh_rounded),
              label: Text('Cubau Lagi'.tr),
            ),
          ],
        ),
      ),
    );
  }

  // =====================================
  // EMPTY
  // =====================================

  Widget _buildEmpty(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.quiz_outlined, size: 54, color: colors.onSurfaceVariant),

            const SizedBox(height: 16),

            Text(
              'Lum adau soal pantun.'.tr,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
