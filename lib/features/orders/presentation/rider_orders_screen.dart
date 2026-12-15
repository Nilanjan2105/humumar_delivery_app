import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../shared/widgets/status_badge.dart';
import '../../notifications/presentation/providers/notifications_provider.dart';
import '../domain/rider_order_models.dart';
import 'providers/rider_orders_provider.dart';

class RiderOrdersScreen extends ConsumerStatefulWidget {
  const RiderOrdersScreen({super.key});

  @override
  ConsumerState<RiderOrdersScreen> createState() => _RiderOrdersScreenState();
}

class _RiderOrdersScreenState extends ConsumerState<RiderOrdersScreen> {
  int _selectedTab = 0; // 0: Active, 1: Completed, 2: Cancelled

  @override
  Widget build(BuildContext context) {
    final ordersState = ref.watch(riderOrdersProvider);
    final unreadCount =
        ref.watch(notificationsAndSupportProvider).unreadCount;

    final activeList = [
      ...ordersState.activeOrders,
      ...ordersState.incomingRequests,
    ];
    final completedList = ordersState.completedOrders;
    final cancelledList = ordersState.cancelledOrders;

    final displayed = _selectedTab == 0
        ? activeList
        : _selectedTab == 1
            ? completedList
            : cancelledList;

    final topPadding = MediaQuery.of(context).padding.top;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          // Crimson Header
          Container(
            width: double.infinity,
            color: AppColors.primary,
            padding: EdgeInsets.fromLTRB(20, topPadding + 14, 12, 16),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'HUMUMAR DELIVERIES',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: AppColors.secondary,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.0,
                            ),
                      ),
                      Text(
                        'Orders Management',
                        style:
                            Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => context.push('/notifications'),
                  constraints:
                      const BoxConstraints(minWidth: 44, minHeight: 44),
                  icon: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      const Icon(
                        Icons.notifications_none_rounded,
                        color: Colors.white,
                        size: 25,
                      ),
                      if (unreadCount > 0)
                        Positioned(
                          right: -2,
                          top: -2,
                          child: Container(
                            width: 15,
                            height: 15,
                            decoration: BoxDecoration(
                              color: AppColors.secondary,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.primary,
                                width: 1.5,
                              ),
                            ),
                            child: Center(
                              child: Text(
                                '$unreadCount',
                                style: const TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // 3-Tab Segmented Switcher (Active | Completed | Cancelled)
          Container(
            color: AppColors.surfaceContainerLowest,
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainerLow,
                borderRadius: AppDimensions.roundedFull,
                border: Border.all(color: AppColors.borderLight),
              ),
              child: Row(
                children: [
                  _TabPill(
                    label: 'Active (${activeList.length})',
                    selected: _selectedTab == 0,
                    onTap: () => setState(() => _selectedTab = 0),
                  ),
                  _TabPill(
                    label: 'Completed (${completedList.length})',
                    selected: _selectedTab == 1,
                    onTap: () => setState(() => _selectedTab = 1),
                  ),
                  _TabPill(
                    label: 'Cancelled (${cancelledList.length})',
                    selected: _selectedTab == 2,
                    onTap: () => setState(() => _selectedTab = 2),
                  ),
                ],
              ),
            ),
          ),
          const Divider(height: 1),

          Expanded(
            child: displayed.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(28),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 72,
                            height: 72,
                            decoration: const BoxDecoration(
                              color: AppColors.surfaceContainerLow,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.inventory_2_outlined,
                              size: 34,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            _selectedTab == 0
                                ? 'No Active Orders'
                                : _selectedTab == 1
                                    ? 'No Completed Orders Yet'
                                    : 'No Cancelled Orders',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Your delivery assignments and history will appear here.',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
                    itemCount: displayed.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final order = displayed[index];
                      return _RiderOrderCard(
                        order: order,
                        onOpenActive: () =>
                            context.push('/active-delivery', extra: order.id),
                        onViewDetails: () =>
                            _showOrderDetailsModal(context, order),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  void _showOrderDetailsModal(BuildContext context, RiderOrder order) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceContainerLowest,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '#${order.invoiceId}',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  _OrderStageBadge(stage: order.stage),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                '${order.vertical.label} Delivery • ${order.distanceKm} km (${order.itemCount} items)',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLow,
                  borderRadius: AppDimensions.roundedMd,
                  border: Border.all(color: AppColors.borderLight),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Pickup: ${order.merchantName}',
                      style: Theme.of(context)
                          .textTheme
                          .labelLarge
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    Text(
                      order.pickupAddress,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const Divider(height: 16),
                    Text(
                      'Drop: ${order.customerName}',
                      style: Theme.of(context)
                          .textTheme
                          .labelLarge
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    Text(
                      order.dropAddress,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.amberBg.withValues(alpha: 0.65),
                  borderRadius: AppDimensions.roundedMd,
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.checklist_rounded,
                      color: AppColors.amberText,
                      size: 19,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${order.vertical.handlingInstruction}${order.handlingNote.isNotEmpty ? " • ${order.handlingNote}" : ""}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Total Rider Payout',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text(
                    '₹${order.totalPayout.toStringAsFixed(0)}',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: AppColors.emeraldGreen,
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                ],
              ),
              if (order.cancellationReason != null) ...[
                const SizedBox(height: 10),
                Text(
                  'Cancellation Reason: ${order.cancellationReason}',
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: AppColors.error),
                ),
              ],
              const SizedBox(height: 18),
              if (order.stage.isActive ||
                  order.stage == RiderOrderStage.incomingRequest)
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    context.push('/active-delivery', extra: order.id);
                  },
                  child: const Text('Open Active Delivery View'),
                )
              else
                OutlinedButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: const Text('Close'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TabPill extends StatelessWidget {
  const _TabPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: AppDimensions.roundedFull,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : Colors.transparent,
            borderRadius: AppDimensions.roundedFull,
          ),
          child: Center(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: selected ? Colors.white : AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RiderOrderCard extends StatelessWidget {
  const _RiderOrderCard({
    required this.order,
    required this.onOpenActive,
    required this.onViewDetails,
  });

  final RiderOrder order;
  final VoidCallback onOpenActive;
  final VoidCallback onViewDetails;

  @override
  Widget build(BuildContext context) {
    final isActionable = order.stage.isActive ||
        order.stage == RiderOrderStage.incomingRequest;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: AppDimensions.roundedLg,
        border: Border.all(color: AppColors.borderLight),
        boxShadow: AppDimensions.shadowCard,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Flexible(
                      child: Text(
                        '#${order.invoiceId}',
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                    ),
                    const SizedBox(width: 6),
                    StatusBadge(
                      label: order.vertical.label,
                      backgroundColor: AppColors.tertiaryFixed,
                      foregroundColor: AppColors.tertiary,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _OrderStageBadge(stage: order.stage),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            '${order.merchantName} → ${order.customerName}',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 3),
          Text(
            '${order.pickupAddress}  •  ${order.dropAddress}',
            style: Theme.of(context).textTheme.bodySmall,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Wrap(
                  spacing: 10,
                  runSpacing: 2,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      'Payout: ₹${order.totalPayout.toStringAsFixed(0)}',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: AppColors.emeraldGreen,
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    Text(
                      '${order.distanceKm} km • ${order.itemCount} items',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              TextButton(
                onPressed: isActionable ? onOpenActive : onViewDetails,
                child: Text(
                  isActionable ? 'Track / Update →' : 'View Details',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _OrderStageBadge extends StatelessWidget {
  const _OrderStageBadge({required this.stage});
  final RiderOrderStage stage;

  @override
  Widget build(BuildContext context) {
    if (stage == RiderOrderStage.delivered) {
      return const StatusBadge(
        label: 'Delivered',
        backgroundColor: AppColors.emeraldTint,
        foregroundColor: AppColors.emeraldGreen,
      );
    }
    if (stage == RiderOrderStage.cancelled) {
      return const StatusBadge(
        label: 'Cancelled',
        backgroundColor: AppColors.errorContainer,
        foregroundColor: AppColors.error,
      );
    }
    if (stage == RiderOrderStage.incomingRequest) {
      return const StatusBadge(
        label: 'New Request',
        backgroundColor: AppColors.primaryFixed,
        foregroundColor: AppColors.primary,
      );
    }
    return StatusBadge(
      label: stage.label,
      backgroundColor: AppColors.amberBg,
      foregroundColor: AppColors.amberText,
    );
  }
}
