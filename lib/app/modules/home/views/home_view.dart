import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../localization/language_controller.dart';
import '../../../routes/app_routes.dart';
import '../controllers/home_controller.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  static const String _backgroundAsset =
      'assets/images/home/home_background.png';
  static const String _bannerAsset =
      'assets/images/home/home_learning_banner.png';
  static const String _logoAsset =
      'assets/images/home/serawai_learning_logo.png';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFDEF2FF),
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
                    Colors.white.withValues(alpha: 0.02),
                    Colors.white.withValues(alpha: 0.10),
                    Colors.white.withValues(alpha: 0.30),
                  ],
                  stops: const [0.0, 0.45, 1.0],
                ),
              ),
            ),
          ),
          SafeArea(
            child: RefreshIndicator(
              color: _HomeColors.deepBlue,
              onRefresh: controller.loadGamification,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final horizontalPadding = constraints.maxWidth < 380
                      ? 14.0
                      : 18.0;

                  return SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(
                      parent: BouncingScrollPhysics(),
                    ),
                    padding: EdgeInsets.fromLTRB(
                      horizontalPadding,
                      10,
                      horizontalPadding,
                      26,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 560),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _buildHeader(),
                            const SizedBox(height: 18),
                            _buildGreeting(),
                            const SizedBox(height: 18),
                            _buildGamificationCard(),
                            const SizedBox(height: 18),
                            _buildLearningBanner(),
                            const SizedBox(height: 16),
                            _buildCultureCard(),
                            const SizedBox(height: 12),
                            _buildCultureVideoCard(),
                            const SizedBox(height: 12),
                            _buildHistoryCard(),
                            const SizedBox(height: 24),
                            _buildFooter(),
                            const SizedBox(height: 16),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 86,
          height: 66,
          padding: const EdgeInsets.all(3),
          child: Image.asset(
            _logoAsset,
            fit: BoxFit.contain,
          ),
        ),
        Container(
          width: 2,
          height: 52,
          margin: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color: _HomeColors.gold,
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Pantun Serawai',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.nunito(
                  color: _HomeColors.navy,
                  fontSize: 17,
                  height: 1.0,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Bengkulu Selatan'.tr,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.nunito(
                  color: _HomeColors.navy,
                  fontSize: 12.5,
                  height: 1.0,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 5),
              Container(
                width: 70,
                height: 4,
                decoration: BoxDecoration(
                  color: _HomeColors.gold,
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 6),
        const _HomeLanguageSwitcher(),
        const SizedBox(width: 7),
        _SquareIconButton(
          icon: Icons.logout_rounded,
          onTap: controller.logout,
        ),
      ],
    );
  }

  Widget _buildGreeting() {
    return Padding(
      padding: const EdgeInsets.only(left: 4, right: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Hai, @name'.trParams({'name': controller.nama}),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.breeSerif(
              color: _HomeColors.navy,
              fontSize: 34,
              height: 1.0,
              letterSpacing: -0.4,
              shadows: const [
                Shadow(
                  color: Color(0x22004B9B),
                  blurRadius: 4,
                  offset: Offset(0, 2),
                ),
              ],
            ),
          ),
          const SizedBox(height: 7),
          Text(
            'Siap belajagh hari ni?'.tr,
            style: GoogleFonts.nunito(
              color: _HomeColors.navy,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Container(
            width: 112,
            height: 4,
            decoration: BoxDecoration(
              color: _HomeColors.gold,
              borderRadius: BorderRadius.circular(50),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGamificationCard() {
    return Obx(() {
      final data = controller.gamification.value;
      final loading = controller.isLoadingGamification.value;

      return Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(28),
        child: InkWell(
          onTap: data == null
              ? controller.loadGamification
              : controller.openLeaderboard,
          borderRadius: BorderRadius.circular(28),
          child: Container(
            padding: const EdgeInsets.fromLTRB(14, 13, 14, 15),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  const Color(0xFFFFFBF1).withValues(alpha: 0.98),
                  const Color(0xFFFFF7EB).withValues(alpha: 0.97),
                  const Color(0xFFFFE9D0).withValues(alpha: 0.96),
                ],
              ),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(
                color: _HomeColors.gold,
                width: 1.8,
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF604218).withValues(alpha: 0.16),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: loading && data == null
                ? const SizedBox(
                    height: 160,
                    child: Center(
                      child: CircularProgressIndicator(
                        color: _HomeColors.deepBlue,
                      ),
                    ),
                  )
                : data == null
                    ? _buildGamificationError()
                    : Column(
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 54,
                                height: 54,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      Color(0xFFFFF3BF),
                                      Color(0xFFFFC93D),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(17),
                                  border: Border.all(
                                    color: const Color(0xFFE3A51E),
                                  ),
                                ),
                                child: const Icon(
                                  Icons.emoji_events_rounded,
                                  color: Color(0xFF9C6500),
                                  size: 31,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Poin Belajar'.tr,
                                      style: GoogleFonts.nunito(
                                        color: _HomeColors.navy,
                                        fontSize: 22,
                                        height: 1.0,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    Text(
                                      'Ketuk untuk melihat papan peringkat'.tr,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.nunito(
                                        color: _HomeColors.navy
                                            .withValues(alpha: 0.78),
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(
                                Icons.chevron_right_rounded,
                                color: _HomeColors.navy,
                                size: 30,
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              Expanded(
                                child: _GamificationStat(
                                  icon: Icons.workspace_premium_rounded,
                                  iconColor: const Color(0xFFE3A311),
                                  value: '${data.totalXp}',
                                  label: 'Total XP'.tr,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: _GamificationStat(
                                  icon: Icons.local_fire_department_rounded,
                                  iconColor: const Color(0xFFFF651C),
                                  value: '${data.currentStreak}',
                                  label: 'Streak Hari'.tr,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: _GamificationStat(
                                  icon: Icons.leaderboard_rounded,
                                  iconColor: const Color(0xFFED9D00),
                                  value: data.weeklyRank > 0
                                      ? '#${data.weeklyRank}'
                                      : '—',
                                  label: 'Mingguan'.tr,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
          ),
        ),
      );
    });
  }

  Widget _buildGamificationError() {
    return SizedBox(
      height: 150,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.refresh_rounded,
              color: _HomeColors.deepBlue,
              size: 34,
            ),
            const SizedBox(height: 7),
            Text(
              'Gagal memuat data gamifikasi. Ketuk untuk mencoba lagi.'.tr,
              textAlign: TextAlign.center,
              style: GoogleFonts.nunito(
                color: _HomeColors.navy,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLearningBanner() {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(28),
      child: InkWell(
        onTap: controller.openLearning,
        borderRadius: BorderRadius.circular(28),
        child: AspectRatio(
          aspectRatio: 1546 / 980,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final bannerWidth = constraints.maxWidth;
                final bannerHeight = constraints.maxHeight;

                final isVeryCompact =
                    bannerWidth < 340 || bannerHeight < 195;
                final isCompact =
                    bannerWidth < 390 || bannerHeight < 225;

                final titleFontSize = isVeryCompact
                    ? 20.0
                    : isCompact
                        ? 23.0
                        : 29.0;

                final descriptionFontSize = isVeryCompact
                    ? 9.8
                    : isCompact
                        ? 10.7
                        : 12.2;

                final buttonHeight = isVeryCompact
                    ? 34.0
                    : isCompact
                        ? 37.0
                        : 42.0;

                final horizontalInset = isVeryCompact
                    ? 12.0
                    : isCompact
                        ? 15.0
                        : 20.0;

                final verticalInset = isVeryCompact
                    ? 10.0
                    : isCompact
                        ? 12.0
                        : 17.0;

                final contentWidth = bannerWidth *
                    (isVeryCompact
                        ? 0.48
                        : isCompact
                            ? 0.47
                            : 0.46);

                return Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(
                      _bannerAsset,
                      fit: BoxFit.cover,
                      alignment: Alignment.center,
                    ),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                          colors: [
                            Color(0xD90A3E94),
                            Color(0x9A0A4FA6),
                            Color(0x250A4FA6),
                            Color(0x00000000),
                          ],
                          stops: [0.0, 0.34, 0.58, 0.78],
                        ),
                      ),
                    ),
                    Positioned(
                      left: horizontalInset,
                      top: verticalInset,
                      bottom: verticalInset,
                      child: SizedBox(
                        width: contentWidth,
                        child: Align(
                          alignment: Alignment.bottomLeft,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.bottomLeft,
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                maxWidth: contentWidth,
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Belajagh Pantun\nSerawai'.tr,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.breeSerif(
                                      color: Colors.white,
                                      fontSize: titleFontSize,
                                      height: 0.95,
                                      letterSpacing: -0.35,
                                      shadows: const [
                                        Shadow(
                                          color: Color(0x77000000),
                                          blurRadius: 5,
                                          offset: Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                  ),
                                  SizedBox(
                                    height: isVeryCompact
                                        ? 5
                                        : isCompact
                                            ? 7
                                            : 9,
                                  ),
                                  Text(
                                    'Melajaghi Baso Serawai Bengkulu Selatan liwat pantun carau mudah ngan bertahap.'
                                        .tr,
                                    maxLines: isVeryCompact ? 2 : 3,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.nunito(
                                      color: Colors.white,
                                      fontSize: descriptionFontSize,
                                      height: 1.18,
                                      fontWeight: FontWeight.w700,
                                      shadows: const [
                                        Shadow(
                                          color: Color(0x55000000),
                                          blurRadius: 3,
                                          offset: Offset(0, 1),
                                        ),
                                      ],
                                    ),
                                  ),
                                  SizedBox(
                                    height: isVeryCompact
                                        ? 7
                                        : isCompact
                                            ? 9
                                            : 11,
                                  ),
                                  _buildLearningBannerButton(
                                    height: buttonHeight,
                                    compact: isCompact,
                                    veryCompact: isVeryCompact,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLearningBannerButton({
    required double height,
    required bool compact,
    required bool veryCompact,
  }) {
    return Container(
      height: height,
      constraints: BoxConstraints(
        minWidth: veryCompact ? 118 : 132,
        maxWidth: compact ? 168 : 190,
      ),
      padding: EdgeInsets.symmetric(
        horizontal: veryCompact
            ? 9
            : compact
                ? 11
                : 14,
      ),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFFFF1A6),
            Color(0xFFFFD34E),
            Color(0xFFFFBE2D),
          ],
        ),
        borderRadius: BorderRadius.circular(
          veryCompact ? 14 : 18,
        ),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.92),
          width: 1.1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.play_arrow_rounded,
            color: _HomeColors.navy,
            size: veryCompact
                ? 19
                : compact
                    ? 21
                    : 24,
          ),
          SizedBox(width: veryCompact ? 2 : 4),
          Flexible(
            child: Text(
              'Mulai Belajagh'.tr,
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.nunito(
                color: _HomeColors.navy,
                fontSize: veryCompact
                    ? 11.2
                    : compact
                        ? 12.3
                        : 13.8,
                height: 1,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCultureCard() {
    return _ActionCard(
      onTap: controller.openCulture,
      leading: const _ActionIcon(
        icon: Icons.library_music_rounded,
        foreground: Color(0xFF976900),
        background: Color(0xFFFFEDBA),
      ),
      title: 'Jelajah Budaya Serawai'.tr,
      subtitle: 'Kenali pantun, bedendang, tari, dan warisan budaya.'.tr,
      borderColor: _HomeColors.gold,
      trailing: const Icon(
        Icons.chevron_right_rounded,
        color: _HomeColors.navy,
        size: 30,
      ),
    );
  }

  Widget _buildCultureVideoCard() {
    return _ActionCard(
      onTap: controller.openCulture,
      leading: const _ActionIcon(
        icon: Icons.video_camera_back_rounded,
        foreground: Color(0xFF6041D4),
        background: Color(0xFFE8E2FF),
      ),
      title: 'Baca penjelasan dan tonton video budaya di aplikasi.'.tr,
      titleOnly: true,
      borderColor: const Color(0xFF8E7AE7),
      trailing: Container(
        width: 44,
        height: 44,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF856FF1),
              Color(0xFF5C42CE),
            ],
          ),
        ),
        child: const Icon(
          Icons.play_arrow_rounded,
          color: Colors.white,
          size: 28,
        ),
      ),
    );
  }

  Widget _buildHistoryCard() {
    return _ActionCard(
      onTap: () => Get.toNamed(Routes.riwayat),
      leading: const _ActionIcon(
        icon: Icons.history_rounded,
        foreground: Color(0xFF4D38BD),
        background: Color(0xFFE8E3FF),
      ),
      title: 'Riwayat Belajagh'.tr,
      subtitle: 'Liat hasil ngas serag as latihan yang udah dikajaghi.'.tr,
      borderColor: const Color(0xFF8D80EA),
      trailing: const Icon(
        Icons.chevron_right_rounded,
        color: _HomeColors.navy,
        size: 30,
      ),
    );
  }

  Widget _buildFooter() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Container(
                height: 2,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Colors.transparent,
                      _HomeColors.purple,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 12),
              child: Icon(
                Icons.menu_book_rounded,
                color: _HomeColors.purple,
                size: 31,
              ),
            ),
            Expanded(
              child: Container(
                height: 2,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      _HomeColors.purple,
                      Colors.transparent,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'Baso daerah, warisan kitau.'.tr,
          textAlign: TextAlign.center,
          style: GoogleFonts.nunito(
            color: _HomeColors.navy,
            fontSize: 18,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          'Pantun Serawai • Bengkulu Selatan'.tr,
          textAlign: TextAlign.center,
          style: GoogleFonts.nunito(
            color: _HomeColors.navy.withValues(alpha: 0.90),
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _HomeLanguageSwitcher extends StatelessWidget {
  const _HomeLanguageSwitcher();

  @override
  Widget build(BuildContext context) {
    final language = Get.find<LanguageController>();

    return Obx(() {
      final selected = language.languageCode.value;

      return Container(
        height: 42,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.72),
          borderRadius: BorderRadius.circular(25),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.96),
            width: 1.4,
          ),
          boxShadow: [
            BoxShadow(
              color: _HomeColors.navy.withValues(alpha: 0.12),
              blurRadius: 9,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _LanguageChoice(
              label: 'ID',
              active: selected == 'id',
              onTap: () => language.changeLanguage('id'),
            ),
            _LanguageChoice(
              label: 'SRW',
              active: selected == 'srw',
              onTap: () => language.changeLanguage('srw'),
            ),
          ],
        ),
      );
    });
  }
}

class _LanguageChoice extends StatelessWidget {
  const _LanguageChoice({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        constraints: const BoxConstraints(minWidth: 42),
        height: 34,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 9),
        decoration: BoxDecoration(
          gradient: active
              ? const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFF0A73D8),
                    Color(0xFF0648A8),
                  ],
                )
              : null,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: GoogleFonts.nunito(
            color: active ? Colors.white : _HomeColors.navy,
            fontSize: 12.5,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }
}

class _SquareIconButton extends StatelessWidget {
  const _SquareIconButton({
    required this.icon,
    required this.onTap,
  });

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.88),
      borderRadius: BorderRadius.circular(15),
      elevation: 2,
      shadowColor: _HomeColors.navy.withValues(alpha: 0.18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: Container(
          width: 44,
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.95),
              width: 1.2,
            ),
          ),
          child: Icon(
            icon,
            color: _HomeColors.navy,
            size: 25,
          ),
        ),
      ),
    );
  }
}

class _GamificationStat extends StatelessWidget {
  const _GamificationStat({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final Color iconColor;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(5, 10, 5, 9),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.90),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 9,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: iconColor, size: 32),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 1,
            style: GoogleFonts.nunito(
              color: _HomeColors.navy,
              fontSize: 24,
              height: 1.0,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 2,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.nunito(
              color: _HomeColors.navy,
              fontSize: 11,
              height: 1.05,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.onTap,
    required this.leading,
    required this.title,
    required this.borderColor,
    required this.trailing,
    this.subtitle,
    this.titleOnly = false,
  });

  final VoidCallback onTap;
  final Widget leading;
  final String title;
  final String? subtitle;
  final Color borderColor;
  final Widget trailing;
  final bool titleOnly;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [
                Colors.white.withValues(alpha: 0.94),
                const Color(0xFFFFF8F0).withValues(alpha: 0.94),
              ],
            ),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: borderColor.withValues(alpha: 0.88),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: _HomeColors.navy.withValues(alpha: 0.09),
                blurRadius: 11,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Row(
            children: [
              leading,
              const SizedBox(width: 13),
              Expanded(
                child: titleOnly
                    ? Text(
                        title,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.nunito(
                          color: _HomeColors.navy,
                          fontSize: 15.5,
                          height: 1.24,
                          fontWeight: FontWeight.w900,
                        ),
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.nunito(
                              color: _HomeColors.navy,
                              fontSize: 17,
                              height: 1.1,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          if (subtitle != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              subtitle!,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.nunito(
                                color: _HomeColors.navy
                                    .withValues(alpha: 0.86),
                                fontSize: 12.5,
                                height: 1.22,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ],
                      ),
              ),
              const SizedBox(width: 8),
              trailing,
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionIcon extends StatelessWidget {
  const _ActionIcon({
    required this.icon,
    required this.foreground,
    required this.background,
  });

  final IconData icon;
  final Color foreground;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 58,
      height: 58,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.90),
        ),
      ),
      child: Icon(
        icon,
        color: foreground,
        size: 31,
      ),
    );
  }
}

abstract final class _HomeColors {
  static const navy = Color(0xFF0C1D5A);
  static const deepBlue = Color(0xFF0758BC);
  static const gold = Color(0xFFEFB528);
  static const purple = Color(0xFF5C43D4);
}
