import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../shared/widgets/delivery_rider_illustration.dart';
import '../../../shared/widgets/status_badge.dart';
import '../../delivery/presentation/providers/delivery_provider.dart';
import '../../earnings/presentation/providers/earnings_provider.dart';
import '../../notifications/presentation/providers/notifications_provider.dart';
import '../../orders/domain/rider_order_models.dart';
import '../../orders/presentation/providers/rider_orders_provider.dart';

class RiderHomeScreen extends ConsumerWidget {
  const RiderHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final partnerState = ref.watch(deliveryPartnerProvider);
    final partnerNotifier = ref.read(deliveryPartnerProvider.notifier);
    final ordersState = ref.watch(riderOrdersProvider);
    final ordersNotifier = ref.read(riderOrdersProvider.notifier);
    final notifState = ref.watch(notificationsAndSupportProvider);
    final breakdown = ref.watch(computedEarningsBreakdownProvider);

    final isOnline = partnerState.stats.isOnline;
    final incoming = ordersState.incomingRequests;
    final activeOrders = ordersState.activeOrders;
    final targetProgress =
        (ordersState.todayCompletedCount / ordersState.dailyTargetGoal)
            .clamp(0.0, 1.0);
    final remainingForBonus =
        (ordersState.dailyTargetGoal - ordersState.todayCompletedCount)
            .clamp(0, ordersState.dailyTargetGoal);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          // Top Crimson Brand & Rider Header
          _RiderHomeHeader(
            riderName: partnerState.user.fullname,
            location: partnerState.user.cityLocation,
            unreadCount: notifState.unreadCount,
            onNotificationTap: () => context.push('/notifications'),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Online / Offline Duty Toggle Card
                  _DutyStatusBanner(
                    isOnline: isOnline,
                    hasActiveDelivery: activeOrders.isNotEmpty,
                    onToggle: () {
                      if (isOnline && activeOrders.isNotEmpty) {
                        showDialog<void>(
                          context: context,
                          builder: (dlgCtx) => AlertDialog(
                            backgroundColor: AppColors.surfaceContainerLowest,
                            shape: RoundedRectangleBorder(
                              borderRadius: AppDimensions.roundedLg,
                              side: const BorderSide(
                                color: AppColors.borderLight,
                              ),
                            ),
                            title: const Text('Active Delivery in Progress'),
                            content: const Text(
                              'You have an ongoing delivery. Complete your active order or pause new incoming requests?',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.of(dlgCtx).pop(),
                                child: const Text('Stay Online'),
                              ),
                              ElevatedButton(
                                onPressed: () {
                                  Navigator.of(dlgCtx).pop();
                                  partnerNotifier.toggleOnlineStatus();
                                },
                                child: const Text('Go Offline'),
                              ),
                            ],
                          ),
                        );
                      } else {
                        partnerNotifier.toggleOnlineStatus();
                      }
                    },
                  ),

                  const SizedBox(height: 14),

                  // Active Delivery Banner (if rider has an ongoing order)
                  if (activeOrders.isNotEmpty) ...[
                    _ActiveTripCard(
                      order: activeOrders.first,
                      onResume: () => context.push(
                        '/active-delivery',
                        extra: activeOrders.first.id,
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],

                  // Incoming Delivery Request Card (or Offline / Empty state)
                  if (isOnline && incoming.isNotEmpty) ...[
                    _IncomingRequestCard(
                      order: incoming.first,
                      onReject: () {
                        ordersNotifier.rejectRequest(incoming.first.id);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Order request declined'),
                            duration: Duration(seconds: 1),
                          ),
                        );
                      },
                      onAccept: () {
                        final id = incoming.first.id;
                        ordersNotifier.acceptRequest(id);
                        context.push('/active-delivery', extra: id);
                      },
                    ),
                    const SizedBox(height: 16),
                  ] else if (isOnline) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainerLowest,
                        borderRadius: AppDimensions.roundedLg,
                        border: Border.all(color: AppColors.borderLight),
                        boxShadow: AppDimensions.shadowCard,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: const BoxDecoration(
                              color: AppColors.emeraldTint,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.radar_rounded,
                              color: AppColors.emeraldGreen,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Scanning nearby stores...',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(fontWeight: FontWeight.w800),
                                ),
                                Text(
                                  'You will be notified immediately when an order arrives.',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          OutlinedButton(
                            onPressed: ordersNotifier.simulateIncomingRequest,
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 38),
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 10),
                            ),
                            child: const Text('New Ping'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ] else ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainerLow,
                        borderRadius: AppDimensions.roundedLg,
                        border: Border.all(color: AppColors.borderLight),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.bedtime_outlined,
                            color: AppColors.textSecondary,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'You are currently offline. Switch Duty ON to receive delivery requests.',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Today's Performance KPIs
                  Text(
                    'Today\'s Performance',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _KpiMetricCard(
                          icon: Icons.currency_rupee_rounded,
                          iconBg: AppColors.emeraldTint,
                          iconColor: AppColors.emeraldGreen,
                          label: 'Today\'s Earnings',
                          value: '₹${breakdown.total.toStringAsFixed(0)}',
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _KpiMetricCard(
                          icon: Icons.check_circle_outline_rounded,
                          iconBg: AppColors.primaryFixed,
                          iconColor: AppColors.primary,
                          label: 'Completed',
                          value: '${ordersState.todayCompletedCount} orders',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Expanded(
                        child: _KpiMetricCard(
                          icon: Icons.access_time_rounded,
                          iconBg: AppColors.tertiaryFixed,
                          iconColor: AppColors.tertiary,
                          label: 'Working Hours',
                          value: '5h 20m',
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _KpiMetricCard(
                          icon: Icons.star_rounded,
                          iconBg: AppColors.amberBg,
                          iconColor: AppColors.amberText,
                          label: 'Customer Rating',
                          value: '${partnerState.stats.rating} ★',
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Daily Delivery Target Card
                  Container(
                    padding: const EdgeInsets.all(16),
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
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.emoji_events_outlined,
                                    color: AppColors.secondary,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      'Daily Delivery Target',
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(
                                              fontWeight: FontWeight.w800),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            StatusBadge(
                              label: remainingForBonus == 0
                                  ? 'Bonus Unlocked!'
                                  : '${ordersState.todayCompletedCount}/${ordersState.dailyTargetGoal}',
                              backgroundColor: remainingForBonus == 0
                                  ? AppColors.emeraldTint
                                  : AppColors.amberBg,
                              foregroundColor: remainingForBonus == 0
                                  ? AppColors.emeraldGreen
                                  : AppColors.amberText,
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: AppDimensions.roundedFull,
                          child: LinearProgressIndicator(
                            value: targetProgress,
                            minHeight: 8,
                            backgroundColor: AppColors.surfaceContainerLow,
                            color: remainingForBonus == 0
                                ? AppColors.emeraldGreen
                                : AppColors.primary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          remainingForBonus == 0
                              ? '₹150 Daily Target Bonus added to your incentives!'
                              : 'Complete $remainingForBonus more deliveries today to unlock ₹150 bonus.',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // High-Demand Zones Strip
                  Text(
                    'High-Demand Zones Near You',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 8),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: const [
                        _DemandZoneChip(
                          zone: 'Park Street',
                          surge: '+₹20 / order',
                          isHot: true,
                        ),
                        SizedBox(width: 8),
                        _DemandZoneChip(
                          zone: 'Ballygunge',
                          surge: '+₹15 / order',
                          isHot: true,
                        ),
                        SizedBox(width: 8),
                        _DemandZoneChip(
                          zone: 'Salt Lake Sec V',
                          surge: 'High Orders',
                          isHot: false,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RiderHomeHeader extends StatelessWidget {
  const _RiderHomeHeader({
    required this.riderName,
    required this.location,
    required this.unreadCount,
    required this.onNotificationTap,
  });

  final String riderName;
  final String location;
  final int unreadCount;
  final VoidCallback onNotificationTap;

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;
    return Container(
      width: double.infinity,
      color: AppColors.primary,
      padding: EdgeInsets.fromLTRB(16, topPadding + 12, 12, 14),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.secondary, width: 2),
            ),
            child: const ClipOval(child: DeliveryRiderBustIllustration()),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'HUMUMAR',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.0,
                        color: AppColors.secondary,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '• $riderName',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color: Colors.white.withValues(alpha: 0.92),
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 15,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        location,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onNotificationTap,
            constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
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
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        color: AppColors.secondary,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.primary, width: 1.5),
                      ),
                      child: Center(
                        child: Text(
                          '$unreadCount',
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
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
    );
  }
}

class _DutyStatusBanner extends StatelessWidget {
  const _DutyStatusBanner({
    required this.isOnline,
    required this.hasActiveDelivery,
    required this.onToggle,
  });

  final bool isOnline;
  final bool hasActiveDelivery;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isOnline ? AppColors.emeraldGreen : AppColors.inverseSurface,
        borderRadius: AppDimensions.roundedLg,
        boxShadow: AppDimensions.shadowCard,
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isOnline ? Icons.bolt_rounded : Icons.power_settings_new_rounded,
              color: isOnline ? AppColors.secondary : Colors.white70,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isOnline ? 'You are Online' : 'You are Offline',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                ),
                Text(
                  isOnline
                      ? 'Duty Active • Accepting nearby requests'
                      : 'Go online to start receiving orders',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                ),
              ],
            ),
          ),
          Switch(
            value: isOnline,
            activeThumbColor: AppColors.emeraldGreen,
            activeTrackColor: Colors.white,
            inactiveThumbColor: AppColors.textSecondary,
            inactiveTrackColor: Colors.white70,
            onChanged: (_) => onToggle(),
          ),
        ],
      ),
    );
  }
}

class _ActiveTripCard extends StatelessWidget {
  const _ActiveTripCard({
    required this.order,
    required this.onResume,
  });

  final RiderOrder order;
  final VoidCallback onResume;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: AppDimensions.roundedLg,
        border: Border.all(color: AppColors.primary, width: 1.5),
        boxShadow: AppDimensions.shadowCard,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const StatusBadge(
                label: 'ACTIVE DELIVERY',
                backgroundColor: AppColors.primaryFixed,
                foregroundColor: AppColors.primary,
                showDot: true,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  order.stage.label,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: AppColors.tertiary,
                        fontWeight: FontWeight.w700,
                      ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                '₹${order.totalPayout.toStringAsFixed(0)}',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: AppColors.emeraldGreen,
                      fontWeight: FontWeight.w800,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            '${order.merchantName} → ${order.customerName}',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 2),
          Text(
            '${order.dropAddress} • ${order.distanceKm} km',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: onResume,
            icon: const Icon(Icons.navigation_outlined, size: 18),
            label: Text(order.stage.actionButtonLabel),
          ),
        ],
      ),
    );
  }
}

class _IncomingRequestCard extends StatelessWidget {
  const _IncomingRequestCard({
    required this.order,
    required this.onReject,
    required this.onAccept,
  });

  final RiderOrder order;
  final VoidCallback onReject;
  final VoidCallback onAccept;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: AppDimensions.roundedXl,
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.45)),
        boxShadow: AppDimensions.shadowCard,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    const StatusBadge(
                      label: 'NEW ORDER REQUEST',
                      backgroundColor: AppColors.primaryFixed,
                      foregroundColor: AppColors.primary,
                      icon: Icons.notifications_active_outlined,
                    ),
                    StatusBadge(
                      label: order.vertical.label,
                      backgroundColor: AppColors.tertiaryFixed,
                      foregroundColor: AppColors.tertiary,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.emeraldTint,
                  borderRadius: AppDimensions.roundedMd,
                ),
                child: Text(
                  '₹${order.totalPayout.toStringAsFixed(0)}',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.emeraldGreen,
                        fontWeight: FontWeight.w800,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Pickup -> Drop Visual Route
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                children: [
                  const Icon(
                    Icons.storefront_outlined,
                    size: 18,
                    color: AppColors.primary,
                  ),
                  Container(
                    width: 2,
                    height: 22,
                    margin: const EdgeInsets.symmetric(vertical: 2),
                    color: AppColors.borderLight,
                  ),
                  const Icon(
                    Icons.location_on_outlined,
                    size: 18,
                    color: AppColors.emeraldGreen,
                  ),
                ],
              ),
              const SizedBox(width: 10),
              Expanded(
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
                    const SizedBox(height: 10),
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
            ],
          ),

          const SizedBox(height: 12),

          // Distance, ETA & Payout Breakdown Strip
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLow,
              borderRadius: AppDimensions.roundedMd,
            ),
            child: Wrap(
              spacing: 12,
              runSpacing: 4,
              children: [
                Text(
                  '${order.distanceKm} km • ${order.estimatedMinutes} mins',
                  style: Theme.of(context)
                      .textTheme
                      .labelMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                Text(
                  'Base ₹${order.basePay.toStringAsFixed(0)} + Dist ₹${order.distancePay.toStringAsFixed(0)}${order.surgeBonus > 0 ? " + Surge ₹${order.surgeBonus.toStringAsFixed(0)}" : ""}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // One-hand Reject / Accept Actions
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: onReject,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 48),
                  ),
                  child: const Text('Reject'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: ElevatedButton(
                  onPressed: onAccept,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.emeraldGreen,
                    minimumSize: const Size(0, 48),
                  ),
                  child: const Text('Accept Order'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _KpiMetricCard extends StatelessWidget {
  const _KpiMetricCard({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: AppDimensions.roundedLg,
        border: Border.all(color: AppColors.borderLight),
        boxShadow: AppDimensions.shadowCard,
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: AppDimensions.roundedMd,
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  label,
                  style: Theme.of(context).textTheme.bodySmall,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DemandZoneChip extends StatelessWidget {
  const _DemandZoneChip({
    required this.zone,
    required this.surge,
    required this.isHot,
  });

  final String zone;
  final String surge;
  final bool isHot;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: AppDimensions.roundedMd,
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isHot ? Icons.local_fire_department_outlined : Icons.trending_up,
            size: 18,
            color: isHot ? AppColors.primary : AppColors.tertiary,
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                zone,
                style: Theme.of(context)
                    .textTheme
                    .labelLarge
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              Text(
                surge,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: isHot ? AppColors.primary : AppColors.tertiary,
                    ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
