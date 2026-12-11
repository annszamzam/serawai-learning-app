import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../data/models/category_model.dart';
import '../../../data/services/progress_service.dart';
import '../controllers/kategori_controller.dart';

class _Palette {
  static const blue = Color(0xFF0889EF);
  static const ink = Color(0xFF17213E);
  static const muted = Color(0xFF626D83);
  static const purple = Color(0xFF7650E9);
  static const orange = Color(0xFFB66B08);
  static const green = Color(0xFF237A36);
  static const yellow = Color(0xFFFFDB42);
  static const blueSoft = Color(0xFFEDF7FF);
  static const purpleSoft = Color(0xFFF2EFFF);
  static const orangeSoft = Color(0xFFFFF8EB);
  static const greenSoft = Color(0xFFE1F5E5);
  static const graySoft = Color(0xFFF5F6F8);
  static const outline = Color(0xFFE3E7EF);
}

TextStyle _type(double size, {Color color = _Palette.ink,
  FontWeight weight = FontWeight.w500, double height = 1.4}) =>
    GoogleFonts.poppins(fontSize: size, color: color,
      fontWeight: weight, height: height);

class KategoriView extends GetView<KategoriController> {
  const KategoriView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white24,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        foregroundColor: _Palette.ink,
        elevation: 0,
        titleSpacing: 4,
        title: Text('Tingkat Belajagh'.tr,
          style: _type(21, weight: FontWeight.w700)),
      ),
      body: SafeArea(
        top: false,
        child: Obx(() {
          if (controller.isLoading.value) return _buildLoading();
          if (controller.errorMessage.value.isNotEmpty) return _buildError();
          if (controller.categories.isEmpty) return _buildEmpty();
          return LayoutBuilder(builder: (context, constraints) {
            final inset = constraints.maxWidth < 380 ? 14.0 : 20.0;
            final horizontal = ((constraints.maxWidth - 560) / 2)
                .clamp(inset, double.infinity).toDouble();
            return RefreshIndicator(
              color: _Palette.blue,
              onRefresh: controller.loadData,
              child: ListView(
                key: const PageStorageKey<String>('kategori_level_scroll'),
                controller: controller.levelScrollController,
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics()),
                padding: EdgeInsets.fromLTRB(horizontal, 12, horizontal, 32),
                children: [
                  _buildProgressHeader(),
                  const SizedBox(height: 26),
                  _buildLevelSection(title: 'Pemula'.tr,
                    subtitle: 'Level 1–10 • Pilih jawaban'.tr,
                    minLevel: 1, maxLevel: 10, icon: Icons.eco_rounded,
                    accent: _Palette.blue, soft: _Palette.blueSoft),
                  const SizedBox(height: 26),
                  _buildLevelSection(title: 'Menengah'.tr,
                    subtitle: 'Level 11–20 • Tulis jawaban'.tr,
                    minLevel: 11, maxLevel: 20, icon: Icons.edit_note_rounded,
                    accent: _Palette.purple, soft: _Palette.purpleSoft),
                  const SizedBox(height: 26),
                  _buildLevelSection(title: 'Mahir'.tr,
                    subtitle: 'Level 21–30 • Tingkat lanjutan'.tr,
                    minLevel: 21, maxLevel: 30, icon: Icons.workspace_premium_rounded,
                    accent: _Palette.orange, soft: _Palette.orangeSoft),
                  const SizedBox(height: 22),
                  _buildFooter(),
                ],
              ),
            );
          });
        }),
      ),
    );
  }

  Widget _buildProgressHeader() {
    final current = controller.currentLevel.value;
    final unlocked = controller.highestUnlockedCategory.value;
    final userLevel = _capitalize(controller.userLevel.value).tr;
    final progress = (unlocked / ProgressService.maxLevel).clamp(0.0, 1.0).toDouble();
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(25),
        gradient: const LinearGradient(begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF087FEF), Color(0xFF00BDEB)]),
        boxShadow: [BoxShadow(color: _Palette.blue.withValues(alpha: .18),
          blurRadius: 16, offset: const Offset(0, 7))],
      ),
      child: Stack(children: [
        const Positioned.fill(child: IgnorePointer(child: CustomPaint(painter: _BubblePainter()))),
        Padding(padding: const EdgeInsets.all(18), child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Progres Belajagh'.tr, style: _type(13, color: Colors.white, weight: FontWeight.w600)),
                const SizedBox(height: 5),
                Text('Level @number'.trParams({'number': '$current'}),
                  style: _type(28, color: Colors.white, weight: FontWeight.w700, height: 1.15)),
                const SizedBox(height: 10),
                Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                  decoration: BoxDecoration(color: _Palette.yellow, borderRadius: BorderRadius.circular(14)),
                  child: Text('Tingkat @level'.trParams({'level': userLevel}),
                    style: _type(12, weight: FontWeight.w700))),
              ])),
              const SizedBox(width: 8),
              const SizedBox(width: 88, height: 96, child: CustomPaint(painter: _TrophyPainter())),
            ]),
            const SizedBox(height: 20),
            Row(children: [
              Expanded(child: Text('Progres Belajagh'.tr, style: _type(12, color: Colors.white, weight: FontWeight.w600))),
              Text('$unlocked / ${ProgressService.maxLevel}', style: _type(14, color: Colors.white, weight: FontWeight.w700)),
            ]),
            const SizedBox(height: 8),
            LinearProgressIndicator(value: progress, minHeight: 8,
              borderRadius: BorderRadius.circular(10),
              color: _Palette.yellow, backgroundColor: Colors.white.withValues(alpha: .35)),
            const SizedBox(height: 10),
            Text(unlocked >= ProgressService.maxLevel
              ? 'Semua tingkat lah tebukau.'.tr
              : 'Udimkah duau pantun batan mbukau tingkat berikutau.'.tr,
              style: _type(12, color: Colors.white, weight: FontWeight.w600)),
          ],
        )),
      ]),
    );
  }

  Widget _buildLevelSection({required String title, required String subtitle,
    required int minLevel, required int maxLevel, required IconData icon,
    required Color accent, required Color soft}) {
    final categories = controller.categoriesInRange(minLevel, maxLevel);
    if (categories.isEmpty) return const SizedBox.shrink();
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [
        Container(width: 46, height: 46,
          decoration: BoxDecoration(color: soft, borderRadius: BorderRadius.circular(15)),
          child: Icon(icon, color: accent, size: 25)),
        const SizedBox(width: 11),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: _type(20, weight: FontWeight.w700)),
          Text(subtitle, style: _type(12, color: _Palette.muted)),
        ])),
      ]),
      const SizedBox(height: 13),
      ...categories.map((category) => _buildLevelCard(category, accent, soft)),
    ]);
  }

  Widget _buildLevelCard(CategoryModel category, Color accent, Color soft) {
    final unlocked = controller.isUnlocked(category);
    final completed = controller.isCompleted(category);
    final current = controller.isCurrentLevel(category);
    final completedPantun = controller.completedPantunCount(category);
    final progress = controller.progressValue(category).clamp(0.0, 1.0).toDouble();
    final active = unlocked && current && !completed;
    final stateColor = completed ? _Palette.green : unlocked ? accent : _Palette.muted;
    final surface = completed ? _Palette.greenSoft : unlocked ? soft : _Palette.graySoft;
    return Padding(padding: const EdgeInsets.only(bottom: 10), child: Material(
      color: surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: active ? accent : _Palette.outline, width: active ? 1.5 : 1)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        // Keep original controller behavior, including feedback for locked levels.
        onTap: () => controller.openCategory(category),
        child: Padding(padding: const EdgeInsets.all(13), child: Row(children: [
          Container(width: 47, height: 47, alignment: Alignment.center,
            decoration: BoxDecoration(
              color: completed || active ? stateColor : Colors.white,
              borderRadius: BorderRadius.circular(15)),
            child: completed ? const Icon(Icons.check_rounded, color: Colors.white, size: 26)
              : FittedBox(fit: BoxFit.scaleDown, child: Text('${category.order}',
                style: _type(20, color: active ? Colors.white : stateColor, weight: FontWeight.w700)))),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(category.pantunTypeLabel.tr,
              style: _type(15, color: unlocked || completed ? _Palette.ink : _Palette.muted, weight: FontWeight.w700)),
            const SizedBox(height: 6),
            Wrap(spacing: 8, runSpacing: 5, crossAxisAlignment: WrapCrossAlignment.center, children: [
              _meta(category.isTextInput ? Icons.keyboard_alt_outlined : Icons.touch_app_outlined,
                category.isTextInput ? 'Tulis Jawaban'.tr : 'Pilih Jawaban'.tr),
              _meta(Icons.auto_stories_outlined, '$completedPantun/${category.totalPantun}'),
              _buildStatus(completed: completed, unlocked: unlocked, current: current, color: stateColor),
            ]),
            if (unlocked) ...[
              const SizedBox(height: 10),
              LinearProgressIndicator(value: progress, minHeight: 5,
                color: stateColor, backgroundColor: Colors.white,
                borderRadius: BorderRadius.circular(8)),
            ],
          ])),
          const SizedBox(width: 8),
          Icon(completed ? Icons.check_circle_rounded : unlocked ? Icons.chevron_right_rounded : Icons.lock_outline_rounded,
            color: stateColor, size: 22),
        ])),
      ),
    ));
  }

  Widget _meta(IconData icon, String label) => Row(mainAxisSize: MainAxisSize.min, children: [
    Icon(icon, size: 14, color: _Palette.muted),
    const SizedBox(width: 4),
    Flexible(child: Text(label, style: _type(11, color: _Palette.muted))),
  ]);

  Widget _buildStatus({required bool completed, required bool unlocked,
    required bool current, required Color color}) {
    final text = completed ? 'UDIM'.tr : current && unlocked ? 'SAAT NI'.tr : unlocked ? 'TEBUKAU'.tr : 'BELUM'.tr;
    return Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
      child: Text(text, style: _type(10, color: color, weight: FontWeight.w700)));
  }

  Widget _buildFooter() => Column(children: [
    const Icon(Icons.favorite_rounded, color: _Palette.purple, size: 20),
    const SizedBox(height: 5),
    Text('Baso daerah, warisan kitau.'.tr, textAlign: TextAlign.center, style: _type(14, weight: FontWeight.w700)),
    Text('Pantun Serawai • Bengkulu Selatan'.tr, textAlign: TextAlign.center, style: _type(11, color: _Palette.muted)),
  ]);

  Widget _buildLoading() => Center(child: Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisSize: MainAxisSize.min, children: [
    const CircularProgressIndicator(color: _Palette.blue),
    const SizedBox(height: 16),
    Text('Ngambik data belajagh...'.tr, textAlign: TextAlign.center, style: _type(14, color: _Palette.muted)),
  ])));

  Widget _buildEmpty() => RefreshIndicator(color: _Palette.blue, onRefresh: controller.loadData,
    child: ListView(physics: const AlwaysScrollableScrollPhysics(), padding: const EdgeInsets.all(24), children: [
      const SizedBox(height: 100),
      _stateCard(icon: Icons.auto_stories_rounded, color: _Palette.blue, surface: _Palette.blueSoft,
        title: 'Lum adau tingkat belajagh.'.tr),
    ]));

  Widget _buildError() => Center(child: SingleChildScrollView(padding: const EdgeInsets.all(24), child: _stateCard(
    icon: Icons.error_outline_rounded, color: const Color(0xFFB42318), surface: const Color(0xFFFFEEEC),
    title: 'Data lum pacak dibukau'.tr, description: controller.errorMessage.value.tr)));

  Widget _stateCard({required IconData icon, required Color color, required Color surface, required String title, String? description}) => Center(child: ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 420), child: Container(width: double.infinity,
      padding: const EdgeInsets.all(22), decoration: BoxDecoration(color: surface, borderRadius: BorderRadius.circular(24)),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 58, height: 58, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)), child: Icon(icon, color: color, size: 30)),
        const SizedBox(height: 15),
        Text(title, textAlign: TextAlign.center, style: _type(18, weight: FontWeight.w700)),
        if (description != null) ...[const SizedBox(height: 8), Text(description, textAlign: TextAlign.center, style: _type(13, color: _Palette.muted))],
        const SizedBox(height: 18),
        FilledButton.icon(onPressed: controller.loadData, icon: const Icon(Icons.refresh_rounded), label: Text('Cubau Lagi'.tr, style: _type(13, color: Colors.white, weight: FontWeight.w700)),
          style: FilledButton.styleFrom(backgroundColor: const Color(0xFF0875CC), foregroundColor: Colors.white,
            minimumSize: const Size(48, 48), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)))),
      ]),
    )));

  String _capitalize(String value) => value.isEmpty ? value : '${value[0].toUpperCase()}${value.substring(1).toLowerCase()}';
}

class _BubblePainter extends CustomPainter {
  const _BubblePainter();
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = Colors.white.withValues(alpha: .10);
    canvas.drawCircle(Offset(size.width * .95, 12), 52, p);
    canvas.drawCircle(Offset(size.width * .83, size.height * .94), 42, p);
  }
  @override
  bool shouldRepaint(covariant _BubblePainter oldDelegate) => false;
}

class _TrophyPainter extends CustomPainter {
  const _TrophyPainter();
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100, size.height / 110);
    final p = Paint()..isAntiAlias = true;
    canvas.drawCircle(const Offset(50, 54), 46, p..color = const Color(0x25FFFFFF));
    p..color = const Color(0xFFFFC43D)..style = PaintingStyle.stroke..strokeWidth = 7..strokeCap = StrokeCap.round;
    canvas.drawPath(Path()..moveTo(29, 28)..lineTo(13, 28)..quadraticBezierTo(10, 55, 34, 56), p);
    canvas.drawPath(Path()..moveTo(71, 28)..lineTo(87, 28)..quadraticBezierTo(90, 55, 66, 56), p);
    p..style = PaintingStyle.fill..color = const Color(0xFFF4A817);
    canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(44, 61, 12, 29), const Radius.circular(5)), p);
    final cup = Path()..moveTo(25, 20)..lineTo(75, 20)..lineTo(73, 43)..quadraticBezierTo(70, 67, 50, 71)..quadraticBezierTo(30, 67, 27, 43)..close();
    p.shader = const LinearGradient(colors: [Color(0xFFFFE88B), Color(0xFFFFB51B)]).createShader(const Rect.fromLTWH(25, 20, 50, 51));
    canvas.drawPath(cup, p);
    p.shader = null;
    canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(31, 86, 38, 11), const Radius.circular(5)), p..color = const Color(0xFFFFD45A));
    canvas.drawPath(Path()..moveTo(50, 30)..lineTo(55, 40)..lineTo(66, 41)..lineTo(58, 49)..lineTo(60, 60)..lineTo(50, 55)..lineTo(40, 60)..lineTo(42, 49)..lineTo(34, 41)..lineTo(45, 40)..close(), p..color = const Color(0xFFFFF5CD));
    canvas.restore();
  }
  @override
  bool shouldRepaint(covariant _TrophyPainter oldDelegate) => false;
}
