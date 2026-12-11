import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../routes/app_routes.dart';

class SerawaiBottomNav extends StatelessWidget {
  const SerawaiBottomNav({
    super.key,
    required this.currentIndex,
  });

  final int currentIndex;

  static const Color _blue = Color(0xFF0889EF);
  static const Color _blueSoft = Color(0xFFEAF5FF);
  static const Color _inactive = Color(0xFF7A8498);
  static const Color _ink = Color(0xFF17213E);
  static const Color _border = Color(0xFFE8ECF3);

  void _open(int index) {
    if (index == currentIndex) {
      return;
    }

    switch (index) {
      case 0:
        Get.offAllNamed(Routes.home);
        break;

      case 1:
        Get.toNamed(Routes.budaya);
        break;

      case 2:
        Get.toNamed(Routes.leaderboard);
        break;

      case 3:
        Get.toNamed(Routes.profile);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        14,
        0,
        14,
        bottomInset > 0 ? 8 : 14,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(
            color: _border,
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF17213E).withValues(alpha: 0.12),
              blurRadius: 24,
              spreadRadius: 0,
              offset: const Offset(0, 8),
            ),
            BoxShadow(
              color: Colors.white.withValues(alpha: 0.90),
              blurRadius: 8,
              spreadRadius: -2,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: Material(
            color: Colors.white,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 8,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _FloatingNavItem(
                      icon: Icons.home_rounded,
                      label: 'Home',
                      selected: currentIndex == 0,
                      onTap: () => _open(0),
                    ),
                  ),
                  Expanded(
                    child: _FloatingNavItem(
                      icon: Icons.temple_buddhist_rounded,
                      label: 'Budaya',
                      selected: currentIndex == 1,
                      onTap: () => _open(1),
                    ),
                  ),
                  Expanded(
                    child: _FloatingNavItem(
                      icon: Icons.emoji_events_rounded,
                      label: 'Leaderboard',
                      selected: currentIndex == 2,
                      onTap: () => _open(2),
                    ),
                  ),
                  Expanded(
                    child: _FloatingNavItem(
                      icon: Icons.person_rounded,
                      label: 'Profil',
                      selected: currentIndex == 3,
                      onTap: () => _open(3),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FloatingNavItem extends StatelessWidget {
  const _FloatingNavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final foreground = selected
        ? SerawaiBottomNav._blue
        : SerawaiBottomNav._inactive;

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            constraints: const BoxConstraints(
              minHeight: 58,
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: 4,
              vertical: 5,
            ),
            decoration: BoxDecoration(
              color: selected
                  ? SerawaiBottomNav._blueSoft
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  width: selected ? 38 : 32,
                  height: 30,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: selected
                        ? Colors.white
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(13),
                    boxShadow: selected
                        ? [
                            BoxShadow(
                              color: SerawaiBottomNav._blue
                                  .withValues(alpha: 0.12),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ]
                        : const [],
                  ),
                  child: Icon(
                    icon,
                    color: foreground,
                    size: selected ? 23 : 22,
                  ),
                ),
                const SizedBox(height: 3),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    maxLines: 1,
                    style: GoogleFonts.poppins(
                      color: selected
                          ? SerawaiBottomNav._ink
                          : SerawaiBottomNav._inactive,
                      fontSize: 9.8,
                      height: 1.15,
                      fontWeight: selected
                          ? FontWeight.w700
                          : FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
