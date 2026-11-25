import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../localization/app_translations.dart';

import '../../../data/models/answer_history_model.dart';
import '../../../data/models/latihan_history_model.dart';

class RiwayatDetailView extends StatelessWidget {
  const RiwayatDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    final arguments = Get.arguments;

    // =====================================
    // VALIDASI DATA
    // =====================================

    if (arguments is! LatihanHistoryModel) {
      return _buildInvalidData(context);
    }

    final history = arguments;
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
          'Riwayat Belajagh'.tr,
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),

      // =====================================
      // BODY
      // =====================================
      body: SafeArea(
        top: false,
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // =================================
                    // SUMMARY
                    // =================================
                    _buildSummary(context, history),

                    const SizedBox(height: 30),

                    // =================================
                    // DETAIL JAWABAN
                    // =================================
                    Row(
                      children: [
                        Icon(
                          Icons.fact_check_outlined,
                          size: 22,
                          color: colors.primary,
                        ),

                        const SizedBox(width: 9),

                        Text(
                          'Rincian Jawaban'.tr,
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.w900),
                        ),
                      ],
                    ),

                    const SizedBox(height: 6),

                    Text(
                      'Liat hasil tiap soal yang udim dikerjau.'.tr,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),

                    const SizedBox(height: 18),

                    if (history.answers.isEmpty)
                      _buildNoAnswerDetail(context)
                    else
                      ...List.generate(history.answers.length, (index) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _buildAnswerCard(
                            context: context,
                            answer: history.answers[index],
                            questionNumber: index + 1,
                          ),
                        );
                      }),

                    const SizedBox(height: 22),

                    // =================================
                    // FOOTER
                    // =================================
                    _buildFooter(context),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =====================================
  // SUMMARY
  // =====================================

  Widget _buildSummary(BuildContext context, LatihanHistoryModel history) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final passed = history.score >= 70;

    final accuracy = history.totalQuestions <= 0
        ? 0.0
        : history.correctCount / history.totalQuestions * 100;

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: passed ? colors.primaryContainer : colors.errorContainer,
        borderRadius: BorderRadius.circular(26),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // =================================
          // TITLE + STATUS
          // =================================
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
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
                  size: 25,
                  color: passed ? colors.primary : colors.error,
                ),
              ),

              const SizedBox(width: 13),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      history.pantunTitle.isEmpty
                          ? 'Latihan Pantun'.tr
                          : history.pantunTitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w900,
                        height: 1.2,
                        color: passed
                            ? colors.onPrimaryContainer
                            : colors.onErrorContainer,
                      ),
                    ),

                    if (history.kategori.isNotEmpty) ...[
                      const SizedBox(height: 4),

                      Text(
                        history.kategori,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: passed
                              ? colors.onPrimaryContainer.withValues(
                                  alpha: 0.78,
                                )
                              : colors.onErrorContainer.withValues(alpha: 0.78),
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(width: 10),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  passed ? 'LULUS'.tr : 'LUM LULUS'.tr,
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w900,
                    color: passed ? colors.primary : colors.error,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // =================================
          // SCORE
          // =================================
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                history.score.toStringAsFixed(0),
                style: theme.textTheme.displaySmall?.copyWith(
                  fontWeight: FontWeight.w900,
                  height: 1,
                  color: passed
                      ? colors.onPrimaryContainer
                      : colors.onErrorContainer,
                ),
              ),

              const SizedBox(width: 6),

              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  '/ 100',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: passed
                        ? colors.onPrimaryContainer.withValues(alpha: 0.75)
                        : colors.onErrorContainer.withValues(alpha: 0.75),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          LinearProgressIndicator(
            value: (history.score / 100).clamp(0.0, 1.0).toDouble(),
            minHeight: 6,
            borderRadius: BorderRadius.circular(10),
            backgroundColor: colors.surface.withValues(alpha: 0.55),
          ),

          const SizedBox(height: 20),

          // =================================
          // STATISTIK SINGKAT
          // =================================
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
            decoration: BoxDecoration(
              color: colors.surface.withValues(alpha: 0.68),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _buildMetric(
                    context: context,
                    value: '${history.correctCount}',
                    label: 'Benagh'.tr,
                  ),
                ),

                Container(width: 1, height: 30, color: colors.outlineVariant),

                Expanded(
                  child: _buildMetric(
                    context: context,
                    value: '${history.wrongCount}',
                    label: 'Lum Tepat'.tr,
                  ),
                ),

                Container(width: 1, height: 30, color: colors.outlineVariant),

                Expanded(
                  child: _buildMetric(
                    context: context,
                    value: '${accuracy.toStringAsFixed(0)}%',
                    label: 'Akurasi'.tr,
                  ),
                ),
              ],
            ),
          ),

          // =================================
          // METADATA
          // =================================
          if (_hasMetadata(history)) ...[
            const SizedBox(height: 18),

            _buildMetadata(context, history, passed),
          ],

          const SizedBox(height: 14),

          // =================================
          // DATE
          // =================================
          Row(
            children: [
              Icon(
                Icons.schedule_outlined,
                size: 15,
                color: passed
                    ? colors.onPrimaryContainer.withValues(alpha: 0.72)
                    : colors.onErrorContainer.withValues(alpha: 0.72),
              ),

              const SizedBox(width: 6),

              Text(
                _formatDate(history.createdAt),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: passed
                      ? colors.onPrimaryContainer.withValues(alpha: 0.72)
                      : colors.onErrorContainer.withValues(alpha: 0.72),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // =====================================
  // METADATA
  // =====================================

  Widget _buildMetadata(
    BuildContext context,
    LatihanHistoryModel history,
    bool passed,
  ) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final textColor = passed
        ? colors.onPrimaryContainer
        : colors.onErrorContainer;

    final items = <String>[];

    if (history.levelNumber > 0) {
      items.add('Level @number'.trParams({'number': '${history.levelNumber}'}));
    }

    if (history.difficultyLevel.isNotEmpty) {
      items.add(history.difficultyLevelLabel.tr);
    }

    if (history.pantunType.isNotEmpty) {
      items.add(history.pantunTypeLabel.tr);
    }

    if (history.answerMode.isNotEmpty) {
      items.add(history.isTextInput ? 'Tulis Jawaban'.tr : 'Pilih Jawaban'.tr);
    }

    return Wrap(
      spacing: 7,
      runSpacing: 7,
      children: List.generate(items.length, (index) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (index > 0) ...[
              Text(
                '•',
                style: TextStyle(color: textColor.withValues(alpha: 0.65)),
              ),
              const SizedBox(width: 7),
            ],

            Text(
              items[index],
              style: theme.textTheme.bodySmall?.copyWith(
                color: textColor.withValues(alpha: 0.82),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        );
      }),
    );
  }

  // =====================================
  // METRIC
  // =====================================

  Widget _buildMetric({
    required BuildContext context,
    required String value,
    required String label,
  }) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          maxLines: 1,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w900,
          ),
        ),

        const SizedBox(height: 3),

        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: theme.textTheme.labelSmall?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  // =====================================
  // ANSWER CARD
  // =====================================

  Widget _buildAnswerCard({
    required BuildContext context,
    required AnswerHistoryModel answer,
    required int questionNumber,
  }) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final semantic = answer.semanticScore.clamp(0.0, 1.0).toDouble();

    final contextScore = answer.contextScore.clamp(0.0, 1.0).toDouble();

    final rhyme = answer.rhymeScore.clamp(0.0, 1.0).toDouble();

    final finalScore = answer.finalScore.clamp(0.0, 1.0).toDouble();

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
          // =================================
          // HEADER
          // =================================
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: answer.isCorrect
                      ? colors.primaryContainer
                      : colors.errorContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '$questionNumber',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w900,
                    color: answer.isCorrect
                        ? colors.onPrimaryContainer
                        : colors.onErrorContainer,
                  ),
                ),
              ),

              const SizedBox(width: 11),

              Expanded(
                child: Text(
                  'Soal @number'.trParams({'number': '$questionNumber'}),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),

              Icon(
                answer.isCorrect
                    ? Icons.check_circle_rounded
                    : Icons.cancel_rounded,
                size: 24,
                color: answer.isCorrect ? colors.primary : colors.error,
              ),
            ],
          ),

          const SizedBox(height: 18),

          // =================================
          // USER ANSWER
          // =================================
          _buildAnswerInformation(
            context: context,
            icon: Icons.edit_outlined,
            title: 'Jawaban'.tr,
            value: answer.selectedAnswer,
          ),

          // =================================
          // REFERENCE
          // hanya tampil jika salah
          // =================================
          if (!answer.isCorrect) ...[
            const SizedBox(height: 13),

            _buildAnswerInformation(
              context: context,
              icon: Icons.lightbulb_outline_rounded,
              title: 'Jawaban yang Tepat'.tr,
              value: answer.referenceAnswer,
            ),
          ],

          const SizedBox(height: 20),

          // =================================
          // SCORES
          // =================================
          _buildScore(context: context, label: 'Makna'.tr, score: semantic),

          const SizedBox(height: 11),

          _buildScore(context: context, label: 'Konteks'.tr, score: contextScore),

          const SizedBox(height: 11),

          _buildScore(context: context, label: 'Rima'.tr, score: rhyme),

          const SizedBox(height: 18),

          // =================================
          // FINAL SCORE
          // =================================
          Row(
            children: [
              Expanded(
                child: Text(
                  'Nilai Akhir'.tr,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),

              Text(
                '${(finalScore * 100).toStringAsFixed(0)}%',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: answer.isCorrect ? colors.primary : colors.error,
                ),
              ),
            ],
          ),

          // =================================
          // EXPLANATION
          // =================================
          if (answer.explanation.trim().isNotEmpty) ...[
            const SizedBox(height: 16),

            Container(
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: colors.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    size: 19,
                    color: colors.onSurfaceVariant,
                  ),

                  const SizedBox(width: 9),

                  Expanded(
                    child: Text(
                      localizedNlpExplanation(
                        semanticScore: answer.semanticScore,
                        contextScore: answer.contextScore,
                        rhymeScore: answer.rhymeScore,
                        isCorrect: answer.isCorrect,
                      ),
                      style: theme.textTheme.bodySmall?.copyWith(
                        height: 1.5,
                        color: colors.onSurfaceVariant,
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
  // ANSWER INFORMATION
  // =====================================

  Widget _buildAnswerInformation({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String value,
  }) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 19, color: colors.primary),

        const SizedBox(width: 9),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),

              const SizedBox(height: 3),

              Text(
                value.trim().isEmpty ? '-' : value,
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // =====================================
  // SCORE
  // =====================================

  Widget _buildScore({
    required BuildContext context,
    required String label,
    required double score,
  }) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final percentage = score * 100;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ),

            Text(
              '${percentage.toStringAsFixed(0)}%',
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),

        const SizedBox(height: 6),

        LinearProgressIndicator(
          value: score,
          minHeight: 5,
          borderRadius: BorderRadius.circular(8),
          backgroundColor: colors.surfaceContainerHighest,
        ),
      ],
    );
  }

  // =====================================
  // NO ANSWERS
  // =====================================

  Widget _buildNoAnswerDetail(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 26),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Column(
        children: [
          Icon(
            Icons.history_outlined,
            size: 34,
            color: colors.onSurfaceVariant,
          ),

          const SizedBox(height: 12),

          Text(
            'Rincian jawaban lum adau.'.tr,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),

          const SizedBox(height: 5),

          Text(
            'Riwayat lama mungkin lum nyimpan rincian soal.'.tr,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              height: 1.45,
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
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
        title: Text(
          'Riwayat Belajagh'.tr,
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
                'Riwayat lum pacak dibukau'.tr,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),

              const SizedBox(height: 7),

              Text(
                'Data riwayat lum ditemukan.'.tr,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),

              const SizedBox(height: 22),

              FilledButton.icon(
                onPressed: Get.back,
                icon: const Icon(Icons.arrow_back_rounded),
                label: Text('Baliak'.tr),
              ),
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
  // HAS METADATA
  // =====================================

  bool _hasMetadata(LatihanHistoryModel history) {
    return history.levelNumber > 0 ||
        history.difficultyLevel.isNotEmpty ||
        history.pantunType.isNotEmpty ||
        history.answerMode.isNotEmpty;
  }

  // =====================================
  // FORMAT DATE
  // =====================================

  String _formatDate(DateTime? date) {
    if (date == null) {
      return 'Waktu lum tersedia'.tr;
    }

    final day = date.day.toString().padLeft(2, '0');

    final month = date.month.toString().padLeft(2, '0');

    final year = date.year;

    final hour = date.hour.toString().padLeft(2, '0');

    final minute = date.minute.toString().padLeft(2, '0');

    return '$day/$month/$year • $hour:$minute';
  }
}
