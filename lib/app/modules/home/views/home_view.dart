import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../localization/language_controller.dart';
import '../../../routes/app_routes.dart';
import '../controllers/home_controller.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _HomeColors.background,
      body: Stack(
        children: [
          const Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: _HomeBackgroundPainter(),
              ),
            ),
          ),
          SafeArea(
            child: RefreshIndicator(
              color: _HomeColors.royalBlue,
              onRefresh: controller.loadGamification,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 30),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildHeader(context),
                        const SizedBox(height: 28),
                        _buildGreeting(context),
                        const SizedBox(height: 22),
                        _buildGamificationCard(context),
                        const SizedBox(height: 18),
                        _buildLearningHero(context),
                        const SizedBox(height: 18),
                        _buildCultureCard(context),
                        const SizedBox(height: 14),
                        _buildCultureVideoCard(context),
                        const SizedBox(height: 14),
                        _buildHistoryCard(context),
                        const SizedBox(height: 28),
                        _buildFooter(context),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const _SerawaiBrandMark(),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Pantun Serawai',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: _HomeColors.navy,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  height: 1.05,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                'Bengkulu Selatan'.tr,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: _HomeColors.navy,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Container(
                width: 76,
                height: 4,
                decoration: BoxDecoration(
                  color: _HomeColors.gold,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        const _HomeLanguageSwitcher(),
        const SizedBox(width: 8),
        Material(
          color: Colors.white.withValues(alpha: 0.90),
          borderRadius: BorderRadius.circular(16),
          elevation: 2,
          shadowColor: _HomeColors.navy.withValues(alpha: 0.16),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: controller.logout,
            child: Container(
              width: 48,
              height: 48,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: Colors.white,
                  width: 1.5,
                ),
              ),
              child: const Icon(
                Icons.logout_rounded,
                color: _HomeColors.navy,
                size: 26,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGreeting(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Hai, @name'.trParams({'name': controller.nama}),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: _HomeColors.navy,
              fontSize: 34,
              fontWeight: FontWeight.w900,
              height: 1.02,
              letterSpacing: -1.1,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Siap belajagh hari ni?'.tr,
            style: const TextStyle(
              color: _HomeColors.navy,
              fontSize: 20,
              fontWeight: FontWeight.w500,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 5),
          Container(
            width: 118,
            height: 4,
            decoration: BoxDecoration(
              color: _HomeColors.gold,
              borderRadius: BorderRadius.circular(99),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGamificationCard(BuildContext context) {
    return Obx(() {
      final data = controller.gamification.value;

      return Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(28),
        child: InkWell(
          onTap: data == null
              ? controller.loadGamification
              : controller.openLeaderboard,
          borderRadius: BorderRadius.circular(28),
          child: Container(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFFFF8EA),
                  Color(0xFFFFFCF7),
                  Color(0xFFFFF0DD),
                ],
              ),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(
                color: _HomeColors.gold,
                width: 1.6,
              ),
              boxShadow: [
                BoxShadow(
                  color: _HomeColors.gold.withValues(alpha: 0.20),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: controller.isLoadingGamification.value && data == null
                ? const SizedBox(
                    height: 155,
                    child: Center(
                      child: CircularProgressIndicator(
                        color: _HomeColors.royalBlue,
                      ),
                    ),
                  )
                : data == null
                    ? _buildGamificationError(context)
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 54,
                                height: 54,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFFFFEAA7),
                                      Color(0xFFFFC83D),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(
                                    color: const Color(0xFFE7A91D),
                                  ),
                                ),
                                child: const Text(
                                  '🏆',
                                  style: TextStyle(fontSize: 27),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Poin Belajar'.tr,
                                      style: const TextStyle(
                                        color: _HomeColors.navy,
                                        fontSize: 22,
                                        fontWeight: FontWeight.w900,
                                        height: 1.05,
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    Text(
                                      'Ketuk untuk melihat papan peringkat'.tr,
                                      style: TextStyle(
                                        color: _HomeColors.navy.withValues(
                                          alpha: 0.82,
                                        ),
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(
                                Icons.chevron_right_rounded,
                                color: _HomeColors.navy,
                                size: 32,
                              ),
                            ],
                          ),
                          const SizedBox(height: 13),
                          Row(
                            children: [
                              Expanded(
                                child: _GamificationStatTile(
                                  emoji: '🏅',
                                  value: '${data.totalXp}',
                                  label: 'Total XP'.tr,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: _GamificationStatTile(
                                  emoji: '🔥',
                                  value: '${data.currentStreak}',
                                  label: 'Streak Hari'.tr,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: _GamificationStatTile(
                                  emoji: '🏆',
                                  value: data.weeklyRank > 0
                                      ? '#${data.weeklyRank}'
                                      : '-',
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

  Widget _buildGamificationError(BuildContext context) {
    return SizedBox(
      height: 126,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.refresh_rounded,
            color: _HomeColors.royalBlue,
            size: 34,
          ),
          const SizedBox(height: 8),
          Text(
            'Gagal memuat data gamifikasi. Ketuk untuk mencoba lagi.'.tr,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: _HomeColors.navy,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLearningHero(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(30),
      child: InkWell(
        onTap: controller.openLearning,
        borderRadius: BorderRadius.circular(30),
        child: Container(
          height: 328,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF064CBA),
                Color(0xFF0D78D5),
                Color(0xFF0B55B5),
              ],
            ),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(
              color: const Color(0xFFF5C64B),
              width: 1.6,
            ),
            boxShadow: [
              BoxShadow(
                color: _HomeColors.royalBlue.withValues(alpha: 0.25),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: Stack(
              children: [
                const Positioned.fill(
                  child: CustomPaint(
                    painter: _HeroPatternPainter(),
                  ),
                ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  width: 205,
                  height: 285,
                  child: const CustomPaint(
                    painter: _TraditionalCouplePainter(),
                  ),
                ),
                Positioned(
                  left: 20,
                  top: 20,
                  right: 185,
                  bottom: 18,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 56,
                        height: 50,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFE18A),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.12),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.auto_stories_rounded,
                          color: _HomeColors.navy,
                          size: 30,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        'Belajagh Pantun\nSerawai'.tr,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 31,
                          height: 0.95,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.8,
                          shadows: [
                            Shadow(
                              color: Color(0x55000000),
                              blurRadius: 4,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        ('Melajaghi Baso Serawai '
                                'Bengkulu Selatan liwat pantun '
                                'carau mudah ngan bertahap.')
                            .tr,
                        maxLines: 4,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          height: 1.35,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Container(
                        height: 48,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              Color(0xFFFFE889),
                              Color(0xFFFFC83E),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.75),
                            width: 1,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.16),
                              blurRadius: 9,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.play_arrow_rounded,
                              color: _HomeColors.navy,
                              size: 27,
                            ),
                            const SizedBox(width: 7),
                            Flexible(
                              child: Text(
                                'Mulai Belajagh'.tr,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: _HomeColors.navy,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCultureCard(BuildContext context) {
    return _HomeActionCard(
      onTap: controller.openCulture,
      leading: const _CultureMiniIllustration(),
      title: 'Jelajah Budaya Serawai'.tr,
      subtitle: 'Kenali pantun, bedendang, tari, dan warisan budaya.'.tr,
      background: const LinearGradient(
        colors: [
          Color(0xFFFFFCF5),
          Color(0xFFFFF0DE),
        ],
      ),
      borderColor: _HomeColors.gold,
    );
  }

  Widget _buildCultureVideoCard(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: controller.openCulture,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                Color(0xFFF8F5FF),
                Color(0xFFFFFAF5),
              ],
            ),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: const Color(0xFF8D80EA),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF5E4ACD).withValues(alpha: 0.10),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  color: const Color(0xFFE9E4FF),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Icon(
                  Icons.video_camera_back_rounded,
                  color: _HomeColors.purple,
                  size: 31,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  'Baca penjelasan dan tonton video budaya di aplikasi.'.tr,
                  style: const TextStyle(
                    color: _HomeColors.navy,
                    fontSize: 15,
                    height: 1.3,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF8174EE),
                      Color(0xFF5D43CF),
                    ],
                  ),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: _HomeColors.purple.withValues(alpha: 0.25),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.play_arrow_rounded,
                  color: Colors.white,
                  size: 29,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHistoryCard(BuildContext context) {
    return _HomeActionCard(
      onTap: () => Get.toNamed(Routes.riwayat),
      leading: Container(
        width: 58,
        height: 58,
        decoration: BoxDecoration(
          color: const Color(0xFFEEE9FF),
          borderRadius: BorderRadius.circular(18),
        ),
        child: const Icon(
          Icons.history_rounded,
          color: _HomeColors.purple,
          size: 34,
        ),
      ),
      title: 'Riwayat Belajagh'.tr,
      subtitle: ('Liat hasil ngan progres ' 'latihan yang udim dikerjau.').tr,
      background: const LinearGradient(
        colors: [
          Color(0xFFFFFCF6),
          Color(0xFFFFF4E8),
        ],
      ),
      borderColor: const Color(0xFF9E8CEB),
    );
  }

  Widget _buildFooter(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            const Expanded(
              child: Divider(
                color: Color(0xFF7187D7),
                height: 1,
              ),
            ),
            const SizedBox(width: 12),
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.72),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.menu_book_rounded,
                color: _HomeColors.royalBlue,
                size: 25,
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Divider(
                color: Color(0xFF7187D7),
                height: 1,
              ),
            ),
          ],
        ),
        const SizedBox(height: 7),
        Text(
          'Baso daerah, warisan kitau.'.tr,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: _HomeColors.navy,
            fontSize: 18,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          'Pantun Serawai • Bengkulu Selatan'.tr,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: _HomeColors.navy.withValues(alpha: 0.82),
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}

class _GamificationStatTile extends StatelessWidget {
  const _GamificationStatTile({
    required this.emoji,
    required this.value,
    required this.label,
  });

  final String emoji;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 10, 8, 11),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.80),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white,
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: _HomeColors.navy.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            emoji,
            style: const TextStyle(fontSize: 29),
          ),
          const SizedBox(height: 1),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: _HomeColors.navy,
              fontSize: 26,
              height: 1,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: _HomeColors.navy,
              fontSize: 11.5,
              height: 1.05,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeActionCard extends StatelessWidget {
  const _HomeActionCard({
    required this.onTap,
    required this.leading,
    required this.title,
    required this.subtitle,
    required this.background,
    required this.borderColor,
  });

  final VoidCallback onTap;
  final Widget leading;
  final String title;
  final String subtitle;
  final Gradient background;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
          decoration: BoxDecoration(
            gradient: background,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: borderColor.withValues(alpha: 0.85),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: _HomeColors.navy.withValues(alpha: 0.07),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Row(
            children: [
              leading,
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: _HomeColors.navy,
                        fontSize: 18,
                        height: 1.08,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      subtitle,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: _HomeColors.navy.withValues(alpha: 0.82),
                        fontSize: 13.5,
                        height: 1.32,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.chevron_right_rounded,
                color: _HomeColors.navy,
                size: 31,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SerawaiBrandMark extends StatelessWidget {
  const _SerawaiBrandMark();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 66,
      height: 58,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            top: 0,
            child: Container(
              width: 58,
              height: 42,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.92),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: _HomeColors.navy.withValues(alpha: 0.12),
                    blurRadius: 7,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  const Icon(
                    Icons.auto_stories_rounded,
                    color: _HomeColors.royalBlue,
                    size: 29,
                  ),
                  Positioned(
                    top: 5,
                    child: Container(
                      width: 18,
                      height: 8,
                      decoration: BoxDecoration(
                        color: _HomeColors.gold,
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Positioned(
            bottom: 0,
            child: Text(
              'Learning',
              style: TextStyle(
                color: _HomeColors.navy,
                fontSize: 11,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeLanguageSwitcher extends GetView<LanguageController> {
  const _HomeLanguageSwitcher();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final selected = controller.languageCode.value;

      return Container(
        height: 45,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.60),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: Colors.white,
            width: 1.4,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _HomeLanguageButton(
              label: 'ID',
              selected: selected == 'id',
              onTap: () => controller.changeLanguage('id'),
            ),
            _HomeLanguageButton(
              label: 'SRW',
              selected: selected == 'srw',
              onTap: () => controller.changeLanguage('srw'),
            ),
          ],
        ),
      );
    });
  }
}

class _HomeLanguageButton extends StatelessWidget {
  const _HomeLanguageButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: 48,
          height: 37,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: selected
                ? const LinearGradient(
                    colors: [
                      Color(0xFF1166C2),
                      Color(0xFF063E9D),
                    ],
                  )
                : null,
            borderRadius: BorderRadius.circular(18),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: _HomeColors.royalBlue.withValues(alpha: 0.25),
                      blurRadius: 6,
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : _HomeColors.navy,
              fontSize: 12,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ),
    );
  }
}

class _CultureMiniIllustration extends StatelessWidget {
  const _CultureMiniIllustration();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 78,
      height: 58,
      decoration: BoxDecoration(
        color: const Color(0xFFFFF4C7),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          const Positioned(
            left: 9,
            bottom: 8,
            child: Icon(
              Icons.spa_rounded,
              color: Color(0xFF3F8B3E),
              size: 28,
            ),
          ),
          Positioned(
            right: 8,
            bottom: 9,
            child: Container(
              width: 42,
              height: 25,
              decoration: BoxDecoration(
                color: const Color(0xFFB66C26),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: const Color(0xFF7A421D),
                ),
              ),
              child: const Icon(
                Icons.music_note_rounded,
                color: Color(0xFFFFE69E),
                size: 17,
              ),
            ),
          ),
          const Positioned(
            right: 14,
            top: 6,
            child: Icon(
              Icons.graphic_eq_rounded,
              color: _HomeColors.gold,
              size: 24,
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeColors {
  static const Color background = Color(0xFFEAF7FF);
  static const Color navy = Color(0xFF101E5C);
  static const Color royalBlue = Color(0xFF0B5BC2);
  static const Color gold = Color(0xFFF0B727);
  static const Color purple = Color(0xFF6548D5);
}

class _HomeBackgroundPainter extends CustomPainter {
  const _HomeBackgroundPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final background = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFFBFEAFF),
          Color(0xFFF3FBFF),
          Color(0xFFEAF7FF),
        ],
        stops: [0, 0.34, 1],
      ).createShader(rect);
    canvas.drawRect(rect, background);

    _drawMountains(
      canvas,
      size,
      top: size.height * 0.04,
      opacity: 0.22,
    );

    _drawMountains(
      canvas,
      size,
      top: size.height * 0.88,
      opacity: 0.28,
    );

    final cloudPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.22);

    for (var i = 0; i < 5; i++) {
      final x = size.width * (0.06 + (i * 0.21));
      final y = size.height * (0.12 + ((i % 2) * 0.04));
      canvas.drawCircle(Offset(x, y), 30, cloudPaint);
      canvas.drawCircle(Offset(x + 28, y + 4), 23, cloudPaint);
    }
  }

  void _drawMountains(
    Canvas canvas,
    Size size, {
    required double top,
    required double opacity,
  }) {
    final far = Path()
      ..moveTo(0, top + 90)
      ..lineTo(size.width * 0.15, top + 45)
      ..lineTo(size.width * 0.27, top + 74)
      ..lineTo(size.width * 0.43, top + 18)
      ..lineTo(size.width * 0.58, top + 70)
      ..lineTo(size.width * 0.72, top + 36)
      ..lineTo(size.width, top + 88)
      ..lineTo(size.width, top + 130)
      ..lineTo(0, top + 130)
      ..close();

    canvas.drawPath(
      far,
      Paint()..color = const Color(0xFF368AC8).withValues(alpha: opacity),
    );

    final near = Path()
      ..moveTo(0, top + 110)
      ..lineTo(size.width * 0.22, top + 78)
      ..lineTo(size.width * 0.40, top + 102)
      ..lineTo(size.width * 0.57, top + 55)
      ..lineTo(size.width * 0.76, top + 96)
      ..lineTo(size.width, top + 68)
      ..lineTo(size.width, top + 140)
      ..lineTo(0, top + 140)
      ..close();

    canvas.drawPath(
      near,
      Paint()
        ..color = const Color(0xFF1B70B6).withValues(alpha: opacity * 0.90),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _HeroPatternPainter extends CustomPainter {
  const _HeroPatternPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final decorativePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.08)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    for (double x = -30; x < size.width; x += 42) {
      for (double y = -30; y < size.height; y += 42) {
        canvas.drawCircle(Offset(x, y), 9, decorativePaint);
        canvas.drawLine(
          Offset(x - 7, y),
          Offset(x + 7, y),
          decorativePaint,
        );
        canvas.drawLine(
          Offset(x, y - 7),
          Offset(x, y + 7),
          decorativePaint,
        );
      }
    }

    final glow = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFF5BC7FF).withValues(alpha: 0.36),
          Colors.transparent,
        ],
      ).createShader(
        Rect.fromCircle(
          center: Offset(size.width * 0.84, size.height * 0.38),
          radius: 145,
        ),
      );

    canvas.drawCircle(
      Offset(size.width * 0.84, size.height * 0.38),
      145,
      glow,
    );

    final ornament = Paint()
      ..color = const Color(0xFFFFD55D).withValues(alpha: 0.88)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;

    final path = Path()
      ..moveTo(0, size.height - 17)
      ..quadraticBezierTo(
        size.width * 0.22,
        size.height - 45,
        size.width * 0.42,
        size.height - 18,
      )
      ..quadraticBezierTo(
        size.width * 0.72,
        size.height + 4,
        size.width,
        size.height - 24,
      );
    canvas.drawPath(path, ornament);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _TraditionalCouplePainter extends CustomPainter {
  const _TraditionalCouplePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final skin = Paint()..color = const Color(0xFFF2C6A6);
    final red = Paint()..color = const Color(0xFFB91E2D);
    final dark = Paint()..color = const Color(0xFF17203D);
    final gold = Paint()..color = const Color(0xFFF5C84D);
    final white = Paint()..color = const Color(0xFFF7F5F1);

    final womanX = size.width * 0.30;
    final manX = size.width * 0.68;

    canvas.drawCircle(Offset(womanX, 74), 24, skin);
    canvas.drawCircle(Offset(manX, 68), 23, skin);

    final womanHat = Path()
      ..moveTo(womanX - 34, 55)
      ..lineTo(womanX, 10)
      ..lineTo(womanX + 34, 55)
      ..close();
    canvas.drawPath(womanHat, gold);

    final manHat = Path()
      ..moveTo(manX - 28, 50)
      ..lineTo(manX, 18)
      ..lineTo(manX + 28, 50)
      ..close();
    canvas.drawPath(manHat, red);

    final womanBody = Path()
      ..moveTo(womanX - 45, 108)
      ..quadraticBezierTo(womanX, 90, womanX + 42, 108)
      ..lineTo(womanX + 58, size.height)
      ..lineTo(womanX - 56, size.height)
      ..close();
    canvas.drawPath(womanBody, red);

    final manBody = RRect.fromRectAndRadius(
      Rect.fromLTWH(manX - 42, 101, 84, size.height - 101),
      const Radius.circular(24),
    );
    canvas.drawRRect(manBody, dark);

    canvas.drawRect(
      Rect.fromLTWH(manX - 17, 104, 34, 68),
      white,
    );

    final tie = Path()
      ..moveTo(manX, 112)
      ..lineTo(manX - 8, 130)
      ..lineTo(manX, 160)
      ..lineTo(manX + 8, 130)
      ..close();
    canvas.drawPath(tie, red);

    canvas.drawCircle(Offset(womanX - 8, 72), 2.3, dark);
    canvas.drawCircle(Offset(womanX + 8, 72), 2.3, dark);
    canvas.drawCircle(Offset(manX - 8, 67), 2.3, dark);
    canvas.drawCircle(Offset(manX + 8, 67), 2.3, dark);

    final necklace = Paint()
      ..color = const Color(0xFFFFE489)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(womanX, 119),
        width: 45,
        height: 34,
      ),
      0.15,
      2.85,
      false,
      necklace,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
