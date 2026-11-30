import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/serawai_theme.dart';

class SerawaiPageScaffold extends StatelessWidget {
  const SerawaiPageScaffold({
    super.key,
    required this.title,
    required this.child,
    this.onBack,
    this.actions = const [],
    this.backgroundAsset =
        'assets/images/leaderboard/leaderboard_background.png',
    this.showHeader = true,
  });

  final String title;
  final Widget child;
  final VoidCallback? onBack;
  final List<Widget> actions;
  final String backgroundAsset;
  final bool showHeader;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SerawaiColors.sky,
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              backgroundAsset,
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
              errorBuilder: (context, error, stackTrace) {
                return const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0xFF0C71D6),
                        Color(0xFFEAF7FF),
                        Color(0xFFD7EFFF),
                      ],
                      stops: [0, 0.28, 1],
                    ),
                  ),
                );
              },
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.white.withValues(alpha: 0.02),
                    Colors.white.withValues(alpha: 0.06),
                    Colors.white.withValues(alpha: 0.12),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                if (showHeader)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
                    child: SerawaiPageHeader(
                      title: title,
                      onBack: onBack,
                      actions: actions,
                    ),
                  ),
                Expanded(child: child),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class SerawaiPageHeader extends StatelessWidget {
  const SerawaiPageHeader({
    super.key,
    required this.title,
    this.onBack,
    this.actions = const [],
  });

  final String title;
  final VoidCallback? onBack;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (onBack != null) ...[
          SerawaiBackButton(onTap: onBack!),
          const SizedBox(width: 12),
        ],
        Expanded(
          child: Container(
            height: 60,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFF1275DA),
                  Color(0xFF0756B9),
                  Color(0xFF073E92),
                ],
              ),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: SerawaiColors.gold, width: 2),
              boxShadow: [
                BoxShadow(
                  color: SerawaiColors.navy.withValues(alpha: 0.22),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                const Positioned(left: 2, child: _MiniOrnament()),
                const Positioned(right: 2, child: _MiniOrnament()),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      title,
                      maxLines: 1,
                      style: GoogleFonts.breeSerif(
                        color: Colors.white,
                        fontSize: 27,
                        height: 1,
                        shadows: const [
                          Shadow(
                            color: Color(0x7700205A),
                            blurRadius: 4,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (actions.isNotEmpty) ...[const SizedBox(width: 8), ...actions],
      ],
    );
  }
}

class SerawaiBackButton extends StatelessWidget {
  const SerawaiBackButton({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          width: 54,
          height: 54,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFFFF6D9), Color(0xFFFFE4A5)],
            ),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: SerawaiColors.gold, width: 1.6),
            boxShadow: [
              BoxShadow(
                color: SerawaiColors.navy.withValues(alpha: 0.16),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: const Icon(
            Icons.arrow_back_rounded,
            color: SerawaiColors.navy,
            size: 28,
          ),
        ),
      ),
    );
  }
}

class _MiniOrnament extends StatelessWidget {
  const _MiniOrnament();

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: 0.785398,
      child: Container(
        width: 14,
        height: 14,
        decoration: BoxDecoration(
          color: SerawaiColors.gold,
          border: Border.all(color: const Color(0xFFFFF1A8)),
        ),
      ),
    );
  }
}
