import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/status_badge.dart';
import '../../delivery/presentation/providers/delivery_provider.dart';
import '../domain/rider_order_models.dart';
import 'providers/rider_orders_provider.dart';

class ActiveDeliveryScreen extends ConsumerStatefulWidget {
  const ActiveDeliveryScreen({super.key, required this.orderId});

  final String orderId;

  @override
  ConsumerState<ActiveDeliveryScreen> createState() =>
      _ActiveDeliveryScreenState();
}

class _ActiveDeliveryScreenState extends ConsumerState<ActiveDeliveryScreen> {
  bool _showCompletedSuccess = false;

  void _handleAdvance(RiderOrder order) {
    final notifier = ref.read(riderOrdersProvider.notifier);

    if (order.stage == RiderOrderStage.arrivedAtPickup) {
      _showPickupVerifySheet(order);
      return;
    }

    if (order.stage == RiderOrderStage.arrivedAtDestination) {
      _showDeliveryOtpSheet(order);
      return;
    }

    notifier.advanceStage(order.id);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Updated to: ${order.stage.nextStage?.label ?? ""}'),
        backgroundColor: AppColors.emeraldGreen,
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void _showPickupVerifySheet(RiderOrder order) {
    final pinCtrl = TextEditingController();
    bool bagChecked = true;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceContainerLowest,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.of(sheetCtx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Confirm Pickup (${order.vertical.label})',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 6),
              Text(
                '${order.vertical.handlingInstruction}. Pickup PIN: ${order.pickupPin}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                activeColor: AppColors.emeraldGreen,
                value: bagChecked,
                title: Text(
                  'Verified ${order.itemCount} item(s) & packaging condition',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                onChanged: (v) =>
                    setSheetState(() => bagChecked = v ?? false),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: pinCtrl,
                keyboardType: TextInputType.number,
                maxLength: 4,
                decoration: InputDecoration(
                  counterText: '',
                  labelText: 'Merchant Pickup PIN (optional: ${order.pickupPin})',
                  prefixIcon: const Icon(Icons.pin_outlined),
                ),
              ),
              const SizedBox(height: 16),
              PrimaryButton(
                label: 'Confirm Picked Up',
                onPressed: bagChecked
                    ? () {
                        Navigator.of(sheetCtx).pop();
                        ref
                            .read(riderOrdersProvider.notifier)
                            .advanceStage(order.id);
                      }
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showDeliveryOtpSheet(RiderOrder order) {
    final otpCtrl = TextEditingController();
    String? errorMsg;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceContainerLowest,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.of(sheetCtx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Verify Customer Delivery OTP',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 6),
              Text(
                'Ask ${order.customerName} for the 4-digit delivery OTP (demo OTP: ${order.deliveryOtp}).',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 14),
              TextField(
                controller: otpCtrl,
                keyboardType: TextInputType.number,
                maxLength: 4,
                decoration: InputDecoration(
                  counterText: '',
                  labelText: '4-Digit Delivery OTP',
                  hintText: 'e.g. ${order.deliveryOtp}',
                  errorText: errorMsg,
                  prefixIcon: const Icon(Icons.verified_user_outlined),
                ),
              ),
              const SizedBox(height: 16),
              PrimaryButton(
                label: 'Complete Delivery',
                onPressed: () {
                  if (otpCtrl.text.trim() != order.deliveryOtp) {
                    setSheetState(
                      () => errorMsg =
                          'Incorrect OTP (enter ${order.deliveryOtp})',
                    );
                    return;
                  }
                  Navigator.of(sheetCtx).pop();
                  ref.read(riderOrdersProvider.notifier).advanceStage(order.id);
                  ref
                      .read(deliveryPartnerProvider.notifier)
                      .recordCompletedDelivery(order.totalPayout);
                  setState(() => _showCompletedSuccess = true);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showReportExceptionSheet(RiderOrder order) {
    String reason = 'Merchant delay at pickup';
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surfaceContainerLowest,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Report Delivery Issue',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 10),
              for (final opt in [
                'Merchant delay at pickup',
                'Customer unavailable / not answering',
                'Wrong or unreachable drop address',
                'Vehicle breakdown',
              ])
                RadioListTile<String>(
                  contentPadding: EdgeInsets.zero,
                  activeColor: AppColors.primary,
                  title: Text(opt),
                  value: opt,
                  groupValue: reason,
                  onChanged: (v) => setSheetState(() => reason = v ?? opt),
                ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.of(sheetCtx).pop();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Issue logged for support: $reason'),
                          ),
                        );
                      },
                      child: const Text('Log Issue'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(sheetCtx).pop();
                        ref
                            .read(riderOrdersProvider.notifier)
                            .cancelWithReason(order.id, reason);
                        context.pop();
                      },
                      child: const Text('Cancel Delivery'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ordersState = ref.watch(riderOrdersProvider);
    final order = ordersState.byId(widget.orderId);

    if (order == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Active Delivery')),
        body: const Center(child: Text('Order not found')),
      );
    }

    if (_showCompletedSuccess || order.stage == RiderOrderStage.delivered) {
      return _DeliveryCompletionView(
        order: order,
        onBackToDashboard: () => context.go('/home'),
      );
    }

    final isPickupPhase = order.stage == RiderOrderStage.orderAccepted ||
        order.stage == RiderOrderStage.goingToPickup ||
        order.stage == RiderOrderStage.arrivedAtPickup;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '#${order.invoiceId}',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
            ),
            Text(
              order.stage.label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.secondaryFixed,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () => _showReportExceptionSheet(order),
            tooltip: 'Report Issue',
            icon: const Icon(Icons.report_problem_outlined),
          ),
        ],
      ),
      body: Column(
        children: [
          // Top 55% Vector Route Map Canvas
          Expanded(
            flex: 11,
            child: Stack(
              children: [
                CustomPaint(
                  painter: _DeliveryRouteMapPainter(
                    progress: order.stage.routeProgress,
                  ),
                  size: Size.infinite,
                ),
                Positioned(
                  top: 12,
                  left: 14,
                  right: 14,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerLowest
                          .withValues(alpha: 0.96),
                      borderRadius: AppDimensions.roundedMd,
                      border: Border.all(color: AppColors.borderLight),
                      boxShadow: AppDimensions.shadowCard,
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.directions_rounded,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            isPickupPhase
                                ? 'Head to ${order.merchantName} • ${order.pickupAddress}'
                                : 'Drop to ${order.customerName} • ${order.dropAddress}',
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w700,
                                ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        StatusBadge(
                          label:
                              '${order.distanceKm} km • ${order.estimatedMinutes}m',
                          backgroundColor: AppColors.emeraldTint,
                          foregroundColor: AppColors.emeraldGreen,
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  right: 14,
                  bottom: 14,
                  child: FloatingActionButton.extended(
                    heroTag: 'nav_fab',
                    backgroundColor: AppColors.tertiary,
                    foregroundColor: Colors.white,
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            isPickupPhase
                                ? 'Turn-by-turn navigation started to ${order.merchantName}'
                                : 'Turn-by-turn navigation started to ${order.dropAddress}',
                          ),
                          duration: const Duration(seconds: 1),
                        ),
                      );
                    },
                    icon: const Icon(Icons.navigation_rounded, size: 18),
                    label: const Text('Navigate'),
                  ),
                ),
              ],
            ),
          ),

          // Bottom Delivery Info & Control Panel
          Expanded(
            flex: 10,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              decoration: const BoxDecoration(
                color: AppColors.surfaceContainerLowest,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                border: Border(top: BorderSide(color: AppColors.borderLight)),
              ),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Stage & Payout Row
                    Row(
                      children: [
                        StatusBadge(
                          label: order.vertical.label,
                          backgroundColor: AppColors.tertiaryFixed,
                          foregroundColor: AppColors.tertiary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            order.vertical.handlingInstruction,
                            style: Theme.of(context).textTheme.bodySmall,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Text(
                          '₹${order.totalPayout.toStringAsFixed(0)}',
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    color: AppColors.emeraldGreen,
                                    fontWeight: FontWeight.w800,
                                  ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Contact Actions Row (Call Customer / Chat / Call Store)
                    Row(
                      children: [
                        Expanded(
                          child: _QuickContactChip(
                            icon: Icons.call_outlined,
                            label: isPickupPhase ? 'Call Store' : 'Call Customer',
                            onTap: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    isPickupPhase
                                        ? 'Calling ${order.merchantName} (${order.merchantPhone})'
                                        : 'Calling ${order.customerName} (${order.customerPhone})',
                                  ),
                                  duration: const Duration(seconds: 1),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _QuickContactChip(
                            icon: Icons.chat_bubble_outline_rounded,
                            label: 'Chat Customer',
                            onTap: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'In-app chat opened with ${order.customerName}',
                                  ),
                                  duration: const Duration(seconds: 1),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _QuickContactChip(
                            icon: Icons.shield_outlined,
                            label: 'Safety Tip',
                            onTap: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Pull over safely before interacting with controls.',
                                  ),
                                  duration: Duration(seconds: 2),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Step Progression Bar
                    ClipRRect(
                      borderRadius: AppDimensions.roundedFull,
                      child: LinearProgressIndicator(
                        value: order.stage.routeProgress,
                        minHeight: 7,
                        backgroundColor: AppColors.surfaceContainerLow,
                        color: AppColors.emeraldGreen,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      order.handlingNote.isEmpty
                          ? '${order.itemCount} items • Pickup PIN ${order.pickupPin}'
                          : order.handlingNote,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 14),

                    // Primary Rider Action Button
                    PrimaryButton(
                      label: order.stage.actionButtonLabel,
                      trailingIcon: Icons.arrow_forward_rounded,
                      onPressed: () => _handleAdvance(order),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickContactChip extends StatelessWidget {
  const _QuickContactChip({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppDimensions.roundedMd,
      child: Container(
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLow,
          borderRadius: AppDimensions.roundedMd,
          border: Border.all(color: AppColors.borderLight),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 17, color: AppColors.primary),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                label,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w700,
                      fontSize: 11,
                    ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DeliveryCompletionView extends StatelessWidget {
  const _DeliveryCompletionView({
    required this.order,
    required this.onBackToDashboard,
  });

  final RiderOrder order;
  final VoidCallback onBackToDashboard;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 88,
                  height: 88,
                  decoration: const BoxDecoration(
                    color: AppColors.emeraldTint,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.verified_rounded,
                    size: 50,
                    color: AppColors.emeraldGreen,
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  'Delivery Completed!',
                  style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 6),
                Text(
                  '#${order.invoiceId} delivered safely to ${order.customerName}',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                      ),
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
                    children: [
                      Text(
                        'Payout Earned',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '₹${order.totalPayout.toStringAsFixed(0)}',
                        style:
                            Theme.of(context).textTheme.displayMedium?.copyWith(
                                  color: AppColors.emeraldGreen,
                                  fontWeight: FontWeight.w800,
                                ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${order.distanceKm} km • Completed in ${order.estimatedMinutes} mins',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                PrimaryButton(
                  label: 'Back to Dashboard',
                  onPressed: onBackToDashboard,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DeliveryRouteMapPainter extends CustomPainter {
  _DeliveryRouteMapPainter({required this.progress});
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Clean sunlit map canvas
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()..color = const Color(0xFFF6F2EE),
    );

    // Park / block areas
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.08, h * 0.25, w * 0.25, h * 0.28),
        const Radius.circular(12),
      ),
      Paint()..color = const Color(0xFFE7F2E8),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.62, h * 0.45, w * 0.26, h * 0.24),
        const Radius.circular(12),
      ),
      Paint()..color = const Color(0xFFEDE8E3),
    );

    // Road grid
    final roadPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(0, h * 0.35), Offset(w, h * 0.35), roadPaint);
    canvas.drawLine(Offset(0, h * 0.72), Offset(w, h * 0.72), roadPaint);
    canvas.drawLine(Offset(w * 0.38, 0), Offset(w * 0.38, h), roadPaint);
    canvas.drawLine(Offset(w * 0.74, 0), Offset(w * 0.74, h), roadPaint);

    final start = Offset(w * 0.16, h * 0.72);
    final pickup = Offset(w * 0.44, h * 0.44);
    final drop = Offset(w * 0.80, h * 0.34);

    // Route polyline
    final routePaint = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path()
      ..moveTo(start.dx, start.dy)
      ..quadraticBezierTo(w * 0.38, h * 0.65, pickup.dx, pickup.dy)
      ..quadraticBezierTo(w * 0.62, h * 0.28, drop.dx, drop.dy);
    canvas.drawPath(path, routePaint);

    // Pickup Marker (Amber/Crimson Store)
    canvas.drawCircle(pickup, 10, Paint()..color = AppColors.secondary);
    canvas.drawCircle(pickup, 4.5, Paint()..color = AppColors.textPrimary);

    // Drop Marker (Emerald Customer)
    canvas.drawCircle(drop, 11, Paint()..color = AppColors.emeraldGreen);
    canvas.drawCircle(drop, 4.5, Paint()..color = Colors.white);

    // Rider Marker interpolated along route
    final riderPos = progress <= 0.5
        ? Offset.lerp(start, pickup, (progress / 0.5).clamp(0.0, 1.0))!
        : Offset.lerp(pickup, drop, ((progress - 0.5) / 0.5).clamp(0.0, 1.0))!;
    canvas.drawCircle(
      riderPos,
      15,
      Paint()..color = AppColors.primary.withValues(alpha: 0.22),
    );
    canvas.drawCircle(riderPos, 9, Paint()..color = AppColors.primary);
    canvas.drawCircle(riderPos, 4, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant _DeliveryRouteMapPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
