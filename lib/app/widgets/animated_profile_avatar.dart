import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum ProfileAvatarStyle {
  boyBlue,
  boyGold,
  boyGreen,
  girlPurple,
  girlPink,
  girlTeal,
}

extension ProfileAvatarStyleX on ProfileAvatarStyle {
  String get id => name;

  String get label {
    switch (this) {
      case ProfileAvatarStyle.boyBlue:
        return 'Cowok Biru';
      case ProfileAvatarStyle.boyGold:
        return 'Cowok Emas';
      case ProfileAvatarStyle.boyGreen:
        return 'Cowok Hijau';
      case ProfileAvatarStyle.girlPurple:
        return 'Cewek Ungu';
      case ProfileAvatarStyle.girlPink:
        return 'Cewek Pink';
      case ProfileAvatarStyle.girlTeal:
        return 'Cewek Toska';
    }
  }

  String get subtitle {
    switch (this) {
      case ProfileAvatarStyle.boyBlue:
        return 'Pelajar ceria';
      case ProfileAvatarStyle.boyGold:
        return 'Semangat juara';
      case ProfileAvatarStyle.boyGreen:
        return 'Sahabat budaya';
      case ProfileAvatarStyle.girlPurple:
        return 'Cerdas dan kreatif';
      case ProfileAvatarStyle.girlPink:
        return 'Ceria dan ramah';
      case ProfileAvatarStyle.girlTeal:
        return 'Tenang dan percaya diri';
    }
  }

  bool get isGirl {
    switch (this) {
      case ProfileAvatarStyle.girlPurple:
      case ProfileAvatarStyle.girlPink:
      case ProfileAvatarStyle.girlTeal:
        return true;
      default:
        return false;
    }
  }

  Color get primary {
    switch (this) {
      case ProfileAvatarStyle.boyBlue:
        return const Color(0xFF0A78E8);
      case ProfileAvatarStyle.boyGold:
        return const Color(0xFFE99B13);
      case ProfileAvatarStyle.boyGreen:
        return const Color(0xFF269866);
      case ProfileAvatarStyle.girlPurple:
        return const Color(0xFF7254D8);
      case ProfileAvatarStyle.girlPink:
        return const Color(0xFFE75A9D);
      case ProfileAvatarStyle.girlTeal:
        return const Color(0xFF179BB0);
    }
  }

  Color get secondary {
    switch (this) {
      case ProfileAvatarStyle.boyBlue:
        return const Color(0xFF35B7EF);
      case ProfileAvatarStyle.boyGold:
        return const Color(0xFFFFCB50);
      case ProfileAvatarStyle.boyGreen:
        return const Color(0xFF58CE8C);
      case ProfileAvatarStyle.girlPurple:
        return const Color(0xFFA68BFF);
      case ProfileAvatarStyle.girlPink:
        return const Color(0xFFFF95C2);
      case ProfileAvatarStyle.girlTeal:
        return const Color(0xFF65D4E2);
    }
  }

  List<Color> get gradient => [secondary, primary];

  Color get softColor {
    switch (this) {
      case ProfileAvatarStyle.boyBlue:
        return const Color(0xFFE6F4FF);
      case ProfileAvatarStyle.boyGold:
        return const Color(0xFFFFF3D4);
      case ProfileAvatarStyle.boyGreen:
        return const Color(0xFFE4F7ED);
      case ProfileAvatarStyle.girlPurple:
        return const Color(0xFFF0ECFF);
      case ProfileAvatarStyle.girlPink:
        return const Color(0xFFFFE8F2);
      case ProfileAvatarStyle.girlTeal:
        return const Color(0xFFE4F8FA);
    }
  }

  Color get shirtColor => primary;

  Color get hairColor {
    switch (this) {
      case ProfileAvatarStyle.boyBlue:
        return const Color(0xFF4A2B20);
      case ProfileAvatarStyle.boyGold:
        return const Color(0xFF2E2521);
      case ProfileAvatarStyle.boyGreen:
        return const Color(0xFF553326);
      case ProfileAvatarStyle.girlPurple:
        return const Color(0xFF392823);
      case ProfileAvatarStyle.girlPink:
        return const Color(0xFF5B342B);
      case ProfileAvatarStyle.girlTeal:
        return const Color(0xFF2F2528);
    }
  }
}

class ProfileAvatarController extends GetxController {
  ProfileAvatarController._();

  static const String storageKey = 'serawai_profile_avatar_style';

  final selectedId = ProfileAvatarStyle.boyBlue.id.obs;

  ProfileAvatarStyle get selectedStyle {
    return ProfileAvatarStyle.values.firstWhere(
      (style) => style.id == selectedId.value,
      orElse: () => ProfileAvatarStyle.boyBlue,
    );
  }

  static ProfileAvatarController ensure() {
    if (Get.isRegistered<ProfileAvatarController>()) {
      return Get.find<ProfileAvatarController>();
    }

    return Get.put(
      ProfileAvatarController._(),
      permanent: true,
    );
  }

  @override
  void onInit() {
    super.onInit();
    _load();
  }

  Future<void> _load() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final saved = preferences.getString(storageKey);

      if (saved == null || saved.isEmpty) {
        return;
      }

      final migrated = _migrateOldAvatarId(saved);

      final exists = ProfileAvatarStyle.values.any(
        (style) => style.id == migrated,
      );

      if (exists) {
        selectedId.value = migrated;
      }
    } catch (_) {
      // Tetap gunakan avatar bawaan jika penyimpanan lokal gagal.
    }
  }

  String _migrateOldAvatarId(String oldId) {
    switch (oldId) {
      case 'learner':
        return ProfileAvatarStyle.boyBlue.id;
      case 'scholar':
        return ProfileAvatarStyle.girlPurple.id;
      case 'explorer':
        return ProfileAvatarStyle.boyGreen.id;
      case 'champion':
        return ProfileAvatarStyle.boyGold.id;
      case 'artist':
        return ProfileAvatarStyle.girlPink.id;
      case 'guardian':
        return ProfileAvatarStyle.girlTeal.id;
      default:
        return oldId;
    }
  }

  Future<void> select(ProfileAvatarStyle style) async {
    selectedId.value = style.id;

    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.setString(storageKey, style.id);
    } catch (_) {
      // Pilihan tetap aktif selama aplikasi berjalan.
    }
  }
}

class AnimatedProfileAvatar extends StatefulWidget {
  const AnimatedProfileAvatar({
    super.key,
    required this.style,
    this.size = 96,
    this.borderRadius,
    this.animate = true,
    this.showSparkles = true,
  });

  final ProfileAvatarStyle style;
  final double size;
  final double? borderRadius;
  final bool animate;
  final bool showSparkles;

  @override
  State<AnimatedProfileAvatar> createState() => _AnimatedProfileAvatarState();
}

class _AnimatedProfileAvatarState extends State<AnimatedProfileAvatar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animation;

  @override
  void initState() {
    super.initState();

    _animation = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );

    if (widget.animate) {
      _animation.repeat(reverse: true);
    } else {
      _animation.value = 0.5;
    }
  }

  @override
  void didUpdateWidget(covariant AnimatedProfileAvatar oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.animate != widget.animate) {
      if (widget.animate) {
        _animation.repeat(reverse: true);
      } else {
        _animation
          ..stop()
          ..value = 0.5;
      }
    }
  }

  @override
  void dispose() {
    _animation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final radius = widget.borderRadius ?? widget.size * 0.28;

    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        final t = widget.animate ? _animation.value : 0.5;
        final wave = math.sin(t * math.pi * 2);

        return Transform.translate(
          offset: Offset(
            wave * widget.size * 0.008,
            -wave.abs() * widget.size * 0.018,
          ),
          child: Transform.rotate(
            angle: wave * 0.008,
            child: child,
          ),
        );
      },
      child: Container(
        width: widget.size,
        height: widget.size,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              widget.style.secondary,
              widget.style.primary,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.90),
            width: math.max(1.2, widget.size * 0.022),
          ),
          boxShadow: [
            BoxShadow(
              color: widget.style.primary.withValues(alpha: 0.20),
              blurRadius: widget.size * 0.18,
              offset: Offset(0, widget.size * 0.07),
            ),
          ],
        ),
        child: CustomPaint(
          painter: _CartoonProfilePainter(
            style: widget.style,
            showSparkles: widget.showSparkles,
          ),
        ),
      ),
    );
  }
}

class _CartoonProfilePainter extends CustomPainter {
  const _CartoonProfilePainter({
    required this.style,
    required this.showSparkles,
  });

  final ProfileAvatarStyle style;
  final bool showSparkles;

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 120;
    final sy = size.height / 120;

    canvas.save();
    canvas.scale(sx, sy);

    final paint = Paint()..isAntiAlias = true;

    void oval(
      double left,
      double top,
      double width,
      double height,
      Color color,
    ) {
      canvas.drawOval(
        Rect.fromLTWH(left, top, width, height),
        paint
          ..color = color
          ..style = PaintingStyle.fill,
      );
    }

    void circle(double x, double y, double radius, Color color) {
      canvas.drawCircle(
        Offset(x, y),
        radius,
        paint
          ..color = color
          ..style = PaintingStyle.fill,
      );
    }

    void path(Path path, Color color) {
      canvas.drawPath(
        path,
        paint
          ..color = color
          ..style = PaintingStyle.fill,
      );
    }

    void stroke(
      Path pathData,
      Color color,
      double width,
    ) {
      canvas.drawPath(
        pathData,
        paint
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = width
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }

    const skin = Color(0xFFFFC7A2);
    const skinLight = Color(0xFFFFD7B8);
    const cheek = Color(0xFFFF998F);
    const mouth = Color(0xFF8D3C3A);
    const white = Colors.white;

    // Decorative background.
    circle(102, 18, 24, Colors.white.withValues(alpha: 0.10));
    circle(14, 106, 24, Colors.white.withValues(alpha: 0.10));

    if (showSparkles) {
      circle(19, 20, 3.2, Colors.white.withValues(alpha: 0.78));
      circle(103, 91, 2.8, Colors.white.withValues(alpha: 0.70));
      path(
        Path()
          ..moveTo(95, 19)
          ..lineTo(98, 24)
          ..lineTo(103, 27)
          ..lineTo(98, 30)
          ..lineTo(95, 35)
          ..lineTo(92, 30)
          ..lineTo(87, 27)
          ..lineTo(92, 24)
          ..close(),
        Colors.white.withValues(alpha: 0.74),
      );
    }

    // Torso.
    path(
      Path()
        ..moveTo(27, 110)
        ..quadraticBezierTo(30, 87, 47, 82)
        ..quadraticBezierTo(60, 78, 73, 82)
        ..quadraticBezierTo(90, 87, 93, 110)
        ..lineTo(93, 124)
        ..lineTo(27, 124)
        ..close(),
      style.shirtColor,
    );

    // Neck.
    oval(52, 73, 16, 19, skin);

    if (style.isGirl) {
      _paintGirlHair(
        canvas: canvas,
        paint: paint,
        color: style.hairColor,
      );
    } else {
      _paintBoyHair(
        canvas: canvas,
        paint: paint,
        color: style.hairColor,
      );
    }

    // Ears.
    oval(27, 49, 13, 20, skin);
    oval(80, 49, 13, 20, skin);

    // Face.
    oval(34, 30, 52, 58, skin);
    oval(38, 35, 44, 48, skinLight);

    // Hair fringe sits over face.
    if (style.isGirl) {
      path(
        Path()
          ..moveTo(32, 46)
          ..quadraticBezierTo(32, 24, 59, 22)
          ..quadraticBezierTo(83, 23, 87, 45)
          ..quadraticBezierTo(73, 35, 60, 39)
          ..quadraticBezierTo(48, 29, 32, 46)
          ..close(),
        style.hairColor,
      );
    } else {
      path(
        Path()
          ..moveTo(34, 42)
          ..quadraticBezierTo(36, 24, 58, 22)
          ..quadraticBezierTo(79, 22, 86, 39)
          ..quadraticBezierTo(70, 34, 63, 39)
          ..quadraticBezierTo(53, 30, 44, 39)
          ..quadraticBezierTo(38, 34, 34, 42)
          ..close(),
        style.hairColor,
      );
    }

    // Eyes: cheerful closed shape like the reference image.
    stroke(
      Path()
        ..moveTo(43, 58)
        ..quadraticBezierTo(48, 53, 53, 58),
      style.hairColor,
      2.5,
    );
    stroke(
      Path()
        ..moveTo(67, 58)
        ..quadraticBezierTo(72, 53, 77, 58),
      style.hairColor,
      2.5,
    );

    // Cheeks.
    oval(39, 64, 10, 5, cheek.withValues(alpha: 0.70));
    oval(71, 64, 10, 5, cheek.withValues(alpha: 0.70));

    // Happy mouth.
    path(
      Path()
        ..moveTo(50, 66)
        ..quadraticBezierTo(60, 74, 70, 66)
        ..quadraticBezierTo(68, 79, 60, 80)
        ..quadraticBezierTo(52, 79, 50, 66)
        ..close(),
      mouth,
    );
    oval(56, 73, 8, 4, const Color(0xFFFF8A88));

    // Headphones, inspired by the supplied reference image.
    stroke(
      Path()
        ..moveTo(29, 53)
        ..quadraticBezierTo(28, 18, 60, 18)
        ..quadraticBezierTo(92, 18, 91, 53),
      white.withValues(alpha: 0.92),
      5,
    );
    oval(23, 49, 10, 22, style.primary);
    oval(87, 49, 10, 22, style.primary);
    oval(25, 53, 5, 14, style.secondary);
    oval(90, 53, 5, 14, style.secondary);

    // Book in front, like the user's example.
    path(
      Path()
        ..moveTo(21, 91)
        ..quadraticBezierTo(40, 85, 60, 96)
        ..quadraticBezierTo(80, 85, 99, 91)
        ..lineTo(96, 112)
        ..quadraticBezierTo(77, 108, 60, 118)
        ..quadraticBezierTo(43, 108, 24, 112)
        ..close(),
      const Color(0xFFFFD052),
    );

    path(
      Path()
        ..moveTo(24, 88)
        ..quadraticBezierTo(42, 84, 60, 94)
        ..quadraticBezierTo(78, 84, 96, 88)
        ..lineTo(93, 107)
        ..quadraticBezierTo(77, 103, 60, 113)
        ..quadraticBezierTo(43, 103, 27, 107)
        ..close(),
      const Color(0xFFFFFBED),
    );

    stroke(
      Path()
        ..moveTo(60, 94)
        ..lineTo(60, 112),
      const Color(0xFFE5D6B3),
      1.4,
    );

    for (var i = 0; i < 2; i++) {
      final y = 94.0 + i * 5;

      stroke(
        Path()
          ..moveTo(32, y)
          ..quadraticBezierTo(44, y, 54, y + 4),
        const Color(0xFFD7C9AD),
        1.1,
      );

      stroke(
        Path()
          ..moveTo(66, y + 4)
          ..quadraticBezierTo(76, y, 88, y),
        const Color(0xFFD7C9AD),
        1.1,
      );
    }

    // Hands over the book.
    oval(17, 91, 17, 15, skin);
    oval(86, 91, 17, 15, skin);

    canvas.restore();
  }

  void _paintBoyHair({
    required Canvas canvas,
    required Paint paint,
    required Color color,
  }) {
    final path = Path()
      ..moveTo(31, 51)
      ..quadraticBezierTo(22, 27, 40, 20)
      ..quadraticBezierTo(49, 11, 59, 20)
      ..quadraticBezierTo(68, 9, 78, 18)
      ..quadraticBezierTo(92, 25, 88, 51)
      ..quadraticBezierTo(78, 37, 67, 37)
      ..quadraticBezierTo(54, 30, 45, 40)
      ..quadraticBezierTo(36, 36, 31, 51)
      ..close();

    canvas.drawPath(
      path,
      paint
        ..color = color
        ..style = PaintingStyle.fill,
    );
  }

  void _paintGirlHair({
    required Canvas canvas,
    required Paint paint,
    required Color color,
  }) {
    final backHair = Path()
      ..moveTo(26, 57)
      ..quadraticBezierTo(21, 22, 58, 16)
      ..quadraticBezierTo(95, 19, 93, 59)
      ..lineTo(90, 86)
      ..quadraticBezierTo(82, 75, 78, 59)
      ..quadraticBezierTo(60, 72, 42, 59)
      ..quadraticBezierTo(38, 76, 29, 86)
      ..close();

    canvas.drawPath(
      backHair,
      paint
        ..color = color
        ..style = PaintingStyle.fill,
    );

    canvas.drawOval(
      const Rect.fromLTWH(17, 52, 18, 31),
      paint
        ..color = color
        ..style = PaintingStyle.fill,
    );

    canvas.drawOval(
      const Rect.fromLTWH(85, 52, 18, 31),
      paint
        ..color = color
        ..style = PaintingStyle.fill,
    );
  }

  @override
  bool shouldRepaint(covariant _CartoonProfilePainter oldDelegate) {
    return oldDelegate.style != style ||
        oldDelegate.showSparkles != showSparkles;
  }
}
