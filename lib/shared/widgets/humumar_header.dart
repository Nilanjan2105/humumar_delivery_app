import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import 'delivery_rider_illustration.dart';

/// Reusable curved crimson header (`HumumarHeader`) consistent with the
/// Humumar Merchant App, customized for Delivery Partners:
/// - Crimson Red (#E23744) curved banner
/// - Brand Yellow (#FFC107) "HUMUMAR" logo + golden swoosh
/// - Yellow pill badge labelled "DELIVERY PARTNER"
/// - Optional back button and compact delivery rider illustration
class HumumarHeader extends StatelessWidget {
  const HumumarHeader({
    super.key,
    this.showBackButton = false,
    this.showCornerRider = false,
    this.onBack,
    this.subtitle,
  });

  final bool showBackButton;
  final bool showCornerRider;
  final VoidCallback? onBack;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;

    return ClipPath(
      clipper: _CurvedBannerClipper(),
      child: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.primary,
              AppColors.primaryContainer,
            ],
          ),
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // Subtle ambient highlight circles
            Positioned(
              top: -40,
              right: -30,
              child: Container(
                width: 145,
                height: 145,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.06),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Positioned(
              bottom: -25,
              left: -30,
              child: Container(
                width: 110,
                height: 110,
                decoration: BoxDecoration(
                  color: AppColors.secondary.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
              ),
            ),

            // Optional compact delivery rider illustration in corner
            if (showCornerRider)
              const Positioned(
                right: 16,
                bottom: 24,
                child: SizedBox(
                  width: 78,
                  height: 70,
                  child: DeliveryRiderIllustration(compact: true),
                ),
              ),

            Padding(
              padding: EdgeInsets.fromLTRB(
                AppDimensions.margin,
                topPadding + 12,
                AppDimensions.margin,
                38,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    height: 32,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: showBackButton
                          ? IconButton(
                              onPressed: onBack ??
                                  () => Navigator.of(context).maybePop(),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(
                                minWidth: 44,
                                minHeight: 44,
                              ),
                              icon: const Icon(
                                Icons.arrow_back_rounded,
                                color: Colors.white,
                                size: 22,
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),
                  ),

                  Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'HUMUMAR',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.9,
                            height: 1.05,
                            color: AppColors.secondary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        SizedBox(
                          width: 120,
                          height: 8,
                          child: CustomPaint(painter: _GoldenSwooshPainter()),
                        ),
                        if (subtitle != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            subtitle!,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Colors.white.withValues(alpha: 0.92),
                            ),
                          ),
                        ],
                        const SizedBox(height: 10),

                        // Yellow Pill Labelled "DELIVERY PARTNER"
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.secondary,
                            borderRadius: AppDimensions.roundedFull,
                          ),
                          child: Text(
                            'DELIVERY PARTNER',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                              letterSpacing: 0.8,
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
    );
  }
}

class _CurvedBannerClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, size.height - 32);
    path.quadraticBezierTo(
      size.width / 2,
      size.height + 24,
      size.width,
      size.height - 32,
    );
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class _GoldenSwooshPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.secondary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round;

    final path = Path()
      ..moveTo(4, size.height * 0.75)
      ..quadraticBezierTo(
        size.width * 0.5,
        -size.height * 0.3,
        size.width - 4,
        size.height * 0.75,
      );

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
