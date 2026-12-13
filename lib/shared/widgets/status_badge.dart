import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../features/delivery/domain/delivery_models.dart';

/// Reusable status pill badge for account verification, documents, and online status.
/// - Green (#16A34A): Verified / Online
/// - Amber: Under Review / Pending
/// - Red/Crimson: Rejected / Offline
class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
    this.icon,
    this.showDot = false,
  });

  factory StatusBadge.fromDocumentStatus(DocumentStatus status) {
    switch (status) {
      case DocumentStatus.verified:
        return const StatusBadge(
          label: 'Verified',
          backgroundColor: AppColors.emeraldTint,
          foregroundColor: AppColors.emeraldGreen,
          icon: Icons.verified_rounded,
        );
      case DocumentStatus.underReview:
      case DocumentStatus.uploading:
        return StatusBadge(
          label: status.label,
          backgroundColor: AppColors.amberBg,
          foregroundColor: AppColors.amberText,
          icon: Icons.hourglass_top_rounded,
        );
      case DocumentStatus.rejected:
        return const StatusBadge(
          label: 'Rejected',
          backgroundColor: AppColors.errorContainer,
          foregroundColor: AppColors.error,
          icon: Icons.error_outline_rounded,
        );
      case DocumentStatus.notUploaded:
        return const StatusBadge(
          label: 'Required',
          backgroundColor: AppColors.surfaceContainerLow,
          foregroundColor: AppColors.textSecondary,
        );
    }
  }

  factory StatusBadge.fromAccountStatus(OverallAccountStatus status) {
    switch (status) {
      case OverallAccountStatus.verified:
        return const StatusBadge(
          label: 'Verified Partner',
          backgroundColor: AppColors.emeraldTint,
          foregroundColor: AppColors.emeraldGreen,
          icon: Icons.verified_rounded,
        );
      case OverallAccountStatus.pending:
        return const StatusBadge(
          label: 'Pending Review',
          backgroundColor: AppColors.amberBg,
          foregroundColor: AppColors.amberText,
          icon: Icons.hourglass_top_rounded,
        );
      case OverallAccountStatus.rejected:
        return const StatusBadge(
          label: 'Action Needed',
          backgroundColor: AppColors.errorContainer,
          foregroundColor: AppColors.error,
          icon: Icons.warning_amber_rounded,
        );
    }
  }

  final String label;
  final Color backgroundColor;
  final Color foregroundColor;
  final IconData? icon;
  final bool showDot;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: AppDimensions.roundedFull,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showDot) ...[
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                color: foregroundColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 5),
          ] else if (icon != null) ...[
            Icon(icon, size: 13, color: foregroundColor),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: foregroundColor,
                  fontWeight: FontWeight.w700,
                  fontSize: 11.5,
                ),
          ),
        ],
      ),
    );
  }
}
