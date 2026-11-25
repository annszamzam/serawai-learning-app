import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/models/pantun_model.dart';
import '../controllers/pantun_controller.dart';

class PantunView extends GetView<PantunController> {
  const PantunView({super.key});

  @override
  Widget build(BuildContext context) {
    final colors =
        Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colors.surface,

      // =====================================
      // APP BAR
      // =====================================

      appBar: AppBar(
        elevation: 0,
        backgroundColor: colors.surface,
        surfaceTintColor:
            Colors.transparent,
        title: Text(
          'Pantun Serawai'.tr,
          style: TextStyle(
            fontWeight: FontWeight.w800,
          ),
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

          if (controller
              .errorMessage.value.isNotEmpty) {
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
            onRefresh:
                controller.refreshPantun,
            child: ListView(
              physics:
                  const AlwaysScrollableScrollPhysics(),
              padding:
                  const EdgeInsets.fromLTRB(
                20,
                12,
                20,
                32,
              ),
              children: [
                _buildIntro(context),

                const SizedBox(height: 24),

                ...List.generate(
                  controller.pantunList.length,
                  (index) {
                    final pantun =
                        controller.pantunList[
                            index];

                    final unlocked =
                        controller
                            .isPantunUnlocked(
                      index,
                    );

                    final completed =
                        controller
                            .isPantunCompleted(
                      pantun,
                    );

                    return Padding(
                      padding:
                          const EdgeInsets.only(
                        bottom: 10,
                      ),
                      child: _buildPantunItem(
                        context: context,
                        index: index,
                        pantun: pantun,
                        unlocked: unlocked,
                        completed: completed,
                      ),
                    );
                  },
                ),

                const SizedBox(height: 22),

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

  Widget _buildIntro(
    BuildContext context,
  ) {
    final theme =
        Theme.of(context);

    final colors =
        theme.colorScheme;

    final completed =
        controller.completedPantunIds.length;

    final total =
        controller.pantunList.length;

    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        Text(
          'Pilih Pantun'.tr,
          style:
              theme.textTheme.headlineSmall
                  ?.copyWith(
            fontWeight: FontWeight.w900,
          ),
        ),

        const SizedBox(height: 6),

        Text(
          ('Udimkah pantun satu-satu ' 'batan membuka pantun berikutnyau.').tr,
          style:
              theme.textTheme.bodyMedium
                  ?.copyWith(
            height: 1.45,
            color:
                colors.onSurfaceVariant,
          ),
        ),

        const SizedBox(height: 14),

        Row(
          children: [
            Icon(
              Icons.auto_stories_outlined,
              size: 17,
              color: colors.primary,
            ),

            const SizedBox(width: 7),

            Text(
              '@completed dari @total pantun udim'.trParams({
                'completed': '$completed',
                'total': '$total',
              }),
              style:
                  theme.textTheme.bodySmall
                      ?.copyWith(
                color:
                    colors.onSurfaceVariant,
                fontWeight:
                    FontWeight.w600,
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
    required PantunModel pantun,
    required bool unlocked,
    required bool completed,
  }) {
    final theme =
        Theme.of(context);

    final colors =
        theme.colorScheme;

    final backgroundColor = !unlocked
        ? colors.surfaceContainerLow
            .withValues(alpha: 0.55)
        : colors.surfaceContainerLow;

    return Material(
      color: backgroundColor,
      borderRadius:
          BorderRadius.circular(18),
      child: InkWell(
        borderRadius:
            BorderRadius.circular(18),

        onTap: () {
          controller.openPantun(
            pantun: pantun,
            index: index,
          );
        },

        child: Container(
          padding:
              const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius:
                BorderRadius.circular(18),
            border: Border.all(
              color:
                  colors.outlineVariant,
            ),
          ),
          child: Row(
            children: [
              // =================================
              // NUMBER / STATUS
              // =================================

              Container(
                width: 48,
                height: 48,
                alignment:
                    Alignment.center,
                decoration: BoxDecoration(
                  color: completed
                      ? colors.primaryContainer
                      : unlocked
                      ? colors.primaryContainer
                      : colors
                          .surfaceContainerHighest,
                  borderRadius:
                      BorderRadius.circular(
                    15,
                  ),
                ),
                child: completed
                    ? Icon(
                        Icons
                            .check_rounded,
                        color: colors
                            .onPrimaryContainer,
                      )
                    : !unlocked
                    ? Icon(
                        Icons
                            .lock_outline_rounded,
                        size: 21,
                        color: colors
                            .onSurfaceVariant,
                      )
                    : Text(
                        '${index + 1}',
                        style: theme
                            .textTheme
                            .titleMedium
                            ?.copyWith(
                          fontWeight:
                              FontWeight
                                  .w900,
                          color: colors
                              .onPrimaryContainer,
                        ),
                      ),
              ),

              const SizedBox(width: 14),

              // =================================
              // CONTENT
              // =================================

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment
                          .start,
                  children: [
                    Text(
                      pantun.judul,
                      maxLines: 2,
                      overflow:
                          TextOverflow
                              .ellipsis,
                      style: theme
                          .textTheme
                          .titleMedium
                          ?.copyWith(
                        fontWeight:
                            FontWeight.w800,
                        color: !unlocked
                            ? colors
                                .onSurfaceVariant
                            : colors
                                .onSurface,
                      ),
                    ),

                    const SizedBox(
                      height: 6,
                    ),

                    if (completed)
                      Text(
                        'Udim'.tr,
                        style: theme
                            .textTheme
                            .bodySmall
                            ?.copyWith(
                          color:
                              colors.primary,
                          fontWeight:
                              FontWeight.w700,
                        ),
                      )
                    else if (!unlocked)
                      Text(
                        ('Udimkah pantun ' 'sebelumnyau').tr,
                        style: theme
                            .textTheme
                            .bodySmall
                            ?.copyWith(
                          color: colors
                              .onSurfaceVariant,
                        ),
                      )
                    else
                      Text(
                        'Siap dikerjau'.tr,
                        style: theme
                            .textTheme
                            .bodySmall
                            ?.copyWith(
                          color: colors
                              .onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),

              const SizedBox(width: 10),

              // =================================
              // TRAILING
              // =================================

              if (completed)
                Icon(
                  Icons
                      .check_circle_rounded,
                  color: colors.primary,
                  size: 22,
                )
              else if (!unlocked)
                Icon(
                  Icons
                      .lock_outline_rounded,
                  color: colors
                      .onSurfaceVariant,
                  size: 21,
                )
              else
                Icon(
                  Icons
                      .chevron_right_rounded,
                  size: 24,
                  color: colors
                      .onSurfaceVariant,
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

  Widget _buildLoading(
    BuildContext context,
  ) {
    final theme =
        Theme.of(context);

    final colors =
        theme.colorScheme;

    return Center(
      child: Column(
        mainAxisSize:
            MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),

          const SizedBox(height: 16),

          Text(
            'Ngambik pantun...'.tr,
            style: theme
                .textTheme.bodyMedium
                ?.copyWith(
              color:
                  colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  // =====================================
  // EMPTY
  // =====================================

  Widget _buildEmpty(
    BuildContext context,
  ) {
    final theme =
        Theme.of(context);

    final colors =
        theme.colorScheme;

    return RefreshIndicator(
      onRefresh:
          controller.refreshPantun,
      child: ListView(
        physics:
            const AlwaysScrollableScrollPhysics(),
        padding:
            const EdgeInsets.all(28),
        children: [
          const SizedBox(height: 150),

          Icon(
            Icons.auto_stories_outlined,
            size: 54,
            color:
                colors.onSurfaceVariant,
          ),

          const SizedBox(height: 16),

          Text(
            'Lum adau pantun'.tr,
            textAlign:
                TextAlign.center,
            style: theme
                .textTheme.titleMedium
                ?.copyWith(
              fontWeight:
                  FontWeight.w800,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            ('Data pantun batan tingkat ' 'ni lum tersedia.').tr,
            textAlign:
                TextAlign.center,
            style: theme
                .textTheme.bodyMedium
                ?.copyWith(
              color:
                  colors.onSurfaceVariant,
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

  Widget _buildError(
    BuildContext context,
  ) {
    final theme =
        Theme.of(context);

    final colors =
        theme.colorScheme;

    return Center(
      child: Padding(
        padding:
            const EdgeInsets.all(28),
        child: Column(
          mainAxisSize:
              MainAxisSize.min,
          children: [
            Container(
              width: 58,
              height: 58,
              decoration:
                  BoxDecoration(
                color:
                    colors.errorContainer,
                borderRadius:
                    BorderRadius.circular(
                  18,
                ),
              ),
              child: Icon(
                Icons
                    .error_outline_rounded,
                size: 28,
                color: colors
                    .onErrorContainer,
              ),
            ),

            const SizedBox(height: 18),

            Text(
              'Pantun lum pacak dibukau'.tr,
              textAlign:
                  TextAlign.center,
              style: theme
                  .textTheme.titleLarge
                  ?.copyWith(
                fontWeight:
                    FontWeight.w800,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              controller
                  .errorMessage.value.tr,
              textAlign:
                  TextAlign.center,
              style: theme
                  .textTheme.bodyMedium
                  ?.copyWith(
                color: colors
                    .onSurfaceVariant,
              ),
            ),

            const SizedBox(height: 22),

            FilledButton.icon(
              onPressed:
                  controller.loadData,
              icon: const Icon(
                Icons.refresh_rounded,
              ),
              label: Text(
                'Cubau Lagi'.tr,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =====================================
  // FOOTER
  // =====================================

  Widget _buildFooter(
    BuildContext context,
  ) {
    final theme =
        Theme.of(context);

    final colors =
        theme.colorScheme;

    return Column(
      children: [
        Icon(
          Icons.auto_stories_outlined,
          size: 20,
          color: colors.primary,
        ),

        const SizedBox(height: 7),

        Text(
          ('Pantun Serawai • ' 'Bengkulu Selatan').tr,
          textAlign:
              TextAlign.center,
          style: theme
              .textTheme.bodySmall
              ?.copyWith(
            color:
                colors.onSurfaceVariant,
            fontWeight:
                FontWeight.w500,
          ),
        ),
      ],
    );
  }
}