import 'dart:math' as math;

import 'package:flutter/cupertino.dart';

import '../theme/app_colors.dart';

enum CityScene {
  morningSkyline,
  rainyArcade,
  metroExit,
  alley,
  riverside,
  nightStreet,
}

class CityIllustration extends StatelessWidget {
  final CityScene scene;
  final double height;
  final double width;
  final BoxFit fit;

  const CityIllustration({
    super.key,
    required this.scene,
    this.height = 180,
    this.width = double.infinity,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: CustomPaint(
        painter: _CityPainter(scene: scene),
      ),
    );
  }
}

class _CityPainter extends CustomPainter {
  final CityScene scene;
  _CityPainter({required this.scene});

  @override
  void paint(Canvas canvas, Size size) {
    switch (scene) {
      case CityScene.morningSkyline:
        _paintMorning(canvas, size);
        break;
      case CityScene.rainyArcade:
        _paintRainyArcade(canvas, size);
        break;
      case CityScene.metroExit:
        _paintMetroExit(canvas, size);
        break;
      case CityScene.alley:
        _paintAlley(canvas, size);
        break;
      case CityScene.riverside:
        _paintRiverside(canvas, size);
        break;
      case CityScene.nightStreet:
        _paintNightStreet(canvas, size);
        break;
    }
  }

  // ───────────────────── shared helpers ─────────────────────

  void _paintSkyGradient(Canvas canvas, Size size, List<Color> colors) {
    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: colors,
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(
        Rect.fromLTWH(0, 0, size.width, size.height), paint);
  }

  void _paintSun(Canvas canvas, Size size, double dx, double dy, Color color,
      double radius) {
    final paint = Paint()..color = color.withValues(alpha: 0.55);
    canvas.drawCircle(Offset(size.width * dx, size.height * dy), radius, paint);
  }

  void _paintBuilding(Canvas canvas, Rect rect, Color color,
      {bool windows = true}) {
    final paint = Paint()..color = color;
    canvas.drawRect(rect, paint);
    if (!windows) return;
    final win = Paint()..color = AppColors.surface.withValues(alpha: 0.22);
    final cellW = 6.0;
    final cellH = 8.0;
    for (double y = rect.top + 8; y < rect.bottom - 8; y += cellH + 4) {
      for (double x = rect.left + 5;
          x < rect.right - 5;
          x += cellW + 4) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x, y, cellW, cellH),
            const Radius.circular(1.2),
          ),
          win,
        );
      }
    }
  }

  // ───────────────────── morning skyline ─────────────────────

  void _paintMorning(Canvas canvas, Size size) {
    _paintSkyGradient(canvas, size, [
      const Color(0xFFF7E8D6),
      const Color(0xFFEED1B6),
      const Color(0xFFE9B19A),
    ]);
    _paintSun(canvas, size, 0.78, 0.32, AppColors.sunsetOrange, 38);

    final base = size.height * 0.78;

    final back = AppColors.mistBlue.withValues(alpha: 0.42);
    _paintBuilding(canvas,
        Rect.fromLTWH(size.width * 0.05, base - 90, 60, 90), back,
        windows: false);
    _paintBuilding(canvas,
        Rect.fromLTWH(size.width * 0.20, base - 110, 70, 110), back,
        windows: false);
    _paintBuilding(canvas,
        Rect.fromLTWH(size.width * 0.40, base - 70, 55, 70), back,
        windows: false);
    _paintBuilding(canvas,
        Rect.fromLTWH(size.width * 0.60, base - 130, 75, 130), back,
        windows: false);
    _paintBuilding(canvas,
        Rect.fromLTWH(size.width * 0.80, base - 80, 65, 80), back,
        windows: false);

    // 101 silhouette
    final p101 = Paint()..color = AppColors.ink.withValues(alpha: 0.32);
    final tower = Path()
      ..moveTo(size.width * 0.50, base - 160)
      ..lineTo(size.width * 0.55, base - 160)
      ..lineTo(size.width * 0.55, base)
      ..lineTo(size.width * 0.50, base)
      ..close();
    canvas.drawPath(tower, p101);
    canvas.drawCircle(
        Offset(size.width * 0.525, base - 168), 6, p101);

    // foreground low buildings
    final fg = AppColors.primary.withValues(alpha: 0.65);
    _paintBuilding(
        canvas, Rect.fromLTWH(0, base - 40, size.width * 0.25, 40), fg);
    _paintBuilding(canvas,
        Rect.fromLTWH(size.width * 0.30, base - 60, size.width * 0.24, 60),
        AppColors.oldSign.withValues(alpha: 0.7));
    _paintBuilding(canvas,
        Rect.fromLTWH(size.width * 0.58, base - 50, size.width * 0.20, 50),
        AppColors.marketYellow.withValues(alpha: 0.65));
    _paintBuilding(canvas,
        Rect.fromLTWH(size.width * 0.82, base - 65, size.width * 0.18, 65),
        AppColors.dawnGreen.withValues(alpha: 0.85));

    // ground
    final ground = Paint()..color = AppColors.primarySoft.withValues(alpha: 0.6);
    canvas.drawRect(
        Rect.fromLTWH(0, base, size.width, size.height - base), ground);
  }

  // ───────────────────── rainy arcade ─────────────────────

  void _paintRainyArcade(Canvas canvas, Size size) {
    _paintSkyGradient(canvas, size, [
      const Color(0xFFD7DEE4),
      const Color(0xFFB6C9D6),
      const Color(0xFFA3B5C2),
    ]);

    // arcade ceiling
    final ceiling = Paint()..color = AppColors.ink.withValues(alpha: 0.45);
    canvas.drawRect(
        Rect.fromLTWH(0, 0, size.width, size.height * 0.18), ceiling);

    // arcade columns + ground
    final col = Paint()..color = AppColors.ink.withValues(alpha: 0.55);
    final ground = Paint()
      ..color = AppColors.ink.withValues(alpha: 0.25);
    canvas.drawRect(
        Rect.fromLTWH(0, size.height * 0.85, size.width, size.height * 0.15),
        ground);
    for (int i = 0; i < 4; i++) {
      final x = size.width * (0.08 + i * 0.30);
      canvas.drawRect(
          Rect.fromLTWH(x, size.height * 0.18, 14, size.height * 0.67), col);
    }

    // rain
    final rain = Paint()
      ..color = AppColors.surface.withValues(alpha: 0.55)
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;
    final rng = math.Random(7);
    for (int i = 0; i < 90; i++) {
      final x = rng.nextDouble() * size.width;
      final y = rng.nextDouble() * size.height * 0.7 + size.height * 0.05;
      canvas.drawLine(Offset(x, y), Offset(x - 2, y + 8), rain);
    }

    // little person under arcade
    final person = Paint()..color = AppColors.oldSign.withValues(alpha: 0.85);
    canvas.drawCircle(
        Offset(size.width * 0.52, size.height * 0.58), 6, person);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.52 - 6, size.height * 0.62, 12, 18),
        const Radius.circular(3),
      ),
      person,
    );
  }

  // ───────────────────── metro exit ─────────────────────

  void _paintMetroExit(Canvas canvas, Size size) {
    _paintSkyGradient(canvas, size, [
      const Color(0xFFEDDFD2),
      const Color(0xFFE1CDB8),
    ]);

    // sidewalk
    final sidewalk = Paint()
      ..color = AppColors.primaryLight.withValues(alpha: 0.45);
    canvas.drawRect(
        Rect.fromLTWH(0, size.height * 0.7, size.width, size.height * 0.3),
        sidewalk);

    // exit canopy (red MRT triangle)
    final canopyP = Paint()..color = AppColors.error.withValues(alpha: 0.85);
    final canopy = Path()
      ..moveTo(size.width * 0.30, size.height * 0.7)
      ..lineTo(size.width * 0.50, size.height * 0.30)
      ..lineTo(size.width * 0.70, size.height * 0.7)
      ..close();
    canvas.drawPath(canopy, canopyP);

    final stair = Paint()..color = AppColors.ink.withValues(alpha: 0.55);
    canvas.drawRect(
      Rect.fromLTWH(size.width * 0.36, size.height * 0.65,
          size.width * 0.28, size.height * 0.10),
      stair,
    );

    // sign
    final sign = Paint()..color = AppColors.surface;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.45, size.height * 0.50,
            size.width * 0.10, 14),
        const Radius.circular(2),
      ),
      sign,
    );

    // street lamp
    final lamp = Paint()..color = AppColors.ink.withValues(alpha: 0.7);
    canvas.drawRect(
      Rect.fromLTWH(size.width * 0.85, size.height * 0.30, 3, size.height * 0.45),
      lamp,
    );
    canvas.drawCircle(
      Offset(size.width * 0.82, size.height * 0.32),
      8,
      Paint()..color = AppColors.warning.withValues(alpha: 0.8),
    );
  }

  // ───────────────────── alley ─────────────────────

  void _paintAlley(Canvas canvas, Size size) {
    _paintSkyGradient(canvas, size, [
      const Color(0xFFE7DCCD),
      const Color(0xFFD4C2AB),
    ]);

    // perspective lines via tilted buildings
    final left = Paint()..color = AppColors.oldSign.withValues(alpha: 0.55);
    final right = Paint()..color = AppColors.marketYellow.withValues(alpha: 0.55);
    final leftPath = Path()
      ..moveTo(0, size.height)
      ..lineTo(0, size.height * 0.10)
      ..lineTo(size.width * 0.40, size.height * 0.45)
      ..lineTo(size.width * 0.40, size.height)
      ..close();
    final rightPath = Path()
      ..moveTo(size.width, size.height)
      ..lineTo(size.width, size.height * 0.10)
      ..lineTo(size.width * 0.60, size.height * 0.45)
      ..lineTo(size.width * 0.60, size.height)
      ..close();
    canvas.drawPath(leftPath, left);
    canvas.drawPath(rightPath, right);

    // signs hanging
    final s1 = Paint()..color = AppColors.error.withValues(alpha: 0.85);
    final s2 = Paint()..color = AppColors.success.withValues(alpha: 0.85);
    canvas.drawRect(
      Rect.fromLTWH(
          size.width * 0.10, size.height * 0.30, size.width * 0.18, 10),
      s1,
    );
    canvas.drawRect(
      Rect.fromLTWH(
          size.width * 0.72, size.height * 0.40, size.width * 0.16, 10),
      s2,
    );

    // ground vanishing path
    final ground = Paint()..color = AppColors.ink.withValues(alpha: 0.30);
    final gp = Path()
      ..moveTo(size.width * 0.40, size.height)
      ..lineTo(size.width * 0.45, size.height * 0.50)
      ..lineTo(size.width * 0.55, size.height * 0.50)
      ..lineTo(size.width * 0.60, size.height)
      ..close();
    canvas.drawPath(gp, ground);

    // a small cat silhouette
    final cat = Paint()..color = AppColors.ink.withValues(alpha: 0.65);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.46, size.height * 0.78, 14, 8),
        const Radius.circular(4),
      ),
      cat,
    );
    canvas.drawCircle(
        Offset(size.width * 0.46 + 14, size.height * 0.78 + 1), 3, cat);
  }

  // ───────────────────── riverside sunset ─────────────────────

  void _paintRiverside(Canvas canvas, Size size) {
    _paintSkyGradient(canvas, size, [
      const Color(0xFFF0CFB6),
      const Color(0xFFE9A77E),
      const Color(0xFFCD8B79),
    ]);

    _paintSun(canvas, size, 0.50, 0.45, AppColors.sunsetOrange, 30);

    // river horizon
    final river = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          AppColors.mistBlue.withValues(alpha: 0.75),
          AppColors.nightInk.withValues(alpha: 0.65),
        ],
      ).createShader(Rect.fromLTWH(0, size.height * 0.55, size.width,
          size.height * 0.45));
    canvas.drawRect(
        Rect.fromLTWH(0, size.height * 0.55, size.width, size.height * 0.45),
        river);

    // river reflection
    final reflect = Paint()
      ..color = AppColors.sunsetOrange.withValues(alpha: 0.55)
      ..strokeWidth = 2;
    for (int i = 0; i < 5; i++) {
      final y = size.height * (0.62 + i * 0.06);
      canvas.drawLine(
          Offset(size.width * 0.45, y), Offset(size.width * 0.55, y), reflect);
    }

    // distant skyline
    final far = Paint()..color = AppColors.ink.withValues(alpha: 0.4);
    final p = Path()..moveTo(0, size.height * 0.55);
    for (double x = 0; x <= size.width; x += 18) {
      final h = (math.sin(x * 0.12) + 1) * 8 + 8;
      p.lineTo(x, size.height * 0.55 - h);
    }
    p.lineTo(size.width, size.height * 0.55);
    p.close();
    canvas.drawPath(p, far);
  }

  // ───────────────────── night street ─────────────────────

  void _paintNightStreet(Canvas canvas, Size size) {
    _paintSkyGradient(canvas, size, [
      const Color(0xFF2D3344),
      const Color(0xFF454D63),
    ]);

    // distant building silhouette
    _paintBuilding(canvas,
        Rect.fromLTWH(0, size.height * 0.35, size.width, size.height * 0.55),
        const Color(0xFF1F2331),
        windows: false);

    // window lights
    final win = Paint()..color = AppColors.warning.withValues(alpha: 0.85);
    final rng = math.Random(11);
    for (int i = 0; i < 30; i++) {
      final x = rng.nextDouble() * size.width;
      final y = size.height * 0.42 + rng.nextDouble() * size.height * 0.40;
      canvas.drawRect(Rect.fromLTWH(x, y, 4, 6), win);
    }

    // 7-11-ish sign
    final signBg = Paint()..color = AppColors.surface;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.18, size.height * 0.55,
            size.width * 0.22, size.height * 0.10),
        const Radius.circular(4),
      ),
      signBg,
    );
    final stripe = Paint()..color = AppColors.error.withValues(alpha: 0.75);
    canvas.drawRect(
      Rect.fromLTWH(size.width * 0.18, size.height * 0.59,
          size.width * 0.22, size.height * 0.025),
      stripe,
    );

    // street lamp glow
    final glow = Paint()
      ..shader = RadialGradient(
        colors: [
          AppColors.warning.withValues(alpha: 0.45),
          AppColors.warning.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromCircle(
          center: Offset(size.width * 0.78, size.height * 0.50),
          radius: 70));
    canvas.drawCircle(
        Offset(size.width * 0.78, size.height * 0.50), 70, glow);
  }

  @override
  bool shouldRepaint(covariant _CityPainter oldDelegate) =>
      oldDelegate.scene != scene;
}
