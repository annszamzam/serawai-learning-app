import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/leaderboard_controller.dart';

class LeaderboardView extends GetView<LeaderboardController> {
  const LeaderboardView({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text('Papan Peringkat'.tr),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value) {
            return const Center(child: CircularProgressIndicator());
          }

          if (controller.errorMessage.value.isNotEmpty) {
            return _ErrorState(
              message: controller.errorMessage.value,
              onRetry: controller.loadLeaderboard,
            );
          }

          final data = controller.leaderboard.value;

          if (data == null || data.entries.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Belum ada peringkat minggu ini.'.tr,
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: controller.loadLeaderboard,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 32),
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Peringkat Mingguan'.tr,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w900,
                              color: colors.onPrimaryContainer,
                            ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Minggu @week'.trParams({'week': data.weekId}),
                        style: TextStyle(
                          color: colors.onPrimaryContainer.withValues(alpha: .78),
                        ),
                      ),
                      if (data.currentUser != null) ...[
                        const SizedBox(height: 16),
                        Text(
                          'Peringkat Anda: #@rank • @xp XP'.trParams({
                            'rank': '${data.currentUser!.rank}',
                            'xp': '${data.currentUser!.weeklyXp}',
                          }),
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            color: colors.onPrimaryContainer,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                ...data.entries.map((entry) {
                  final isMe = entry.isCurrentUser;

                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    color: isMe ? colors.secondaryContainer : null,
                    child: ListTile(
                      leading: CircleAvatar(
                        child: Text('${entry.rank}'),
                      ),
                      title: Text(
                        entry.displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                      subtitle: Text(
                        '@count pantun • rata-rata @score'.trParams({
                          'count': '${entry.uniquePantunCount}',
                          'score': entry.averageScore.toStringAsFixed(0),
                        }),
                      ),
                      trailing: Text(
                        '${entry.weeklyXp} XP',
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),
          );
        }),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off_rounded, size: 46),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: onRetry,
              child: Text('Coba Lagi'.tr),
            ),
          ],
        ),
      ),
    );
  }
}
