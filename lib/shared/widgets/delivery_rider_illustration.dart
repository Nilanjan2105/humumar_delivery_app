import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

/// Vector illustrations for the Delivery Partner App:
/// 1. [DeliveryRiderIllustration] (full hero): Red scooter + rider with 'H'
///    delivery bag, dashed route to a crimson location pin, subtle skyline & trees.
/// 2. [DeliveryRiderBustIllustration] (compact): Friendly rider bust in
///    red 'H' cap & uniform for Create Account header and avatar upload preview.
class DeliveryRiderIllustration extends StatelessWidget {
  const DeliveryRiderIllustration({
    super.key,
    this.compact = false,
  });

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _ScooterRiderPainter(compact: compact),
      size: Size.infinite,
    );
  }
}

class DeliveryRiderBustIllustration extends StatelessWidget {
  const DeliveryRiderBustIllustration({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _RiderBustPainter(),
      size: Size.infinite,
    );
  }
}

class _ScooterRiderPainter extends CustomPainter {
  _ScooterRiderPainter({required this.compact});
  final bool compact;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    if (!compact) {
      // Soft city skyline silhouettes
      final skyPaint = Paint()..color = const Color(0xFFF3ECE8);
      final buildings = [
        Rect.fromLTWH(w * 0.05, h * 0.24, w * 0.11, h * 0.64),
        Rect.fromLTWH(w * 0.15, h * 0.14, w * 0.10, h * 0.74),
        Rect.fromLTWH(w * 0.74, h * 0.18, w * 0.11, h * 0.70),
        Rect.fromLTWH(w * 0.84, h * 0.28, w * 0.11, h * 0.60),
      ];
      for (final b in buildings) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(b, const Radius.circular(4)),
          skyPaint,
        );
      }

      // Trees on left & right
      _drawTree(canvas, Offset(w * 0.09, h * 0.68), h * 0.16);
      _drawTree(canvas, Offset(w * 0.90, h * 0.66), h * 0.18);

      // Ground strip
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.04, h * 0.86, w * 0.92, h * 0.06),
          const Radius.circular(6),
        ),
        Paint()..color = const Color(0xFFEFE6E2),
      );

      // Location Pin on top-right + dashed route arc
      final pinCenter = Offset(w * 0.80, h * 0.22);
      final pinR = h * 0.095;
      final pinPath = Path()
        ..moveTo(pinCenter.dx, pinCenter.dy + pinR * 1.7)
        ..quadraticBezierTo(
          pinCenter.dx - pinR * 1.15,
          pinCenter.dy + pinR * 0.45,
          pinCenter.dx - pinR,
          pinCenter.dy,
        )
        ..arcToPoint(
          Offset(pinCenter.dx + pinR, pinCenter.dy),
          radius: Radius.circular(pinR),
        )
        ..quadraticBezierTo(
          pinCenter.dx + pinR * 1.15,
          pinCenter.dy + pinR * 0.45,
          pinCenter.dx,
          pinCenter.dy + pinR * 1.7,
        )
        ..close();
      canvas.drawPath(pinPath, Paint()..color = AppColors.primary);
      canvas.drawCircle(pinCenter, pinR * 0.42, Paint()..color = Colors.white);

      // Dashed route curve from scooter to pin
      final dashPaint = Paint()
        ..color = AppColors.primary.withValues(alpha: 0.45)
        ..strokeWidth = 1.8
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;
      for (double t = 0.05; t < 0.92; t += 0.14) {
        final p1 = _quadPoint(
          Offset(w * 0.56, h * 0.45),
          Offset(w * 0.68, h * 0.50),
          Offset(w * 0.77, h * 0.34),
          t,
        );
        final p2 = _quadPoint(
          Offset(w * 0.56, h * 0.45),
          Offset(w * 0.68, h * 0.50),
          Offset(w * 0.77, h * 0.34),
          (t + 0.07).clamp(0.0, 1.0),
        );
        canvas.drawLine(p1, p2, dashPaint);
      }
    }

    // Scooter + Rider bounding region
    final cx = w * 0.46;
    final groundY = compact ? h * 0.90 : h * 0.86;
    final scale = compact ? h * 0.95 : h * 0.88;

    // Wheels
    final wheelR = scale * 0.13;
    final rearWheel = Offset(cx - scale * 0.25, groundY - wheelR);
    final frontWheel = Offset(cx + scale * 0.26, groundY - wheelR);
    for (final c in [rearWheel, frontWheel]) {
      canvas.drawCircle(c, wheelR, Paint()..color = const Color(0xFF232323));
      canvas.drawCircle(c, wheelR * 0.52, Paint()..color = const Color(0xFFD6D6D6));
      canvas.drawCircle(c, wheelR * 0.22, Paint()..color = const Color(0xFF4B5563));
    }

    // Scooter Body
    final scooterBody = Path()
      ..moveTo(rearWheel.dx - wheelR * 0.5, rearWheel.dy - wheelR * 0.4)
      ..quadraticBezierTo(
        rearWheel.dx,
        rearWheel.dy - wheelR * 1.8,
        cx - scale * 0.05,
        groundY - scale * 0.28,
      )
      ..lineTo(cx + scale * 0.14, groundY - scale * 0.26)
      ..quadraticBezierTo(
        frontWheel.dx - wheelR * 0.2,
        groundY - scale * 0.52,
        frontWheel.dx + wheelR * 0.45,
        frontWheel.dy - wheelR * 0.2,
      )
      ..lineTo(frontWheel.dx - wheelR * 0.4, frontWheel.dy - wheelR * 0.1)
      ..lineTo(cx + scale * 0.10, groundY - wheelR * 0.55)
      ..lineTo(rearWheel.dx + wheelR * 0.4, rearWheel.dy - wheelR * 0.25)
      ..close();
    canvas.drawPath(scooterBody, Paint()..color = AppColors.primary);

    // Handlebar stem + headlight
    canvas.drawLine(
      Offset(frontWheel.dx - scale * 0.02, groundY - scale * 0.22),
      Offset(cx + scale * 0.18, groundY - scale * 0.56),
      Paint()
        ..color = const Color(0xFFAD1D2A)
        ..strokeWidth = scale * 0.055
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(
      Offset(cx + scale * 0.22, groundY - scale * 0.54),
      scale * 0.045,
      Paint()..color = AppColors.secondary,
    );

    // Seat
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          cx - scale * 0.18,
          groundY - scale * 0.34,
          scale * 0.26,
          scale * 0.07,
        ),
        const Radius.circular(6),
      ),
      Paint()..color = const Color(0xFF2B2B2B),
    );

    // Delivery Box ('H' Bag) on back of scooter
    final boxRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        cx - scale * 0.37,
        groundY - scale * 0.56,
        scale * 0.22,
        scale * 0.22,
      ),
      const Radius.circular(4),
    );
    canvas.drawRRect(boxRect, Paint()..color = const Color(0xFFC82333));
    canvas.drawRRect(
      boxRect,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.4)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
    // 'H' mark on delivery box
    final hPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;
    final bx = boxRect.left + boxRect.width * 0.32;
    final bx2 = boxRect.left + boxRect.width * 0.68;
    final by1 = boxRect.top + boxRect.height * 0.28;
    final by2 = boxRect.top + boxRect.height * 0.72;
    canvas.drawLine(Offset(bx, by1), Offset(bx, by2), hPaint);
    canvas.drawLine(Offset(bx2, by1), Offset(bx2, by2), hPaint);
    canvas.drawLine(
      Offset(bx, (by1 + by2) / 2),
      Offset(bx2, (by1 + by2) / 2),
      hPaint,
    );

    // Rider Legs & Shoes
    canvas.drawLine(
      Offset(cx - scale * 0.04, groundY - scale * 0.30),
      Offset(cx + scale * 0.08, groundY - scale * 0.20),
      Paint()
        ..color = const Color(0xFF1F2937)
        ..strokeWidth = scale * 0.075
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawLine(
      Offset(cx + scale * 0.08, groundY - scale * 0.20),
      Offset(cx + scale * 0.09, groundY - scale * 0.08),
      Paint()
        ..color = const Color(0xFF1F2937)
        ..strokeWidth = scale * 0.065
        ..strokeCap = StrokeCap.round,
    );

    // Rider Torso (Red Jacket)
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          cx - scale * 0.11,
          groundY - scale * 0.58,
          scale * 0.18,
          scale * 0.26,
        ),
        const Radius.circular(8),
      ),
      Paint()..color = AppColors.primary,
    );

    // Rider Arm reaching handlebar
    canvas.drawLine(
      Offset(cx + scale * 0.02, groundY - scale * 0.51),
      Offset(cx + scale * 0.17, groundY - scale * 0.55),
      Paint()
        ..color = const Color(0xFFC82333)
        ..strokeWidth = scale * 0.055
        ..strokeCap = StrokeCap.round,
    );

    // Rider Head + Red Helmet + Visor
    final headCenter = Offset(cx - scale * 0.01, groundY - scale * 0.67);
    canvas.drawCircle(
      headCenter,
      scale * 0.09,
      Paint()..color = const Color(0xFFF3C3A1),
    );
    // Helmet dome
    canvas.drawArc(
      Rect.fromCircle(center: headCenter, radius: scale * 0.10),
      3.0,
      3.3,
      true,
      Paint()..color = AppColors.primary,
    );
    // Helmet visor accent
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          headCenter.dx + scale * 0.02,
          headCenter.dy - scale * 0.03,
          scale * 0.08,
          scale * 0.04,
        ),
        const Radius.circular(3),
      ),
      Paint()..color = const Color(0xFF374151),
    );
  }

  void _drawTree(Canvas canvas, Offset center, double radius) {
    canvas.drawRect(
      Rect.fromLTWH(center.dx - 3, center.dy, 6, radius * 1.1),
      Paint()..color = const Color(0xFF8D6E63),
    );
    canvas.drawCircle(
      center,
      radius * 0.72,
      Paint()..color = const Color(0xFF65A35D),
    );
  }

  Offset _quadPoint(Offset p0, Offset p1, Offset p2, double t) {
    final u = 1 - t;
    return Offset(
      u * u * p0.dx + 2 * u * t * p1.dx + t * t * p2.dx,
      u * u * p0.dy + 2 * u * t * p1.dy + t * t * p2.dy,
    );
  }

  @override
  bool shouldRepaint(covariant _ScooterRiderPainter oldDelegate) =>
      oldDelegate.compact != compact;
}

class _RiderBustPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;

    // Soft pink circle backdrop
    canvas.drawCircle(
      Offset(cx, h / 2),
      w * 0.46,
      Paint()..color = AppColors.primaryFixed,
    );

    // Shoulders / Red Jersey
    final shirtPath = Path()
      ..moveTo(w * 0.20, h * 0.90)
      ..quadraticBezierTo(w * 0.50, h * 0.62, w * 0.80, h * 0.90)
      ..close();
    canvas.drawPath(shirtPath, Paint()..color = AppColors.primary);

    // Neck & Face
    canvas.drawCircle(
      Offset(cx, h * 0.44),
      w * 0.17,
      Paint()..color = const Color(0xFFF3C3A1),
    );

    // Red Delivery Cap
    canvas.drawArc(
      Rect.fromCircle(center: Offset(cx, h * 0.39), radius: w * 0.185),
      3.14,
      3.14,
      true,
      Paint()..color = const Color(0xFFC82333),
    );
    // Cap brim
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.33, h * 0.36, w * 0.34, h * 0.055),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFFAD1D2A),
    );

    // Subtle smile & eyes
    final facePaint = Paint()..color = const Color(0xFF1F2937);
    canvas.drawCircle(Offset(cx - w * 0.055, h * 0.45), 2.0, facePaint);
    canvas.drawCircle(Offset(cx + w * 0.055, h * 0.45), 2.0, facePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
