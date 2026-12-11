import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../localization/language_controller.dart';
import '../../../routes/app_routes.dart';
import '../../../widgets/serawai_bottom_nav.dart';
import '../controllers/home_controller.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _HomeColors.background,
      extendBody: true,
      bottomNavigationBar: const SerawaiBottomNav(currentIndex: 0),
      body: SafeArea(
        child: RefreshIndicator(
          color: _HomeColors.blue,
          onRefresh: controller.loadGamification,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final inset = constraints.maxWidth < 380 ? 14.0 : 20.0;
              return SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                padding: EdgeInsets.fromLTRB(inset, 14, inset, 118),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildHeader(),
                        const SizedBox(height: 22),
                        _buildGreeting(),
                        const SizedBox(height: 16),
                        _buildLearningBanner(),
                        const SizedBox(height: 24),
                        _buildGamification(),
                        const SizedBox(height: 24),
                        _buildMenu(),
                        const SizedBox(height: 16),
                        _buildHistory(),
                        const SizedBox(height: 24),
                        _buildFooter(),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          width: 50,
          height: 50,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFE8E1FF), Color(0xFFC4B4FF)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(18),
          ),
          child: const CustomPaint(painter: _LearnerPainter(avatar: true)),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(controller.nama,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: _type(16, weight: FontWeight.w700)),
              const SizedBox(height: 2),
              Text('Pantun Serawai',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _type(11, color: _HomeColors.muted)),
            ],
          ),
        ),
        const SizedBox(width: 6),
        const _HomeLanguageSwitcher(),
        const SizedBox(width: 6),
        Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          child: IconButton(
            onPressed: controller.logout,
            tooltip: 'Keluar'.tr,
            icon: const Icon(Icons.logout_rounded, size: 22),
            color: _HomeColors.ink,
          ),
        ),
      ],
    );
  }

  Widget _buildGreeting() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Hai, @name'.trParams({'name': controller.nama}),
            style: _type(27, weight: FontWeight.w700, height: 1.15)),
        const SizedBox(height: 4),
        Text('Siap belajagh hari ni?'.tr,
            style: _type(14, color: _HomeColors.muted)),
      ],
    );
  }

  Widget _buildLearningBanner() {
    return _GradientSurface(
      colors: const [Color(0xFF087FEF), Color(0xFF00BDEB)],
      onTap: controller.openLearning,
      child: Stack(
        children: [
          const Positioned.fill(
            child: IgnorePointer(child: CustomPaint(painter: _SparklePainter())),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 17, 8, 17),
            child: Row(
              children: [
                Expanded(
                  flex: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Belajagh Pantun\nSerawai'.tr,
                          style: _type(23,
                              color: Colors.white,
                              weight: FontWeight.w700,
                              height: 1.08)),
                      const SizedBox(height: 7),
                      Text(
                        'Melajaghi Baso Serawai Bengkulu Selatan liwat pantun carau mudah ngan bertahap.'.tr,
                        style: _type(12, color: Colors.white, height: 1.3),
                      ),
                      const SizedBox(height: 13),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFDB42),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.play_circle_fill_rounded,
                                color: _HomeColors.ink, size: 20),
                            const SizedBox(width: 5),
                            Flexible(
                              child: Text('Mulai Belajagh'.tr,
                                  style: _type(12, weight: FontWeight.w700)),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 5),
                const Expanded(
                  flex: 2,
                  child: AspectRatio(
                    aspectRatio: 0.84,
                    child: CustomPaint(painter: _LearnerPainter()),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGamification() {
    return Obx(() {
      final data = controller.gamification.value;
      final loading = controller.isLoadingGamification.value;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _SectionTitle(
            icon: Icons.emoji_events_rounded,
            iconColor: const Color(0xFFE5A400),
            title: 'Poin Belajar'.tr,
          ),
          const SizedBox(height: 12),
          if (loading && data == null)
            const SizedBox(
              height: 112,
              child: Center(child: CircularProgressIndicator(color: _HomeColors.blue)),
            )
          else if (data == null)
            _WhiteAction(
              icon: Icons.refresh_rounded,
              accent: _HomeColors.blue,
              title: 'Gagal memuat data gamifikasi. Ketuk untuk mencoba lagi.'.tr,
              onTap: controller.loadGamification,
            )
          else ...[
            // Only real values supplied by the existing HomeController.
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _StatTile(
                    icon: Icons.workspace_premium_rounded,
                    accent: const Color(0xFF29983C),
                    background: const Color(0xFFE1F5E5),
                    value: '${data.totalXp}',
                    label: 'Total XP'.tr,
                    onTap: controller.openLeaderboard,
                  ),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: _StatTile(
                    icon: Icons.local_fire_department_rounded,
                    accent: const Color(0xFFD97808),
                    background: const Color(0xFFFFF0D6),
                    value: '${data.currentStreak}',
                    label: 'Streak Hari'.tr,
                    onTap: controller.openLeaderboard,
                  ),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: _StatTile(
                    icon: Icons.leaderboard_rounded,
                    accent: const Color(0xFF7650E9),
                    background: const Color(0xFFECE7FF),
                    value: data.weeklyRank > 0 ? '#${data.weeklyRank}' : '—',
                    label: 'Mingguan'.tr,
                    onTap: controller.openLeaderboard,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            _WhiteAction(
              icon: Icons.emoji_events_rounded,
              accent: const Color(0xFFC88700),
              title: 'Ketuk untuk melihat papan peringkat'.tr,
              onTap: controller.openLeaderboard,
            ),
          ],
        ],
      );
    });
  }

  Widget _buildMenu() {
    final culture = _LessonCard(
      icon: Icons.library_music_rounded,
      secondaryIcon: Icons.music_note_rounded,
      colors: const [Color(0xFF9276FF), Color(0xFF6B38E9)],
      title: 'Jelajah Budaya Serawai'.tr,
      subtitle: 'Kenali pantun, bedendang, tari, dan warisan budaya.'.tr,
      onTap: controller.openCulture,
    );
    final video = _LessonCard(
      icon: Icons.video_library_rounded,
      secondaryIcon: Icons.play_arrow_rounded,
      colors: const [Color(0xFFFFCE52), Color(0xFFEA8208)],
      title: 'Video Budaya'.tr,
      subtitle: 'Baca penjelasan dan tonton video budaya di aplikasi.'.tr,
      onTap: controller.openCulture,
      darkText: true,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionTitle(
          icon: Icons.auto_stories_rounded,
          iconColor: _HomeColors.blue,
          title: 'Menu Belajar'.tr,
        ),
        const SizedBox(height: 12),
        LayoutBuilder(builder: (context, constraints) {
          final scaled = MediaQuery.textScalerOf(context).scale(16);
          // Stack the cards on narrow screens or with larger accessibility text.
          if (constraints.maxWidth < 310 || scaled > 20) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [culture, const SizedBox(height: 12), video],
            );
          }
          // The cards measure their own content instead of receiving a tight
          // intrinsic height. Long translations can grow vertically.
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: culture),
              const SizedBox(width: 12),
              Expanded(child: video),
            ],
          );
        }),
      ],
    );
  }

  Widget _buildHistory() => _WhiteAction(
        icon: Icons.history_rounded,
        accent: _HomeColors.purple,
        title: 'Riwayat Belajagh'.tr,
        subtitle: 'Liat hasil ngas serag as latihan yang udah dikajaghi.'.tr,
        onTap: () => Get.toNamed(Routes.riwayat),
      );

  Widget _buildFooter() {
    return Column(
      children: [
        const Icon(Icons.favorite_rounded, color: _HomeColors.purple, size: 20),
        const SizedBox(height: 5),
        Text('Baso daerah, warisan kitau.'.tr,
            textAlign: TextAlign.center,
            style: _type(14, weight: FontWeight.w700)),
        Text('Pantun Serawai • Bengkulu Selatan'.tr,
            textAlign: TextAlign.center,
            style: _type(11, color: _HomeColors.muted)),
      ],
    );
  }
}

TextStyle _type(double size, {
  Color color = _HomeColors.ink,
  FontWeight weight = FontWeight.w500,
  double height = 1.3,
}) => GoogleFonts.poppins(
      fontSize: size, color: color, fontWeight: weight, height: height,
    );

class _HomeColors {
  static const background = Color(0xFFFFFFFF);
  static const ink = Color(0xFF17213E);
  static const muted = Color(0xFF626D83);
  static const blue = Color(0xFF0889EF);
  static const purple = Color(0xFF7650E9);
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.icon, required this.iconColor, required this.title});
  final IconData icon;
  final Color iconColor;
  final String title;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Icon(icon, color: iconColor, size: 25),
          const SizedBox(width: 8),
          Expanded(child: Text(title, style: _type(20, weight: FontWeight.w700))),
        ],
      );
}

class _GradientSurface extends StatelessWidget {
  const _GradientSurface({required this.colors, required this.onTap, required this.child});
  final List<Color> colors;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(25);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [BoxShadow(
          color: colors.last.withValues(alpha: 0.20),
          blurRadius: 16, offset: const Offset(0, 7),
        )],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: radius,
            gradient: LinearGradient(colors: colors,
                begin: Alignment.topLeft, end: Alignment.bottomRight),
          ),
          child: InkWell(onTap: onTap, borderRadius: radius, child: child),
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.icon, required this.accent, required this.background,
    required this.value, required this.label, required this.onTap});
  final IconData icon;
  final Color accent, background;
  final String value, label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: background,
        borderRadius: BorderRadius.circular(21),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(6, 13, 6, 12),
            child: Column(
              children: [
                Icon(icon, size: 29, color: accent),
                const SizedBox(height: 7),
                SizedBox(
                  width: double.infinity,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(value, style: _type(27, weight: FontWeight.w700)),
                  ),
                ),
                const SizedBox(height: 4),
                Text(label, textAlign: TextAlign.center,
                    style: _type(12, color: _HomeColors.ink)),
              ],
            ),
          ),
        ),
      );
}

class _LessonCard extends StatelessWidget {
  const _LessonCard({required this.icon, required this.secondaryIcon, required this.colors,
    required this.title, required this.subtitle, required this.onTap, this.darkText = false});
  final IconData icon, secondaryIcon;
  final List<Color> colors;
  final String title, subtitle;
  final VoidCallback onTap;
  final bool darkText;

  @override
  Widget build(BuildContext context) {
    final foreground = darkText ? const Color(0xFF422100) : Colors.white;
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 175;
        final padding = compact ? 12.0 : 14.0;
        final illustrationSize = compact ? 58.0 : 68.0;

        return _GradientSurface(
          colors: colors,
          onTap: onTap,
          child: Stack(
            children: [
              const Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(painter: _SparklePainter()),
                ),
              ),
              // Minimum height only: there is no maximum or fixed card height.
              ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 258),
                child: Padding(
                  padding: EdgeInsets.all(padding),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            height: illustrationSize + 8,
                            width: double.infinity,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                Container(
                                  width: illustrationSize,
                                  height: illustrationSize,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        Colors.white.withValues(alpha: .43),
                                        Colors.white.withValues(alpha: .14),
                                      ],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.white.withValues(alpha: .35),
                                    ),
                                  ),
                                ),
                                Transform.rotate(
                                  angle: -.13,
                                  child: Icon(icon,
                                    size: compact ? 38 : 46,
                                    color: foreground,
                                  ),
                                ),
                                Positioned(
                                  right: 2,
                                  top: 3,
                                  child: Icon(secondaryIcon,
                                    size: 19,
                                    color: foreground.withValues(alpha: .8),
                                  ),
                                ),
                                Positioned(
                                  left: 1,
                                  bottom: 8,
                                  child: Icon(Icons.auto_awesome_rounded,
                                    size: 17,
                                    color: foreground.withValues(alpha: .8),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            title,
                            softWrap: true,
                            style: _type(compact ? 14 : 16,
                              color: foreground,
                              weight: FontWeight.w700,
                              height: 1.25,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            subtitle,
                            softWrap: true,
                            style: _type(11.5,
                              color: foreground,
                              weight: FontWeight.w500,
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.arrow_forward_rounded,
                            color: darkText
                                ? const Color(0xFFB55B00)
                                : _HomeColors.purple,
                            size: 20,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _WhiteAction extends StatelessWidget {
  const _WhiteAction({required this.icon, required this.accent, required this.title,
    required this.onTap, this.subtitle});
  final IconData icon;
  final Color accent;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Container(
                  width: 48, height: 48,
                  decoration: BoxDecoration(color: accent.withValues(alpha: .12),
                      borderRadius: BorderRadius.circular(15)),
                  child: Icon(icon, color: accent, size: 27),
                ),
                const SizedBox(width: 11),
                Expanded(child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: _type(14, weight: FontWeight.w700)),
                    if (subtitle != null) ...[
                      const SizedBox(height: 4),
                      Text(subtitle!, style: _type(12, color: _HomeColors.muted)),
                    ],
                  ],
                )),
                const SizedBox(width: 6),
                const Icon(Icons.chevron_right_rounded, color: _HomeColors.ink),
              ],
            ),
          ),
        ),
      );
}

class _HomeLanguageSwitcher extends StatelessWidget {
  const _HomeLanguageSwitcher();

  @override
  Widget build(BuildContext context) {
    final language = Get.find<LanguageController>();
    return Obx(() {
      final selected = language.languageCode.value;
      return Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(3),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _LanguageChoice(label: 'ID', active: selected == 'id',
                  onTap: () => language.changeLanguage('id')),
              _LanguageChoice(label: 'SRW', active: selected == 'srw',
                  onTap: () => language.changeLanguage('srw')),
            ],
          ),
        ),
      );
    });
  }
}

class _LanguageChoice extends StatelessWidget {
  const _LanguageChoice({required this.label, required this.active, required this.onTap});
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(13),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          constraints: const BoxConstraints(minWidth: 34, minHeight: 40),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 6),
          decoration: BoxDecoration(color: active ? _HomeColors.blue : Colors.transparent,
              borderRadius: BorderRadius.circular(13)),
          child: Text(label, style: _type(11, color: active ? Colors.white : _HomeColors.muted,
              weight: FontWeight.w700)),
        ),
      );
}

// Native vector decoration: no external image file is needed.
class _SparklePainter extends CustomPainter {
  const _SparklePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withValues(alpha: .11);
    canvas.drawCircle(Offset(size.width * .94, size.height * .10), 46, paint);
    canvas.drawCircle(Offset(size.width * .83, size.height * .92), 35, paint);
    for (final point in [const Offset(.79, .20), const Offset(.95, .60), const Offset(.12, .76)]) {
      final x = point.dx * size.width, y = point.dy * size.height;
      final path = Path()..moveTo(x, y - 8)..quadraticBezierTo(x + 2, y - 2, x + 8, y)
        ..quadraticBezierTo(x + 2, y + 2, x, y + 8)
        ..quadraticBezierTo(x - 2, y + 2, x - 8, y)
        ..quadraticBezierTo(x - 2, y - 2, x, y - 8)..close();
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _SparklePainter oldDelegate) => false;
}

// A small cartoon learner drawn with Flutter Canvas; shared by the header and hero.
class _LearnerPainter extends CustomPainter {
  const _LearnerPainter({this.avatar = false});
  final bool avatar;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    final scale = avatar
        ? size.width / 105
        : (size.width / 160).clamp(0.0, size.height / 190).toDouble();
    if (avatar) {
      canvas.translate(-28 * scale, -23 * scale);
    } else {
      canvas.translate((size.width - 160 * scale) / 2, (size.height - 190 * scale) / 2);
    }
    canvas.scale(scale);
    final p = Paint()..isAntiAlias = true;
    void oval(double l, double t, double w, double h, Color c) {
      canvas.drawOval(Rect.fromLTWH(l, t, w, h), p..color = c..style = PaintingStyle.fill);
    }
    void shape(Path path, Color c) => canvas.drawPath(path, p..color = c..style = PaintingStyle.fill);
    void line(Path path, Color c, double width) => canvas.drawPath(path, p..color = c
      ..style = PaintingStyle.stroke..strokeWidth = width..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round);
    const hair = Color(0xFF553025), skin = Color(0xFFFFC69B), skinShadow = Color(0xFFECA77A);
    oval(14, 23, 132, 145, const Color(0x227FFFFF));
    oval(26, 162, 111, 15, const Color(0x280B3C88));
    // Hoodie and shoulders.
    shape(Path()..moveTo(49, 111)..quadraticBezierTo(22, 118, 21, 157)
      ..lineTo(28, 176)..lineTo(132, 176)..lineTo(137, 153)
      ..quadraticBezierTo(130, 119, 108, 111)..close(), const Color(0xFF1647BA));
    oval(60, 99, 40, 34, skinShadow);
    shape(Path()..moveTo(53, 118)..lineTo(80, 138)..lineTo(108, 118)
      ..lineTo(101, 140)..lineTo(80, 151)..lineTo(60, 140)..close(), const Color(0xFF4385F5));
    // Ears, face and sculpted hair silhouette.
    oval(29, 63, 23, 29, skinShadow);
    oval(108, 63, 23, 29, skinShadow);
    oval(38, 32, 84, 88, skin);
    oval(49, 49, 63, 62, const Color(0xFFFFD6B0));
    shape(Path()..moveTo(38, 77)..quadraticBezierTo(23, 42, 45, 26)
      ..quadraticBezierTo(42, 16, 38, 15)..quadraticBezierTo(59, 11, 66, 23)
      ..quadraticBezierTo(75, 7, 86, 9)..quadraticBezierTo(82, 18, 94, 23)
      ..quadraticBezierTo(125, 24, 126, 53)..lineTo(119, 76)
      ..quadraticBezierTo(109, 58, 108, 46)..quadraticBezierTo(86, 67, 66, 52)
      ..quadraticBezierTo(53, 68, 43, 65)..close(), hair);
    shape(Path()..moveTo(47, 31)..quadraticBezierTo(72, 15, 104, 32)
      ..quadraticBezierTo(82, 24, 60, 40)..close(), const Color(0xFF946044));
    // Headphones and joyful expression.
    line(Path()..moveTo(30, 70)..quadraticBezierTo(26, 18, 80, 18)
      ..quadraticBezierTo(136, 19, 130, 70), const Color(0xFFE7F9FF), 7);
    oval(23, 61, 20, 35, const Color(0xFF175ACD));
    oval(25, 66, 10, 24, const Color(0xFF65D9FF));
    oval(117, 61, 20, 35, const Color(0xFF175ACD));
    oval(127, 66, 8, 24, const Color(0xFF65D9FF));
    line(Path()..moveTo(54, 77)..quadraticBezierTo(62, 69, 70, 77), hair, 3.5);
    line(Path()..moveTo(91, 77)..quadraticBezierTo(99, 69, 107, 77), hair, 3.5);
    oval(50, 85, 13, 7, const Color(0xFFFF9F91));
    oval(98, 85, 13, 7, const Color(0xFFFF9F91));
    shape(Path()..moveTo(66, 91)..quadraticBezierTo(80, 96, 94, 91)
      ..quadraticBezierTo(90, 111, 80, 111)..quadraticBezierTo(69, 111, 66, 91)..close(),
      const Color(0xFF70332E));
    oval(74, 101, 13, 8, const Color(0xFFF58B86));
    // Open book in front of the learner.
    shape(Path()..moveTo(23, 141)..quadraticBezierTo(50, 132, 80, 150)
      ..quadraticBezierTo(110, 132, 137, 141)..lineTo(132, 174)
      ..quadraticBezierTo(103, 168, 80, 182)..quadraticBezierTo(53, 168, 28, 174)..close(),
      const Color(0xFFFFB723));
    shape(Path()..moveTo(27, 137)..quadraticBezierTo(56, 132, 80, 148)
      ..quadraticBezierTo(104, 132, 133, 137)..lineTo(129, 169)
      ..quadraticBezierTo(103, 164, 80, 177)..quadraticBezierTo(56, 164, 31, 169)..close(),
      const Color(0xFFFFFAE9));
    line(Path()..moveTo(80, 149)..lineTo(80, 175), const Color(0xFFE5CFA3), 2);
    for (var i = 0; i < 3; i++) {
      final y = 145.0 + i * 6;
      line(Path()..moveTo(38, y)..quadraticBezierTo(55, y, 70, y + 6), const Color(0xFFD8C7AB), 1.7);
      line(Path()..moveTo(90, y + 6)..quadraticBezierTo(105, y, 122, y), const Color(0xFFD8C7AB), 1.7);
    }
    oval(17, 149, 23, 23, skin);
    oval(121, 149, 23, 23, skin);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _LearnerPainter oldDelegate) => oldDelegate.avatar != avatar;
}
