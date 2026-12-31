import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../domain/models/app_models.dart';
import 'app_theme.dart';

class MedicalVectorIllustration extends StatelessWidget {
  const MedicalVectorIllustration({
    super.key,
    required this.kind,
    this.darkSurface = false,
  });

  final IllustrationKind kind;
  final bool darkSurface;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _MedicalVectorPainter(kind: kind, darkSurface: darkSurface),
      size: Size.infinite,
    );
  }
}

class _MedicalVectorPainter extends CustomPainter {
  const _MedicalVectorPainter({
    required this.kind,
    required this.darkSurface,
  });

  final IllustrationKind kind;
  final bool darkSurface;

  @override
  void paint(Canvas canvas, Size size) {
    final primary = darkSurface ? const Color(0xFF9EE6D9) : AppColors.primary;
    final softFill = darkSurface
        ? Colors.white.withValues(alpha: 0.08)
        : AppColors.sageTint;
    final accent = darkSurface ? const Color(0xFFF3C583) : AppColors.amber;
    final accentSoft = darkSurface
        ? const Color(0xFFF3C583).withValues(alpha: 0.16)
        : AppColors.amberTint;
    final stroke = Paint()
      ..color = primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.018
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final accentStroke = Paint()
      ..color = accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.018
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final fillSoft = Paint()..color = softFill;
    final fillAccentSoft = Paint()..color = accentSoft;
    final fillAccent = Paint()..color = accent;
    final fillPrimary = Paint()..color = primary;

    // Subtle organic ambient backdrop circles
    canvas.drawCircle(
      Offset(size.width * 0.25, size.height * 0.55),
      size.height * 0.34,
      fillSoft,
    );
    canvas.drawCircle(
      Offset(size.width * 0.74, size.height * 0.44),
      size.height * 0.28,
      fillAccentSoft,
    );

    switch (kind) {
      case IllustrationKind.circadian:
        _paintCircadian(
          canvas,
          size,
          stroke,
          accentStroke,
          fillSoft,
          fillAccentSoft,
          fillAccent,
        );
      case IllustrationKind.hormone:
        _paintHormoneScale(
          canvas,
          size,
          stroke,
          accentStroke,
          fillSoft,
          fillAccentSoft,
          fillPrimary,
          fillAccent,
        );
      case IllustrationKind.vascular:
        _paintVascularWave(
          canvas,
          size,
          stroke,
          accentStroke,
          fillSoft,
          fillAccent,
        );
      case IllustrationKind.shield:
        _paintShield(
          canvas,
          size,
          stroke,
          accentStroke,
          fillSoft,
          fillAccentSoft,
          fillAccent,
        );
      case IllustrationKind.mindBalance:
        _paintMindBalance(
          canvas,
          size,
          stroke,
          accentStroke,
          fillSoft,
          fillAccentSoft,
          fillAccent,
        );
      case IllustrationKind.cellCycle:
        _paintCellCycle(
          canvas,
          size,
          stroke,
          accentStroke,
          fillSoft,
          fillAccentSoft,
          fillPrimary,
          fillAccent,
        );
      case IllustrationKind.wellness:
        _paintWellnessSun(
          canvas,
          size,
          stroke,
          accentStroke,
          fillSoft,
          fillAccentSoft,
          fillAccent,
        );
      case IllustrationKind.clinicalCheck:
        _paintClinicalCheck(
          canvas,
          size,
          stroke,
          accentStroke,
          fillSoft,
          fillAccentSoft,
          fillPrimary,
          fillAccent,
        );
    }
  }

  void _paintCircadian(
    Canvas canvas,
    Size size,
    Paint stroke,
    Paint accentStroke,
    Paint fillSoft,
    Paint fillAccentSoft,
    Paint fillAccent,
  ) {
    final w = size.width;
    final h = size.height;

    // Axis
    final axisPaint = Paint()
      ..color = stroke.color.withValues(alpha: 0.35)
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(w * 0.14, h * 0.80), Offset(w * 0.88, h * 0.80), axisPaint);
    canvas.drawLine(Offset(w * 0.14, h * 0.20), Offset(w * 0.14, h * 0.80), axisPaint);

    // Circadian curve with shaded gradient area
    final curve = Path()
      ..moveTo(w * 0.16, h * 0.62)
      ..cubicTo(w * 0.26, h * 0.78, w * 0.36, h * 0.48, w * 0.48, h * 0.62)
      ..cubicTo(w * 0.60, h * 0.75, w * 0.66, h * 0.28, w * 0.76, h * 0.30)
      ..cubicTo(w * 0.82, h * 0.31, w * 0.85, h * 0.44, w * 0.87, h * 0.50);

    final area = Path.from(curve)
      ..lineTo(w * 0.87, h * 0.80)
      ..lineTo(w * 0.16, h * 0.80)
      ..close();
    canvas.drawPath(area, fillSoft);
    canvas.drawPath(curve, stroke..strokeWidth = 3.0);

    // Crescent moon (left)
    final moonCenter = Offset(w * 0.31, h * 0.30);
    final moonR = h * 0.11;
    final moonOuter = Path()
      ..addOval(Rect.fromCircle(center: moonCenter, radius: moonR));
    final moonCut = Path()
      ..addOval(
        Rect.fromCircle(
          center: Offset(moonCenter.dx + moonR * 0.42, moonCenter.dy - moonR * 0.18),
          radius: moonR * 0.86,
        ),
      );
    final crescent = Path.combine(PathOperation.difference, moonOuter, moonCut);
    canvas.drawPath(crescent, fillSoft);
    canvas.drawPath(crescent, stroke..strokeWidth = 2.2);

    // Rising sun (right peak)
    final sunCenter = Offset(w * 0.76, h * 0.24);
    final sunR = h * 0.085;
    canvas.drawCircle(sunCenter, sunR * 1.45, fillAccentSoft);
    canvas.drawCircle(sunCenter, sunR, fillAccent);
    for (var i = 0; i < 8; i++) {
      final angle = i * math.pi / 4;
      final p1 = Offset(
        sunCenter.dx + math.cos(angle) * sunR * 1.35,
        sunCenter.dy + math.sin(angle) * sunR * 1.35,
      );
      final p2 = Offset(
        sunCenter.dx + math.cos(angle) * sunR * 1.75,
        sunCenter.dy + math.sin(angle) * sunR * 1.75,
      );
      canvas.drawLine(p1, p2, accentStroke..strokeWidth = 2.0);
    }

    // Peak highlight dot
    canvas.drawCircle(Offset(w * 0.76, h * 0.30), 5.5, fillAccent);
  }

  void _paintHormoneScale(
    Canvas canvas,
    Size size,
    Paint stroke,
    Paint accentStroke,
    Paint fillSoft,
    Paint fillAccentSoft,
    Paint fillPrimary,
    Paint fillAccent,
  ) {
    final cx = size.width * 0.5;
    final h = size.height;

    // Base & pillar
    canvas.drawLine(Offset(cx, h * 0.22), Offset(cx, h * 0.80), stroke..strokeWidth = 3.0);
    canvas.drawLine(Offset(cx - size.width * 0.14, h * 0.80), Offset(cx + size.width * 0.14, h * 0.80), stroke..strokeWidth = 3.4);

    // Beam
    final leftPivot = Offset(cx - size.width * 0.26, h * 0.30);
    final rightPivot = Offset(cx + size.width * 0.26, h * 0.30);
    canvas.drawLine(leftPivot, rightPivot, stroke..strokeWidth = 3.0);
    canvas.drawCircle(Offset(cx, h * 0.30), 6.5, fillAccent);

    // Left pan (benzene-like hormone ring)
    canvas.drawLine(leftPivot, Offset(leftPivot.dx - 24, h * 0.58), stroke..strokeWidth = 1.8);
    canvas.drawLine(leftPivot, Offset(leftPivot.dx + 24, h * 0.58), stroke..strokeWidth = 1.8);
    final leftPan = Path()
      ..moveTo(leftPivot.dx - 28, h * 0.58)
      ..arcToPoint(Offset(leftPivot.dx + 28, h * 0.58), radius: const Radius.circular(32), clockwise: false)
      ..close();
    canvas.drawPath(leftPan, fillSoft);
    canvas.drawPath(leftPan, stroke..strokeWidth = 2.2);

    // Tiny hexagon molecule
    _drawHexagon(canvas, Offset(leftPivot.dx, h * 0.49), 11, stroke..strokeWidth = 2.0);

    // Right pan (molecular dots)
    canvas.drawLine(rightPivot, Offset(rightPivot.dx - 24, h * 0.58), accentStroke..strokeWidth = 1.8);
    canvas.drawLine(rightPivot, Offset(rightPivot.dx + 24, h * 0.58), accentStroke..strokeWidth = 1.8);
    final rightPan = Path()
      ..moveTo(rightPivot.dx - 28, h * 0.58)
      ..arcToPoint(Offset(rightPivot.dx + 28, h * 0.58), radius: const Radius.circular(32), clockwise: false)
      ..close();
    canvas.drawPath(rightPan, fillAccentSoft);
    canvas.drawPath(rightPan, accentStroke..strokeWidth = 2.2);

    canvas.drawCircle(Offset(rightPivot.dx - 8, h * 0.50), 4.5, fillAccent);
    canvas.drawCircle(Offset(rightPivot.dx + 8, h * 0.46), 5.5, fillPrimary);
    canvas.drawLine(
      Offset(rightPivot.dx - 4, h * 0.49),
      Offset(rightPivot.dx + 4, h * 0.47),
      stroke..strokeWidth = 1.8,
    );
  }

  void _paintVascularWave(
    Canvas canvas,
    Size size,
    Paint stroke,
    Paint accentStroke,
    Paint fillSoft,
    Paint fillAccent,
  ) {
    final w = size.width;
    final h = size.height;

    // Outer smooth circle emblem
    canvas.drawCircle(Offset(w * 0.5, h * 0.5), h * 0.36, fillSoft);
    canvas.drawCircle(Offset(w * 0.5, h * 0.5), h * 0.36, stroke..strokeWidth = 2.4);

    // Clinical pulse ECG / blood-flow line
    final pulse = Path()
      ..moveTo(w * 0.16, h * 0.52)
      ..lineTo(w * 0.34, h * 0.52)
      ..lineTo(w * 0.41, h * 0.30)
      ..lineTo(w * 0.49, h * 0.70)
      ..lineTo(w * 0.57, h * 0.38)
      ..lineTo(w * 0.64, h * 0.52)
      ..lineTo(w * 0.84, h * 0.52);

    canvas.drawPath(pulse, stroke..strokeWidth = 3.2);

    // Oxygen accent bubbles
    canvas.drawCircle(Offset(w * 0.72, h * 0.30), 7, fillAccent);
    canvas.drawCircle(Offset(w * 0.79, h * 0.37), 4.5, fillAccent);
    canvas.drawCircle(Offset(w * 0.25, h * 0.36), 5, accentStroke..strokeWidth = 2.2);
  }

  void _paintShield(
    Canvas canvas,
    Size size,
    Paint stroke,
    Paint accentStroke,
    Paint fillSoft,
    Paint fillAccentSoft,
    Paint fillAccent,
  ) {
    final cx = size.width * 0.5;
    final h = size.height;

    final shield = Path()
      ..moveTo(cx, h * 0.16)
      ..lineTo(cx + size.width * 0.22, h * 0.26)
      ..quadraticBezierTo(cx + size.width * 0.22, h * 0.62, cx, h * 0.84)
      ..quadraticBezierTo(cx - size.width * 0.22, h * 0.62, cx - size.width * 0.22, h * 0.26)
      ..close();

    canvas.drawPath(shield, fillSoft);
    canvas.drawPath(shield, stroke..strokeWidth = 3.0);

    // Medical cross + checkmark accent
    canvas.drawCircle(Offset(cx, h * 0.49), h * 0.15, fillAccentSoft);
    final check = Path()
      ..moveTo(cx - 16, h * 0.49)
      ..lineTo(cx - 4, h * 0.57)
      ..lineTo(cx + 18, h * 0.40);
    canvas.drawPath(check, accentStroke..strokeWidth = 3.6);

    // Sparkle dots
    canvas.drawCircle(Offset(cx + size.width * 0.28, h * 0.25), 4.5, fillAccent);
    canvas.drawCircle(Offset(cx - size.width * 0.29, h * 0.60), 4.0, fillAccent);
  }

  void _paintMindBalance(
    Canvas canvas,
    Size size,
    Paint stroke,
    Paint accentStroke,
    Paint fillSoft,
    Paint fillAccentSoft,
    Paint fillAccent,
  ) {
    final w = size.width;
    final h = size.height;

    // Two interlocking harmony circles (Mind & Body connection)
    final c1 = Offset(w * 0.40, h * 0.50);
    final c2 = Offset(w * 0.60, h * 0.50);
    final r = h * 0.29;

    canvas.drawCircle(c1, r, fillSoft);
    canvas.drawCircle(c2, r, fillAccentSoft);
    canvas.drawCircle(c1, r, stroke..strokeWidth = 2.6);
    canvas.drawCircle(c2, r, accentStroke..strokeWidth = 2.6);

    // Center neural calm sine wave
    final wave = Path()
      ..moveTo(w * 0.24, h * 0.50)
      ..quadraticBezierTo(w * 0.37, h * 0.34, w * 0.50, h * 0.50)
      ..quadraticBezierTo(w * 0.63, h * 0.66, w * 0.76, h * 0.50);
    canvas.drawPath(wave, stroke..strokeWidth = 3.0);
    canvas.drawCircle(Offset(w * 0.50, h * 0.50), 6, fillAccent);
  }

  void _paintCellCycle(
    Canvas canvas,
    Size size,
    Paint stroke,
    Paint accentStroke,
    Paint fillSoft,
    Paint fillAccentSoft,
    Paint fillPrimary,
    Paint fillAccent,
  ) {
    final cx = size.width * 0.5;
    final cy = size.height * 0.5;
    final r = size.height * 0.32;

    canvas.drawCircle(Offset(cx, cy), r, fillSoft);
    canvas.drawArc(
      Rect.fromCircle(center: Offset(cx, cy), radius: r),
      -math.pi * 0.75,
      math.pi * 1.2,
      false,
      stroke..strokeWidth = 3.2,
    );
    canvas.drawArc(
      Rect.fromCircle(center: Offset(cx, cy), radius: r),
      math.pi * 0.6,
      math.pi * 0.55,
      false,
      accentStroke..strokeWidth = 3.2,
    );

    canvas.drawCircle(Offset(cx, cy), r * 0.42, fillAccentSoft);
    canvas.drawCircle(Offset(cx, cy), r * 0.16, fillPrimary);

    // Orbital phase nodes
    for (final angle in [-math.pi * 0.2, math.pi * 0.65, math.pi * 1.25]) {
      final p = Offset(cx + math.cos(angle) * r, cy + math.sin(angle) * r);
      canvas.drawCircle(p, 6.5, fillAccent);
    }
  }

  void _paintWellnessSun(
    Canvas canvas,
    Size size,
    Paint stroke,
    Paint accentStroke,
    Paint fillSoft,
    Paint fillAccentSoft,
    Paint fillAccent,
  ) {
    final cx = size.width * 0.5;
    final h = size.height;

    // Botanical leaf pair + rising warmth sun
    canvas.drawCircle(Offset(cx, h * 0.40), h * 0.16, fillAccentSoft);
    canvas.drawCircle(Offset(cx, h * 0.40), h * 0.10, fillAccent);

    // Left leaf
    final leftLeaf = Path()
      ..moveTo(cx, h * 0.78)
      ..quadraticBezierTo(cx - 56, h * 0.68, cx - 44, h * 0.44)
      ..quadraticBezierTo(cx - 10, h * 0.48, cx, h * 0.78);
    canvas.drawPath(leftLeaf, fillSoft);
    canvas.drawPath(leftLeaf, stroke..strokeWidth = 2.6);

    // Right leaf
    final rightLeaf = Path()
      ..moveTo(cx, h * 0.78)
      ..quadraticBezierTo(cx + 56, h * 0.68, cx + 44, h * 0.44)
      ..quadraticBezierTo(cx + 10, h * 0.48, cx, h * 0.78);
    canvas.drawPath(rightLeaf, fillSoft);
    canvas.drawPath(rightLeaf, stroke..strokeWidth = 2.6);

    // Stem
    canvas.drawLine(Offset(cx, h * 0.54), Offset(cx, h * 0.84), stroke..strokeWidth = 2.8);
  }

  void _paintClinicalCheck(
    Canvas canvas,
    Size size,
    Paint stroke,
    Paint accentStroke,
    Paint fillSoft,
    Paint fillAccentSoft,
    Paint fillPrimary,
    Paint fillAccent,
  ) {
    final cx = size.width * 0.5;
    final h = size.height;

    // Minimalist clinical clipboard / journal card
    final rect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(cx, h * 0.52),
        width: size.width * 0.40,
        height: h * 0.64,
      ),
      const Radius.circular(14),
    );
    canvas.drawRRect(rect, fillSoft);
    canvas.drawRRect(rect, stroke..strokeWidth = 2.6);

    // Top clip pill
    final clipRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(cx, h * 0.20), width: size.width * 0.16, height: h * 0.10),
      const Radius.circular(8),
    );
    canvas.drawRRect(clipRect, fillAccentSoft);
    canvas.drawRRect(clipRect, accentStroke..strokeWidth = 2.2);

    // 3 clinical checklist lines
    for (var i = 0; i < 3; i++) {
      final y = h * (0.38 + i * 0.14);
      canvas.drawCircle(Offset(cx - size.width * 0.11, y), 4.5, i == 0 ? fillAccent : fillPrimary);
      canvas.drawLine(
        Offset(cx - size.width * 0.05, y),
        Offset(cx + size.width * 0.12, y),
        stroke..strokeWidth = 2.4,
      );
    }
  }

  void _drawHexagon(Canvas canvas, Offset center, double radius, Paint paint) {
    final path = Path();
    for (var i = 0; i < 6; i++) {
      final angle = (math.pi / 3) * i - math.pi / 6;
      final point = Offset(
        center.dx + radius * math.cos(angle),
        center.dy + radius * math.sin(angle),
      );
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _MedicalVectorPainter oldDelegate) =>
      oldDelegate.kind != kind || oldDelegate.darkSurface != darkSurface;
}
