import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../data/models/gamification_summary_model.dart';
import '../../../data/services/auth_service.dart';
import '../../../data/services/gamification_service.dart';
import '../../../routes/app_routes.dart';
import '../../../widgets/animated_profile_avatar.dart';
import '../../../widgets/serawai_bottom_nav.dart';

class ProfileView extends StatefulWidget {
  const ProfileView({super.key});

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  static const Color _ink = Color(0xFF17213E);
  static const Color _muted = Color(0xFF626D83);
  static const Color _blue = Color(0xFF0889EF);
  static const Color _blueDark = Color(0xFF0A63C7);
  static const Color _softBlue = Color(0xFFEAF5FF);
  static const Color _purple = Color(0xFF7650E9);
  static const Color _gold = Color(0xFFE5A400);
  static const Color _border = Color(0xFFE8ECF3);
  static const Color _surfaceSoft = Color(0xFFF7F9FC);

  final AuthService _authService = Get.find<AuthService>();
  final GamificationService _gamificationService =
      Get.find<GamificationService>();

  late final ProfileAvatarController _avatarController;

  GamificationSummaryModel? _gamification;
  bool _isLoadingGamification = true;
  String _gamificationError = '';

  String get _name {
    final displayName = _authService.currentUser?.displayName?.trim() ?? '';
    return displayName.isEmpty ? 'Pengguna' : displayName;
  }

  String get _email => _authService.currentUser?.email ?? '-';

  bool get _emailVerified =>
      _authService.currentUser?.emailVerified ?? false;

  @override
  void initState() {
    super.initState();
    _avatarController = ProfileAvatarController.ensure();
    _loadGamification();
  }

  Future<void> _loadGamification() async {
    if (mounted) {
      setState(() {
        _isLoadingGamification = true;
        _gamificationError = '';
      });
    }

    try {
      final result = await _gamificationService.getSummary();

      if (!mounted) {
        return;
      }

      setState(() {
        _gamification = result;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        _gamificationError = 'Data progres belum dapat dimuat.';
      });

      debugPrint('ERROR GAMIFICATION PROFILE: $error');
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingGamification = false;
        });
      }
    }
  }

  Future<void> _logout() async {
    try {
      await _authService.logout();
      Get.offAllNamed(Routes.login);
    } catch (_) {
      Get.snackbar(
        'Gagal'.tr,
        'Tidak dapat logout'.tr,
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> _showAvatarPicker() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        final screenHeight = MediaQuery.sizeOf(sheetContext).height;

        return SafeArea(
          top: false,
          child: Container(
            constraints: BoxConstraints(
              maxHeight: screenHeight * 0.82,
            ),
            margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(30),
              boxShadow: [
                BoxShadow(
                  color: _ink.withValues(alpha: 0.16),
                  blurRadius: 30,
                  offset: const Offset(0, -8),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFD8DEE8),
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 16, 10, 10),
                  child: Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: _softBlue,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.face_retouching_natural_rounded,
                          color: _blue,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Pilih Avatar Belajar',
                              style: GoogleFonts.poppins(
                                color: _ink,
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Pilih karakter yang paling kamu suka.',
                              style: GoogleFonts.poppins(
                                color: _muted,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Tutup',
                        onPressed: () => Navigator.of(sheetContext).pop(),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1, color: _border),
                Flexible(
                  child: Obx(() {
                    final selected = _avatarController.selectedStyle;

                    return GridView.builder(
                      padding: const EdgeInsets.fromLTRB(18, 16, 18, 22),
                      itemCount: ProfileAvatarStyle.values.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        childAspectRatio: 1.18,
                      ),
                      itemBuilder: (context, index) {
                        final style = ProfileAvatarStyle.values[index];

                        return _AvatarChoiceCard(
                          style: style,
                          selected: selected == style,
                          onTap: () async {
                            await _avatarController.select(style);

                            if (sheetContext.mounted) {
                              Navigator.of(sheetContext).pop();
                            }

                            if (mounted) {
                              Get.snackbar(
                                'Avatar diperbarui',
                                '${style.label} sekarang menjadi avatar profil kamu.',
                                snackPosition: SnackPosition.BOTTOM,
                                duration: const Duration(seconds: 2),
                              );
                            }
                          },
                        );
                      },
                    );
                  }),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      extendBody: true,
      bottomNavigationBar: const SerawaiBottomNav(currentIndex: 3),
      body: SafeArea(
        child: RefreshIndicator(
          color: _blue,
          onRefresh: _loadGamification,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 122),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildPageHeader(),
                    const SizedBox(height: 18),
                    _buildProfileHero(),
                    const SizedBox(height: 24),
                    _buildLearningSummary(),
                    const SizedBox(height: 24),
                    _buildAccountSection(),
                    const SizedBox(height: 24),
                    _buildLogoutCard(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPageHeader() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Profil Saya',
                style: GoogleFonts.poppins(
                  color: _ink,
                  fontSize: 26,
                  height: 1.1,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                'Atur avatar dan lihat perkembangan belajar kamu.',
                style: GoogleFonts.poppins(
                  color: _muted,
                  fontSize: 12.5,
                  height: 1.35,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Container(
          width: 46,
          height: 46,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: _softBlue,
            borderRadius: BorderRadius.circular(15),
          ),
          child: const Icon(
            Icons.person_rounded,
            color: _blue,
            size: 25,
          ),
        ),
      ],
    );
  }

  Widget _buildProfileHero() {
    return Obx(() {
      final style = _avatarController.selectedStyle;

      return Container(
        padding: const EdgeInsets.fromLTRB(18, 20, 18, 18),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              style.softColor,
              Colors.white,
              const Color(0xFFF8FAFF),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(
            color: style.primary.withValues(alpha: 0.18),
          ),
          boxShadow: [
            BoxShadow(
              color: _ink.withValues(alpha: 0.06),
              blurRadius: 22,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxWidth < 360;

            if (compact) {
              return Column(
                children: [
                  _buildAvatarBlock(style),
                  const SizedBox(height: 16),
                  _buildIdentityBlock(style, centered: true),
                ],
              );
            }

            return Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _buildAvatarBlock(style),
                const SizedBox(width: 18),
                Expanded(
                  child: _buildIdentityBlock(style),
                ),
              ],
            );
          },
        ),
      );
    });
  }

  Widget _buildAvatarBlock(ProfileAvatarStyle style) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        AnimatedProfileAvatar(
          style: style,
          size: 104,
          borderRadius: 30,
          animate: true,
        ),
        Positioned(
          right: -5,
          bottom: -5,
          child: Material(
            color: _blue,
            shape: const CircleBorder(),
            elevation: 3,
            child: InkWell(
              onTap: _showAvatarPicker,
              customBorder: const CircleBorder(),
              child: const SizedBox(
                width: 38,
                height: 38,
                child: Icon(
                  Icons.edit_rounded,
                  color: Colors.white,
                  size: 18,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildIdentityBlock(
    ProfileAvatarStyle style, {
    bool centered = false,
  }) {
    final alignment =
        centered ? CrossAxisAlignment.center : CrossAxisAlignment.start;

    return Column(
      crossAxisAlignment: alignment,
      children: [
        Text(
          _name,
          textAlign: centered ? TextAlign.center : TextAlign.left,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.poppins(
            color: _ink,
            fontSize: 21,
            height: 1.15,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          _email,
          textAlign: centered ? TextAlign.center : TextAlign.left,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.poppins(
            color: _muted,
            fontSize: 11.5,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 11),
        Wrap(
          alignment: centered ? WrapAlignment.center : WrapAlignment.start,
          spacing: 7,
          runSpacing: 7,
          children: [
            _ProfileBadge(
              icon: Icons.face_rounded,
              text: style.label,
              background: style.softColor,
              foreground: style.primary,
            ),
            _ProfileBadge(
              icon: _emailVerified
                  ? Icons.verified_rounded
                  : Icons.info_outline_rounded,
              text: _emailVerified
                  ? 'Email terverifikasi'
                  : 'Email belum terverifikasi',
              background: _emailVerified
                  ? const Color(0xFFE7F7ED)
                  : const Color(0xFFFFF5DD),
              foreground: _emailVerified
                  ? const Color(0xFF23854C)
                  : const Color(0xFFB57900),
            ),
          ],
        ),
        const SizedBox(height: 13),
        SizedBox(
          width: centered ? double.infinity : null,
          child: OutlinedButton.icon(
            onPressed: _showAvatarPicker,
            icon: const Icon(
              Icons.auto_awesome_rounded,
              size: 18,
            ),
            label: const Text('Ganti Avatar'),
            style: OutlinedButton.styleFrom(
              foregroundColor: _blueDark,
              backgroundColor: Colors.white,
              side: const BorderSide(
                color: Color(0xFFCDE8FF),
              ),
              minimumSize: const Size(64, 44),
              padding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 10,
              ),
              textStyle: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLearningSummary() {
    final data = _gamification;

    return _SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _SectionHeader(
            icon: Icons.emoji_events_rounded,
            iconBackground: const Color(0xFFFFF4D8),
            iconColor: _gold,
            title: 'Ringkasan Belajar',
            subtitle: 'Progres belajar dan pencapaian kamu.',
            trailing: IconButton(
              tooltip: 'Perbarui data',
              onPressed: _isLoadingGamification
                  ? null
                  : _loadGamification,
              icon: _isLoadingGamification
                  ? const SizedBox(
                      width: 19,
                      height: 19,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        color: _blue,
                      ),
                    )
                  : const Icon(
                      Icons.refresh_rounded,
                      color: _muted,
                    ),
            ),
          ),
          const SizedBox(height: 16),
          if (_gamificationError.isNotEmpty && data == null)
            _GamificationError(
              message: _gamificationError,
              onRetry: _loadGamification,
            )
          else ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _ProfileStatCard(
                    icon: Icons.workspace_premium_rounded,
                    accent: const Color(0xFF29983C),
                    background: const Color(0xFFE1F5E5),
                    value: _isLoadingGamification && data == null
                        ? '...'
                        : '${data?.totalXp ?? 0}',
                    label: 'Total XP',
                    onTap: () => Get.toNamed(Routes.leaderboard),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _ProfileStatCard(
                    icon: Icons.local_fire_department_rounded,
                    accent: const Color(0xFFD97808),
                    background: const Color(0xFFFFF0D6),
                    value: _isLoadingGamification && data == null
                        ? '...'
                        : '${data?.currentStreak ?? 0}',
                    label: 'Streak',
                    onTap: () => Get.toNamed(Routes.leaderboard),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _ProfileStatCard(
                    icon: Icons.leaderboard_rounded,
                    accent: _purple,
                    background: const Color(0xFFECE7FF),
                    value: _isLoadingGamification && data == null
                        ? '...'
                        : (data != null && data.weeklyRank > 0
                            ? '#${data.weeklyRank}'
                            : '—'),
                    label: 'Peringkat',
                    onTap: () => Get.toNamed(Routes.leaderboard),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.fromLTRB(14, 13, 14, 13),
              decoration: BoxDecoration(
                color: _surfaceSoft,
                borderRadius: BorderRadius.circular(17),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Apa arti angka di atas?',
                    style: GoogleFonts.poppins(
                      color: _ink,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const _InfoExplanation(
                    icon: Icons.workspace_premium_rounded,
                    color: Color(0xFF29983C),
                    title: 'Total XP',
                    description:
                        'Jumlah seluruh poin yang kamu kumpulkan dari aktivitas belajar.',
                  ),
                  const SizedBox(height: 9),
                  const _InfoExplanation(
                    icon: Icons.local_fire_department_rounded,
                    color: Color(0xFFD97808),
                    title: 'Streak',
                    description:
                        'Jumlah hari belajar berturut-turut yang sedang aktif.',
                  ),
                  const SizedBox(height: 9),
                  const _InfoExplanation(
                    icon: Icons.leaderboard_rounded,
                    color: _purple,
                    title: 'Peringkat',
                    description:
                        'Posisi kamu pada papan peringkat minggu berjalan.',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 48,
              child: FilledButton.icon(
                onPressed: () => Get.toNamed(Routes.leaderboard),
                icon: const Icon(
                  Icons.leaderboard_rounded,
                  size: 19,
                ),
                label: const Text('Lihat Papan Peringkat'),
                style: FilledButton.styleFrom(
                  backgroundColor: _blue,
                  foregroundColor: Colors.white,
                  textStyle: GoogleFonts.poppins(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildAccountSection() {
    return _SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _SectionHeader(
            icon: Icons.manage_accounts_rounded,
            iconBackground: _softBlue,
            iconColor: _blue,
            title: 'Informasi Akun',
            subtitle: 'Data akun yang sedang digunakan.',
          ),
          const SizedBox(height: 16),
          _ProfileInfoRow(
            icon: Icons.person_outline_rounded,
            label: 'Nama pengguna',
            value: _name,
          ),
          const Divider(
            height: 25,
            color: _border,
          ),
          _ProfileInfoRow(
            icon: Icons.email_outlined,
            label: 'Alamat email',
            value: _email,
          ),
          const Divider(
            height: 25,
            color: _border,
          ),
          _ProfileInfoRow(
            icon: _emailVerified
                ? Icons.verified_user_outlined
                : Icons.shield_outlined,
            label: 'Status email',
            value: _emailVerified
                ? 'Terverifikasi'
                : 'Belum terverifikasi',
            valueColor: _emailVerified
                ? const Color(0xFF23854C)
                : const Color(0xFFB57900),
          ),
        ],
      ),
    );
  }

  Widget _buildLogoutCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFAFA),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: const Color(0xFFFFE1DF),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFECEA),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.logout_rounded,
                  color: Color(0xFFD94B45),
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Keluar dari akun',
                      style: GoogleFonts.poppins(
                        color: _ink,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Kamu akan kembali ke halaman login.',
                      style: GoogleFonts.poppins(
                        color: _muted,
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: _logout,
            icon: const Icon(Icons.logout_rounded),
            label: const Text('Keluar Sekarang'),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFFD94B45),
              backgroundColor: Colors.white,
              side: const BorderSide(
                color: Color(0xFFFFC9C5),
              ),
              minimumSize: const Size(64, 50),
              textStyle: GoogleFonts.poppins(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: const Color(0xFFE8ECF3),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF17213E).withValues(alpha: 0.045),
            blurRadius: 18,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.icon,
    required this.iconBackground,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    this.trailing,
  });

  final IconData icon;
  final Color iconBackground;
  final Color iconColor;
  final String title;
  final String subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: iconBackground,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(
            icon,
            color: iconColor,
            size: 23,
          ),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.poppins(
                  color: const Color(0xFF17213E),
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: GoogleFonts.poppins(
                  color: const Color(0xFF626D83),
                  fontSize: 10.8,
                  height: 1.25,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        if (trailing != null) ...[
          const SizedBox(width: 6),
          trailing!,
        ],
      ],
    );
  }
}

class _ProfileBadge extends StatelessWidget {
  const _ProfileBadge({
    required this.icon,
    required this.text,
    required this.background,
    required this.foreground,
  });

  final IconData icon;
  final String text;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: foreground,
            size: 14,
          ),
          const SizedBox(width: 5),
          Text(
            text,
            style: GoogleFonts.poppins(
              color: foreground,
              fontSize: 9.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _AvatarChoiceCard extends StatelessWidget {
  const _AvatarChoiceCard({
    required this.style,
    required this.selected,
    required this.onTap,
  });

  final ProfileAvatarStyle style;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? style.softColor : Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.fromLTRB(10, 10, 10, 9),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected
                  ? style.primary
                  : const Color(0xFFE8ECF3),
              width: selected ? 1.8 : 1,
            ),
          ),
          child: Row(
            children: [
              AnimatedProfileAvatar(
                style: style,
                size: 62,
                borderRadius: 19,
                animate: true,
                showSparkles: false,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      style.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        color: const Color(0xFF17213E),
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      style.subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        color: const Color(0xFF626D83),
                        fontSize: 8.8,
                        height: 1.2,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (selected) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.check_circle_rounded,
                            color: style.primary,
                            size: 14,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Dipakai',
                            style: GoogleFonts.poppins(
                              color: style.primary,
                              fontSize: 8.8,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileStatCard extends StatelessWidget {
  const _ProfileStatCard({
    required this.icon,
    required this.accent,
    required this.background,
    required this.value,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final Color accent;
  final Color background;
  final String value;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: background,
      borderRadius: BorderRadius.circular(19),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(19),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 104),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(6, 11, 6, 10),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  color: accent,
                  size: 24,
                ),
                const SizedBox(height: 5),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    value,
                    style: GoogleFonts.poppins(
                      color: const Color(0xFF17213E),
                      fontSize: 23,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  style: GoogleFonts.poppins(
                    color: const Color(0xFF3F4A62),
                    fontSize: 9.8,
                    height: 1.15,
                    fontWeight: FontWeight.w600,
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

class _InfoExplanation extends StatelessWidget {
  const _InfoExplanation({
    required this.icon,
    required this.color,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 28,
          height: 28,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(9),
          ),
          child: Icon(
            icon,
            color: color,
            size: 16,
          ),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: GoogleFonts.poppins(
                color: const Color(0xFF626D83),
                fontSize: 10.5,
                height: 1.4,
                fontWeight: FontWeight.w500,
              ),
              children: [
                TextSpan(
                  text: '$title — ',
                  style: const TextStyle(
                    color: Color(0xFF17213E),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                TextSpan(text: description),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ProfileInfoRow extends StatelessWidget {
  const _ProfileInfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: const Color(0xFFEAF5FF),
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(
            icon,
            color: const Color(0xFF0889EF),
            size: 21,
          ),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.poppins(
                  color: const Color(0xFF626D83),
                  fontSize: 10.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  color: valueColor ?? const Color(0xFF17213E),
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _GamificationError extends StatelessWidget {
  const _GamificationError({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFFFF8E8),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onRetry,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              const Icon(
                Icons.cloud_off_rounded,
                color: Color(0xFFC88700),
                size: 25,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Progres belum tersedia',
                      style: GoogleFonts.poppins(
                        color: const Color(0xFF17213E),
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$message Ketuk untuk mencoba lagi.',
                      style: GoogleFonts.poppins(
                        color: const Color(0xFF626D83),
                        fontSize: 10.5,
                        height: 1.35,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.refresh_rounded,
                color: Color(0xFFC88700),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
