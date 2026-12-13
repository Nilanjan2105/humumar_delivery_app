import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../shared/widgets/delivery_bottom_nav.dart';
import '../../../shared/widgets/status_badge.dart';
import '../../delivery/presentation/providers/delivery_provider.dart';
import '../../profile/presentation/delivery_profile_screen.dart';

/// Authenticated 4-tab Delivery Partner Shell (`Home`, `Orders`, `Earnings`, `Profile`).
/// Defaults to tab index 3 (`Profile`) so the requested Profile screen is
/// immediately visible while keeping all 4 tabs interactive.
class DeliveryShellScreen extends ConsumerStatefulWidget {
  const DeliveryShellScreen({super.key, this.initialIndex = 3});

  final int initialIndex;

  @override
  ConsumerState<DeliveryShellScreen> createState() =>
      _DeliveryShellScreenState();
}

class _DeliveryShellScreenState extends ConsumerState<DeliveryShellScreen> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: IndexedStack(
        index: _currentIndex,
        children: [
          _RiderHomePreviewTab(
            onOpenProfile: () => setState(() => _currentIndex = 3),
          ),
          const _RiderOrdersPreviewTab(),
          const _RiderEarningsPreviewTab(),
          const DeliveryProfileScreen(),
        ],
      ),
      bottomNavigationBar: DeliveryBottomNav(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
      ),
    );
  }
}

class _RiderHomePreviewTab extends ConsumerWidget {
  const _RiderHomePreviewTab({required this.onOpenProfile});
  final VoidCallback onOpenProfile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(deliveryPartnerProvider);
    final notifier = ref.read(deliveryPartnerProvider.notifier);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'HUMUMAR RIDER',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    Text(
                      'Hello, ${state.user.fullname.split(' ').first}',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                  ],
                ),
                InkWell(
                  onTap: notifier.toggleOnlineStatus,
                  borderRadius: AppDimensions.roundedFull,
                  child: StatusBadge(
                    label: state.stats.isOnline ? 'Online' : 'Offline',
                    showDot: true,
                    backgroundColor: state.stats.isOnline
                        ? AppColors.emeraldTint
                        : AppColors.surfaceContainerLow,
                    foregroundColor: state.stats.isOnline
                        ? AppColors.emeraldGreen
                        : AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainerLowest,
                borderRadius: AppDimensions.roundedXl,
                border: Border.all(color: AppColors.borderLight),
                boxShadow: AppDimensions.shadowCard,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    state.stats.isOnline
                        ? 'Ready for incoming orders'
                        : 'You are currently offline',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Zone: ${state.user.cityLocation} • ${state.vehicle.vehicleType.label}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 14),
                  ElevatedButton(
                    onPressed: onOpenProfile,
                    child: const Text('Manage Partner Profile'),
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

class _RiderOrdersPreviewTab extends StatelessWidget {
  const _RiderOrdersPreviewTab();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.inventory_2_outlined,
                size: 52,
                color: AppColors.primary,
              ),
              const SizedBox(height: 12),
              Text(
                'Orders Queue',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 6),
              Text(
                'Incoming food, grocery & parcel assignments will appear here once you go online.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RiderEarningsPreviewTab extends ConsumerWidget {
  const _RiderEarningsPreviewTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(deliveryPartnerProvider);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Earnings Summary',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainerLowest,
                borderRadius: AppDimensions.roundedXl,
                border: Border.all(color: AppColors.borderLight),
                boxShadow: AppDimensions.shadowCard,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Total Payout Balance',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '₹${state.stats.totalEarnings}',
                    style: Theme.of(context).textTheme.displayMedium?.copyWith(
                          color: AppColors.emeraldGreen,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${state.stats.deliveries} deliveries completed • ${state.bankDetails.lastPayoutLabel}',
                    style: Theme.of(context).textTheme.bodySmall,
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
