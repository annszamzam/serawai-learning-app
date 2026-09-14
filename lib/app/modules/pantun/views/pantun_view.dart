import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/pantun_controller.dart';

class PantunView extends GetView<PantunController> {
  const PantunView({super.key});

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
        title: const Text(
          'Pantun Serawai',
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
          // EMPTY
          // =================================
          if (controller.pantunList.isEmpty) {
            return _buildEmpty(context);
          }

          // =================================
          // CONTENT
          // =================================
          return RefreshIndicator(
            onRefresh: controller.refreshPantun,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
              children: [
                // =================================
                // INTRO
                // =================================
                _buildIntro(context),

                const SizedBox(height: 24),

                // =================================
                // LIST PANTUN
                // =================================
                ...List.generate(controller.pantunList.length, (index) {
                  final pantun = controller.pantunList[index];

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _buildPantunItem(
                      context: context,
                      index: index,
                      pantun: pantun,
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
          );
        }),
      ),
    );
  }

  // =====================================
  // INTRO
  // =====================================

  Widget _buildIntro(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Pilih Pantun',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w900,
          ),
        ),

        const SizedBox(height: 6),

        Text(
          'Pilih salah satu pantun batan mulai latihan.',
          style: theme.textTheme.bodyMedium?.copyWith(
            height: 1.45,
            color: colors.onSurfaceVariant,
          ),
        ),

        const SizedBox(height: 14),

        Row(
          children: [
            Icon(Icons.auto_stories_outlined, size: 17, color: colors.primary),

            const SizedBox(width: 7),

            Text(
              '${controller.pantunList.length} pantun tersedia',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ],
    );
  }

  // =====================================
  // PANTUN ITEM
  // =====================================

  Widget _buildPantunItem({
    required BuildContext context,
    required int index,
    required dynamic pantun,
  }) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Material(
      color: colors.surfaceContainerLow,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () {
          controller.openPantun(pantun);
        },
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: colors.outlineVariant),
          ),
          child: Row(
            children: [
              // =================================
              // NUMBER
              // =================================
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Text(
                  '${index + 1}',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                    color: colors.onPrimaryContainer,
                  ),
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
                      pantun.judul,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),

                    const SizedBox(height: 7),

                    Row(
                      children: [
                        Icon(
                          Icons.school_outlined,
                          size: 15,
                          color: colors.onSurfaceVariant,
                        ),

                        const SizedBox(width: 5),

                        Flexible(
                          child: Text(
                            pantun.level.isEmpty
                                ? 'Pantun Serawai'
                                : pantun.level,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ),

                        const SizedBox(width: 9),

                        Text(
                          '•',
                          style: TextStyle(color: colors.onSurfaceVariant),
                        ),

                        const SizedBox(width: 9),

                        Icon(
                          Icons.music_note_rounded,
                          size: 15,
                          color: colors.onSurfaceVariant,
                        ),

                        const SizedBox(width: 4),

                        Text(
                          pantun.polaRima.isEmpty ? '-' : pantun.polaRima,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 10),

              // =================================
              // OPEN
              // =================================
              Icon(
                Icons.chevron_right_rounded,
                size: 24,
                color: colors.onSurfaceVariant,
              ),
            ],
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
            'Ngambik pantun...',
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
      onRefresh: controller.refreshPantun,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(28),
        children: [
          const SizedBox(height: 150),

          Icon(
            Icons.auto_stories_outlined,
            size: 54,
            color: colors.onSurfaceVariant,
          ),

          const SizedBox(height: 16),

          Text(
            'Lum adau pantun',
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            'Data pantun batan tingkat ni lum tersedia.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
              height: 1.4,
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
                size: 28,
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

            const SizedBox(height: 8),

            Text(
              controller.errorMessage.value,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),

            const SizedBox(height: 22),

            FilledButton.icon(
              onPressed: controller.loadPantun,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Cubau Lagi'),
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
}
