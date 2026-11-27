import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../data/models/leaderboard_model.dart';
import '../controllers/leaderboard_controller.dart';

class LeaderboardView extends GetView<LeaderboardController> {
  const LeaderboardView({super.key});

  static const String _backgroundAsset =
      'assets/images/leaderboard/leaderboard_background.png';

  static const String _weeklyCardAsset =
      'assets/images/leaderboard/leaderboard_weekly_card.png';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEAF6FF),
      body: Stack(
        children: [
          const Positioned.fill(
            child: Image(
              image: AssetImage(_backgroundAsset),
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.white.withValues(alpha: 0.01),
                    Colors.white.withValues(alpha: 0.05),
                    Colors.white.withValues(alpha: 0.10),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Obx(() {
              if (controller.isLoading.value &&
                  controller.leaderboard.value == null) {
                return const _LeaderboardLoading();
              }

              if (controller.errorMessage.value.isNotEmpty &&
                  controller.leaderboard.value == null) {
                return _LeaderboardError(
                  message: controller.errorMessage.value,
                  onRetry: controller.loadLeaderboard,
                );
              }

              final data = controller.leaderboard.value;

              return RefreshIndicator(
                color: _LeaderboardColors.deepBlue,
                backgroundColor: Colors.white,
                onRefresh: controller.loadLeaderboard,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final horizontalPadding =
                        constraints.maxWidth < 380 ? 14.0 : 20.0;

                    return CustomScrollView(
                      physics: const AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics(),
                      ),
                      slivers: [
                        SliverPadding(
                          padding: EdgeInsets.fromLTRB(
                            horizontalPadding,
                            12,
                            horizontalPadding,
                            30,
                          ),
                          sliver: SliverList(
                            delegate: SliverChildListDelegate(
                              [
                                _buildTopHeader(),
                                const SizedBox(height: 20),
                                if (data != null)
                                  _buildWeeklySummary(data)
                                else
                                  const SizedBox.shrink(),
                                const SizedBox(height: 18),
                                if (data == null || data.entries.isEmpty)
                                  _buildEmptyState()
                                else
                                  ..._buildLeaderboardCards(data),
                                const SizedBox(height: 110),
                              ],
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildTopHeader() {
    return Row(
      children: [
        _BackButton(
          onTap: Get.back,
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Container(
            height: 64,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFF1268C6),
                  Color(0xFF07459E),
                  Color(0xFF06347F),
                ],
              ),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(
                color: const Color(0xFFFFD55A),
                width: 2.4,
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF003D85).withValues(alpha: 0.28),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                ),
                BoxShadow(
                  color: Colors.white.withValues(alpha: 0.55),
                  blurRadius: 3,
                  offset: const Offset(0, -1),
                ),
              ],
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned(
                  left: 4,
                  child: _GoldDiamond(
                    size: 18,
                  ),
                ),
                Positioned(
                  right: 4,
                  child: _GoldDiamond(
                    size: 18,
                  ),
                ),
                Text(
                  'Papan Peringkat'.tr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.breeSerif(
                    color: Colors.white,
                    fontSize: 29,
                    height: 1,
                    shadows: const [
                      Shadow(
                        color: Color(0xAA05215D),
                        blurRadius: 4,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildWeeklySummary(LeaderboardModel data) {
    final currentUser = data.currentUser;
    final weekText = _formatWeekRange(data.weekId);

    return AspectRatio(
      aspectRatio: 1916 / 821,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF05295F).withValues(alpha: 0.25),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(30),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                _weeklyCardAsset,
                fit: BoxFit.cover,
              ),
              Positioned(
                left: 24,
                top: 24,
                right: 175,
                bottom: 22,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final compact = constraints.maxWidth < 230;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Peringkat Mingguan'.tr,
                            style: GoogleFonts.breeSerif(
                              color: Colors.white,
                              fontSize: compact ? 25 : 32,
                              height: 1,
                              shadows: const [
                                Shadow(
                                  color: Color(0x88001445),
                                  blurRadius: 5,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(height: compact ? 10 : 14),
                        _SummaryLine(
                          icon: Icons.calendar_month_rounded,
                          text: 'Minggu @week'.trParams({
                            'week': weekText,
                          }),
                        ),
                        const SizedBox(height: 7),
                        Container(
                          height: 1,
                          width: 230,
                          color: Colors.white.withValues(alpha: 0.46),
                        ),
                        const SizedBox(height: 7),
                        _SummaryLine(
                          icon: Icons.workspace_premium_rounded,
                          text: currentUser == null
                              ? 'Peringkat Anda: #@rank • @xp XP'.trParams({
                                  'rank': '—',
                                  'xp': '0',
                                })
                              : 'Peringkat Anda: #@rank • @xp XP'.trParams({
                                  'rank': '${currentUser.rank}',
                                  'xp': '${currentUser.weeklyXp}',
                                }),
                          highlightFromColon: true,
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildLeaderboardCards(LeaderboardModel data) {
    final visibleEntries = <LeaderboardEntryModel>[
      ...data.entries,
    ];

    final currentUser = data.currentUser;

    if (currentUser != null) {
      final alreadyVisible = visibleEntries.any(
        (entry) =>
            entry.rank == currentUser.rank &&
            entry.displayName == currentUser.displayName,
      );

      if (!alreadyVisible) {
        visibleEntries.add(currentUser);
      }
    }

    return visibleEntries
        .map(
          (entry) => Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: _LeaderboardEntryCard(
              entry: entry,
            ),
          ),
        )
        .toList();
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 24,
        vertical: 34,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(
          color: _LeaderboardColors.gold,
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: _LeaderboardColors.navy.withValues(alpha: 0.10),
            blurRadius: 14,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Column(
        children: [
          const Icon(
            Icons.emoji_events_outlined,
            color: _LeaderboardColors.goldDark,
            size: 52,
          ),
          const SizedBox(height: 12),
          Text(
            'Belum ada peringkat minggu ini.'.tr,
            textAlign: TextAlign.center,
            style: GoogleFonts.nunito(
              color: _LeaderboardColors.navy,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  String _formatWeekRange(String weekId) {
    final start = DateTime.tryParse(weekId);

    if (start == null) {
      return weekId;
    }

    final end = start.add(const Duration(days: 6));

    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];

    if (start.month == end.month &&
        start.year == end.year) {
      return '${start.day} – ${end.day} '
          '${months[start.month - 1]} ${start.year}';
    }

    if (start.year == end.year) {
      return '${start.day} ${months[start.month - 1]} – '
          '${end.day} ${months[end.month - 1]} ${end.year}';
    }

    return '${start.day} ${months[start.month - 1]} ${start.year} – '
        '${end.day} ${months[end.month - 1]} ${end.year}';
  }
}

class _LeaderboardEntryCard extends StatelessWidget {
  const _LeaderboardEntryCard({
    required this.entry,
  });

  final LeaderboardEntryModel entry;

  @override
  Widget build(BuildContext context) {
    final palette = _RankPalette.forRank(
      entry.rank,
      isCurrentUser: entry.isCurrentUser,
    );

    return Container(
      constraints: const BoxConstraints(
        minHeight: 116,
      ),
      padding: const EdgeInsets.fromLTRB(13, 13, 14, 13),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: palette.cardGradient,
        ),
        borderRadius: BorderRadius.circular(27),
        border: Border.all(
          color: palette.border,
          width: entry.isCurrentUser ? 2.2 : 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: palette.shadow,
            blurRadius: 15,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Row(
        children: [
          _RankMedal(
            rank: entry.rank,
            palette: palette,
          ),
          const SizedBox(width: 11),
          _AvatarBadge(
            entry: entry,
            palette: palette,
          ),
          const SizedBox(width: 12),
          Container(
            width: 2,
            height: 64,
            decoration: BoxDecoration(
              color: _LeaderboardColors.gold.withValues(alpha: 0.88),
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        entry.displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.nunito(
                          color: _LeaderboardColors.navy,
                          fontSize: 20,
                          height: 1,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    if (entry.isCurrentUser) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: _LeaderboardColors.deepBlue,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          'Anda',
                          style: GoogleFonts.nunito(
                            color: Colors.white,
                            fontSize: 9.5,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 7),
                Text(
                  '@count pantun • rata-rata @score'.trParams({
                    'count': '${entry.uniquePantunCount}',
                    'score': entry.averageScore.toStringAsFixed(0),
                  }),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.nunito(
                    color: _LeaderboardColors.navy.withValues(alpha: 0.86),
                    fontSize: 13.5,
                    height: 1.15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          _XpPill(
            xp: entry.weeklyXp,
          ),
        ],
      ),
    );
  }
}

class _RankMedal extends StatelessWidget {
  const _RankMedal({
    required this.rank,
    required this.palette,
  });

  final int rank;
  final _RankPalette palette;

  @override
  Widget build(BuildContext context) {
    if (rank > 3) {
      return Container(
        width: 64,
        height: 64,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            colors: palette.medalGradient,
          ),
          border: Border.all(
            color: palette.medalBorder,
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: palette.shadow,
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Text(
          '$rank',
          style: GoogleFonts.nunito(
            color: _LeaderboardColors.navy,
            fontSize: 22,
            fontWeight: FontWeight.w900,
          ),
        ),
      );
    }

    return SizedBox(
      width: 70,
      height: 82,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            bottom: 1,
            child: Row(
              children: [
                Transform.rotate(
                  angle: 0.12,
                  child: Container(
                    width: 17,
                    height: 35,
                    decoration: BoxDecoration(
                      color: palette.ribbonLeft,
                      borderRadius: const BorderRadius.only(
                        bottomLeft: Radius.circular(4),
                        bottomRight: Radius.circular(4),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 5),
                Transform.rotate(
                  angle: -0.12,
                  child: Container(
                    width: 17,
                    height: 35,
                    decoration: BoxDecoration(
                      color: palette.ribbonRight,
                      borderRadius: const BorderRadius.only(
                        bottomLeft: Radius.circular(4),
                        bottomRight: Radius.circular(4),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            top: 0,
            child: Container(
              width: 60,
              height: 60,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: palette.medalGradient,
                ),
                border: Border.all(
                  color: palette.medalBorder,
                  width: 2.4,
                ),
                boxShadow: [
                  BoxShadow(
                    color: palette.shadow,
                    blurRadius: 9,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Text(
                '$rank',
                style: GoogleFonts.nunito(
                  color: _LeaderboardColors.navy,
                  fontSize: 24,
                  height: 1,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
          if (rank == 1)
            const Positioned(
              top: 0,
              child: Icon(
                Icons.workspace_premium_rounded,
                color: Color(0xFFFFE77B),
                size: 20,
              ),
            ),
        ],
      ),
    );
  }
}

class _AvatarBadge extends StatelessWidget {
  const _AvatarBadge({
    required this.entry,
    required this.palette,
  });

  final LeaderboardEntryModel entry;
  final _RankPalette palette;

  @override
  Widget build(BuildContext context) {
    final initial = entry.displayName.trim().isEmpty
        ? '?'
        : entry.displayName.trim()[0].toUpperCase();

    return Container(
      width: 70,
      height: 70,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: palette.medalGradient,
        ),
        boxShadow: [
          BoxShadow(
            color: palette.shadow,
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Container(
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF24A8F2),
              Color(0xFF0757BC),
            ],
          ),
        ),
        child: Text(
          initial,
          style: GoogleFonts.breeSerif(
            color: Colors.white,
            fontSize: 30,
            shadows: const [
              Shadow(
                color: Color(0x6600154A),
                blurRadius: 4,
                offset: Offset(0, 2),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _XpPill extends StatelessWidget {
  const _XpPill({
    required this.xp,
  });

  final int xp;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(
        minWidth: 88,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF1381E4),
            Color(0xFF0752B6),
            Color(0xFF05398A),
          ],
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: const Color(0xFFFFD95A),
          width: 1.8,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF023876).withValues(alpha: 0.24),
            blurRadius: 7,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          '$xp XP',
          style: GoogleFonts.nunito(
            color: const Color(0xFFFFE04B),
            fontSize: 18,
            height: 1,
            fontWeight: FontWeight.w900,
            shadows: const [
              Shadow(
                color: Color(0x66002567),
                blurRadius: 2,
                offset: Offset(0, 1),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryLine extends StatelessWidget {
  const _SummaryLine({
    required this.icon,
    required this.text,
    this.highlightFromColon = false,
  });

  final IconData icon;
  final String text;
  final bool highlightFromColon;

  @override
  Widget build(BuildContext context) {
    final colonIndex = text.indexOf(':');

    return Row(
      children: [
        Icon(
          icon,
          color: Colors.white,
          size: 24,
        ),
        const SizedBox(width: 9),
        Expanded(
          child: highlightFromColon && colonIndex >= 0
              ? Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: text.substring(0, colonIndex + 1),
                        style: GoogleFonts.nunito(
                          color: Colors.white,
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      TextSpan(
                        text: text.substring(colonIndex + 1),
                        style: GoogleFonts.nunito(
                          color: const Color(0xFFFFD840),
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                )
              : Text(
                  text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.nunito(
                    color: Colors.white,
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
        ),
      ],
    );
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton({
    required this.onTap,
  });

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          width: 56,
          height: 56,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFFFFF5D5),
                Color(0xFFFFE2A0),
              ],
            ),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: const Color(0xFFE8AF2B),
              width: 1.8,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF062B61).withValues(alpha: 0.20),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: const Icon(
            Icons.arrow_back_rounded,
            color: _LeaderboardColors.navy,
            size: 29,
          ),
        ),
      ),
    );
  }
}

class _GoldDiamond extends StatelessWidget {
  const _GoldDiamond({
    required this.size,
  });

  final double size;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: 0.785398,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: const Color(0xFFFFD348),
          border: Border.all(
            color: const Color(0xFFFFF1A5),
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x660071C0),
              blurRadius: 3,
            ),
          ],
        ),
      ),
    );
  }
}

class _LeaderboardLoading extends StatelessWidget {
  const _LeaderboardLoading();

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned.fill(
          child: Image(
            image: AssetImage(
              'assets/images/leaderboard/leaderboard_background.png',
            ),
            fit: BoxFit.cover,
          ),
        ),
        Center(
          child: Container(
            width: 74,
            height: 74,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.92),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: _LeaderboardColors.navy.withValues(alpha: 0.16),
                  blurRadius: 16,
                  offset: const Offset(0, 7),
                ),
              ],
            ),
            child: const CircularProgressIndicator(
              color: _LeaderboardColors.deepBlue,
            ),
          ),
        ),
      ],
    );
  }
}

class _LeaderboardError extends StatelessWidget {
  const _LeaderboardError({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned.fill(
          child: Image(
            image: AssetImage(
              'assets/images/leaderboard/leaderboard_background.png',
            ),
            fit: BoxFit.cover,
          ),
        ),
        Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.92),
                borderRadius: BorderRadius.circular(26),
                border: Border.all(
                  color: _LeaderboardColors.gold,
                  width: 1.5,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.cloud_off_rounded,
                    color: _LeaderboardColors.deepBlue,
                    size: 48,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.nunito(
                      color: _LeaderboardColors.navy,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: _LeaderboardColors.deepBlue,
                    ),
                    onPressed: onRetry,
                    icon: const Icon(Icons.refresh_rounded),
                    label: Text(
                      'Coba Lagi'.tr,
                      style: GoogleFonts.nunito(
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _RankPalette {
  const _RankPalette({
    required this.cardGradient,
    required this.border,
    required this.shadow,
    required this.medalGradient,
    required this.medalBorder,
    required this.ribbonLeft,
    required this.ribbonRight,
  });

  final List<Color> cardGradient;
  final Color border;
  final Color shadow;
  final List<Color> medalGradient;
  final Color medalBorder;
  final Color ribbonLeft;
  final Color ribbonRight;

  factory _RankPalette.forRank(
    int rank, {
    required bool isCurrentUser,
  }) {
    if (rank == 1) {
      return const _RankPalette(
        cardGradient: [
          Color(0xFFFFF8DE),
          Color(0xFFFFE8A9),
          Color(0xFFFFF7E8),
        ],
        border: Color(0xFFF0B82D),
        shadow: Color(0x3A9F6900),
        medalGradient: [
          Color(0xFFFFF0A5),
          Color(0xFFFFC52D),
          Color(0xFFFFA500),
        ],
        medalBorder: Color(0xFFFFE172),
        ribbonLeft: Color(0xFF0E75D4),
        ribbonRight: Color(0xFF0B4DB4),
      );
    }

    if (rank == 2) {
      return const _RankPalette(
        cardGradient: [
          Color(0xFFFFFFFF),
          Color(0xFFF3F5F9),
          Color(0xFFFFFAEE),
        ],
        border: Color(0xFFD8B46B),
        shadow: Color(0x24094A92),
        medalGradient: [
          Color(0xFFF8FAFF),
          Color(0xFFC7D0DF),
          Color(0xFFA8B4C6),
        ],
        medalBorder: Color(0xFFEEF4FF),
        ribbonLeft: Color(0xFF2764D7),
        ribbonRight: Color(0xFF1649A9),
      );
    }

    if (rank == 3) {
      return const _RankPalette(
        cardGradient: [
          Color(0xFFFFF9F3),
          Color(0xFFF7E5D4),
          Color(0xFFFFF8ED),
        ],
        border: Color(0xFFC88B51),
        shadow: Color(0x20904D1D),
        medalGradient: [
          Color(0xFFFFD1A5),
          Color(0xFFC77A38),
          Color(0xFFA85A25),
        ],
        medalBorder: Color(0xFFFFD8B7),
        ribbonLeft: Color(0xFF2C65CF),
        ribbonRight: Color(0xFF1348AA),
      );
    }

    if (isCurrentUser) {
      return const _RankPalette(
        cardGradient: [
          Color(0xFFFFF9DD),
          Color(0xFFFFF2C2),
          Color(0xFFFFFFFF),
        ],
        border: Color(0xFFE7B742),
        shadow: Color(0x22094A92),
        medalGradient: [
          Color(0xFFFFF2B4),
          Color(0xFFE6BC4A),
        ],
        medalBorder: Color(0xFFFFDF75),
        ribbonLeft: Color(0xFF3375D8),
        ribbonRight: Color(0xFF1E55B5),
      );
    }

    return const _RankPalette(
      cardGradient: [
        Color(0xFFFFFFFF),
        Color(0xFFF8FBFF),
      ],
      border: Color(0xFFB7C7E0),
      shadow: Color(0x1A0A3B73),
      medalGradient: [
        Color(0xFFEAF1FB),
        Color(0xFFC7D5E8),
      ],
      medalBorder: Color(0xFFFFFFFF),
      ribbonLeft: Color(0xFF4E77BE),
      ribbonRight: Color(0xFF315B9D),
    );
  }
}

abstract final class _LeaderboardColors {
  static const navy = Color(0xFF081D5B);
  static const deepBlue = Color(0xFF0759BD);
  static const gold = Color(0xFFEFB62A);
  static const goldDark = Color(0xFFB87900);
}
