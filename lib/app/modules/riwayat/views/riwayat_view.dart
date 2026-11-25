import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/models/latihan_history_model.dart';
import '../../../routes/app_routes.dart';
import '../controllers/riwayat_controller.dart';

class RiwayatView extends GetView<RiwayatController> {
  const RiwayatView({super.key});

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
          'Riwayat Belajagh'.tr,
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),

      // =====================================
      // BODY
      // =====================================
      body: SafeArea(
        top: false,
        child: Obx(() {
          // =================================
          // LOADING
          // =================================
          if (controller.isLoading.value) {
            return _buildLoading(context);
          }

          // =================================
          // ERROR
          // =================================
          if (controller.errorMessage.value.isNotEmpty) {
            return _buildError(context);
          }

          // =================================
          // CONTENT
          // =================================
          return RefreshIndicator(
            onRefresh: controller.loadHistories,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
              children: [
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 540),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // =================================
                        // SUMMARY
                        // =================================
                        _buildSummary(context),

                        const SizedBox(height: 30),

                        // =================================
                        // TITLE
                        // =================================
                        _buildHistoryTitle(context),

                        const SizedBox(height: 16),

                        // =================================
                        // HISTORY LIST
                        // =================================
                        if (controller.histories.isEmpty)
                          _buildEmpty(context)
                        else
                          ...controller.histories.map(
                            (history) => Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: _buildHistoryCard(context, history),
                            ),
                          ),

                        const SizedBox(height: 26),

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
          );
        }),
      ),
    );
  }

  // =====================================
  // SUMMARY
  // =====================================

  Widget _buildSummary(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final accuracy = controller.accuracy.clamp(0.0, 100.0).toDouble();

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
          // HEADER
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
                  Icons.insights_rounded,
                  size: 25,
                  color: colors.primary,
                ),
              ),

              const SizedBox(width: 13),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Progres Belajagh'.tr,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w900,
                        color: colors.onPrimaryContainer,
                      ),
                    ),

                    const SizedBox(height: 3),

                    Text(
                      'Ringkasan hasil latihan.'.tr,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onPrimaryContainer.withValues(
                          alpha: 0.78,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // =================================
          // METRICS
          // =================================
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 15),
            decoration: BoxDecoration(
              color: colors.surface.withValues(alpha: 0.72),
              borderRadius: BorderRadius.circular(17),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _buildMetric(
                    context: context,
                    value: '${controller.totalLatihan}',
                    label: 'Latihan'.tr,
                  ),
                ),

                _buildMetricDivider(context),

                Expanded(
                  child: _buildMetric(
                    context: context,
                    value: controller.averageScore.toStringAsFixed(0),
                    label: 'Ratau Nilai'.tr,
                  ),
                ),

                _buildMetricDivider(context),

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

          const SizedBox(height: 18),

          // =================================
          // ACCURACY
          // =================================
          Row(
            children: [
              Expanded(
                child: Text(
                  'Jawaban Benagh'.tr,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: colors.onPrimaryContainer,
                  ),
                ),
              ),

              Text(
                '${controller.totalBenar} / $_totalSoal',
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: colors.onPrimaryContainer,
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          LinearProgressIndicator(
            value: accuracy / 100,
            minHeight: 6,
            borderRadius: BorderRadius.circular(10),
            backgroundColor: colors.surface.withValues(alpha: 0.55),
          ),
        ],
      ),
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
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w900,
          ),
        ),

        const SizedBox(height: 4),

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
  // METRIC DIVIDER
  // =====================================

  Widget _buildMetricDivider(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(width: 1, height: 34, color: colors.outlineVariant);
  }

  // =====================================
  // HISTORY TITLE
  // =====================================

  Widget _buildHistoryTitle(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Latihan yang Udim'.tr,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w900,
          ),
        ),

        const SizedBox(height: 5),

        Text(
          controller.histories.isEmpty
              ? 'Lum adau latihan yang tersimpan.'.tr
              : '@count riwayat latihan tersimpan.'.trParams({
                  'count': '${controller.histories.length}',
                }),
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  // =====================================
  // HISTORY CARD
  // =====================================

  Widget _buildHistoryCard(BuildContext context, LatihanHistoryModel history) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final passed = history.score >= 70;

    return Material(
      color: colors.surfaceContainerLow,
      borderRadius: BorderRadius.circular(19),
      child: InkWell(
        borderRadius: BorderRadius.circular(19),
        onTap: () {
          Get.toNamed(Routes.riwayatDetail, arguments: history);
        },
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(19),
            border: Border.all(color: colors.outlineVariant),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // =================================
              // SCORE
              // =================================
              Container(
                width: 54,
                height: 54,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: passed
                      ? colors.primaryContainer
                      : colors.errorContainer,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  history.score.toStringAsFixed(0),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                    color: passed
                        ? colors.onPrimaryContainer
                        : colors.onErrorContainer,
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
                    // =================================
                    // TITLE
                    // =================================
                    Text(
                      history.pantunTitle.isEmpty
                          ? 'Latihan Pantun'.tr
                          : history.pantunTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),

                    const SizedBox(height: 5),

                    // =================================
                    // METADATA
                    // =================================
                    Text(
                      _historyMetadata(history),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),

                    const SizedBox(height: 9),

                    // =================================
                    // STATUS + DATE
                    // =================================
                    Row(
                      children: [
                        Icon(
                          passed
                              ? Icons.check_circle_rounded
                              : Icons.info_outline_rounded,
                          size: 16,
                          color: passed ? colors.primary : colors.error,
                        ),

                        const SizedBox(width: 5),

                        Text(
                          passed ? 'Lulus'.tr : 'Lum Lulus'.tr,
                          style: theme.textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: passed ? colors.primary : colors.error,
                          ),
                        ),

                        const SizedBox(width: 8),

                        Text(
                          '•',
                          style: TextStyle(color: colors.onSurfaceVariant),
                        ),

                        const SizedBox(width: 8),

                        Icon(
                          Icons.schedule_outlined,
                          size: 14,
                          color: colors.onSurfaceVariant,
                        ),

                        const SizedBox(width: 4),

                        Expanded(
                          child: Text(
                            _formatDate(history.createdAt),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 8),

              // =================================
              // OPEN
              // =================================
              Icon(
                Icons.chevron_right_rounded,
                size: 23,
                color: colors.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // =====================================
  // HISTORY METADATA
  // =====================================

  String _historyMetadata(LatihanHistoryModel history) {
    final values = <String>[];

    if (history.levelNumber > 0) {
      values.add('Level @number'.trParams({'number': '${history.levelNumber}'}));
    }

    if (history.pantunType.isNotEmpty) {
      values.add(history.pantunTypeLabel.tr);
    } else if (history.kategori.isNotEmpty) {
      values.add(history.kategori.tr);
    }

    if (history.answerMode.isNotEmpty) {
      values.add(history.isTextInput ? 'Tulis Jawaban'.tr : 'Pilih Jawaban'.tr);
    }

    if (values.isEmpty) {
      return 'Pantun Serawai'.tr;
    }

    return values.join(' • ');
  }

  // =====================================
  // TOTAL SOAL
  // =====================================

  int get _totalSoal {
    int total = 0;

    for (final history in controller.histories) {
      total += history.totalQuestions;
    }

    return total;
  }

  // =====================================
  // EMPTY
  // =====================================

  Widget _buildEmpty(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Column(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: colors.primaryContainer,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              Icons.history_rounded,
              size: 27,
              color: colors.onPrimaryContainer,
            ),
          ),

          const SizedBox(height: 16),

          Text(
            'Lum adau riwayat'.tr,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            ('Udimkah latihan pantun batan ' 'ngeliat progres belajagh di sini.').tr,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              height: 1.5,
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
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
            'Ngambik riwayat...'.tr,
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
              'Riwayat lum pacak dibukau'.tr,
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
              onPressed: controller.loadHistories,
              icon: const Icon(Icons.refresh_rounded),
              label: Text('Cubau Lagi'.tr),
            ),
          ],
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
