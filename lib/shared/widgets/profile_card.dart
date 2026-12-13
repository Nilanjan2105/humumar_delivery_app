import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../features/delivery/domain/delivery_models.dart';
import 'delivery_rider_illustration.dart';
import 'status_badge.dart';

/// Reusable Delivery Partner profile card + 3-column stats strip:
/// - Avatar, Partner Name, +91 Mobile, Verified Partner badge, Online toggle
/// - 142 Deliveries | 4.8 Rating | ₹4,250 Earnings
class ProfileCard extends StatelessWidget {
  const ProfileCard({
    super.key,
    required this.user,
    required this.stats,
    required this.accountStatus,
    required this.onEditTap,
    required this.onToggleOnline,
  });

  final DeliveryPartnerUser user;
  final DeliveryStats stats;
  final OverallAccountStatus accountStatus;
  final VoidCallback onEditTap;
  final VoidCallback onToggleOnline;

  String _formatRupees(int amount) {
    final s = amount.toString();
    if (s.length <= 3) return '₹$s';
    final head = s.substring(0, s.length - 3);
    final tail = s.substring(s.length - 3);
    return '₹$head,$tail';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Header Identity Card
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerLowest,
            borderRadius: AppDimensions.roundedXl,
            border: Border.all(color: AppColors.borderLight),
            boxShadow: AppDimensions.shadowCard,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Circular Rider Avatar
              Container(
                width: 66,
                height: 66,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.primaryFixed,
                    width: 2,
                  ),
                ),
                child: const ClipOval(
                  child: DeliveryRiderBustIllustration(),
                ),
              ),
              const SizedBox(width: 14),

              // Name, Phone, Verified & Online badges
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.fullname,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      user.mobile,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        StatusBadge.fromAccountStatus(accountStatus),
                        InkWell(
                          onTap: onToggleOnline,
                          borderRadius: AppDimensions.roundedFull,
                          child: StatusBadge(
                            label: stats.isOnline ? 'Online' : 'Offline',
                            showDot: true,
                            backgroundColor: stats.isOnline
                                ? AppColors.emeraldTint
                                : AppColors.surfaceContainerLow,
                            foregroundColor: stats.isOnline
                                ? AppColors.emeraldGreen
                                : AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 6),

              // Circular Edit Button (44px+ target)
              IconButton(
                onPressed: onEditTap,
                tooltip: 'Edit profile',
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.surfaceContainerLow,
                  minimumSize: const Size(44, 44),
                  shape: const CircleBorder(
                    side: BorderSide(color: AppColors.borderLight),
                  ),
                ),
                icon: const Icon(
                  Icons.edit_outlined,
                  size: 19,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // 3-Column Metrics Card (Earnings, Deliveries, Rating)
        Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerLowest,
            borderRadius: AppDimensions.roundedXl,
            border: Border.all(color: AppColors.borderLight),
            boxShadow: AppDimensions.shadowCard,
          ),
          child: Row(
            children: [
              Expanded(
                child: _StatMetric(
                  icon: Icons.account_balance_wallet_outlined,
                  iconColor: AppColors.secondaryContainer,
                  value: _formatRupees(stats.totalEarnings),
                  label: 'Earnings',
                ),
              ),
              Container(width: 1, height: 38, color: AppColors.borderLight),
              Expanded(
                child: _StatMetric(
                  icon: Icons.inventory_2_outlined,
                  iconColor: AppColors.primary,
                  value: '${stats.deliveries}',
                  label: 'Deliveries',
                ),
              ),
              Container(width: 1, height: 38, color: AppColors.borderLight),
              Expanded(
                child: _StatMetric(
                  icon: Icons.star_rounded,
                  iconColor: AppColors.secondary,
                  value: stats.rating.toStringAsFixed(1),
                  label: 'Rating',
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatMetric extends StatelessWidget {
  const _StatMetric({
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
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: iconColor, size: 22),
        const SizedBox(height: 4),
        Text(
          value,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}
