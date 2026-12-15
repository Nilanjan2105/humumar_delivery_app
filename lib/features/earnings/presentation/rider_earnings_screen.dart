import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/status_badge.dart';
import '../../delivery/presentation/providers/delivery_provider.dart';
import '../../notifications/presentation/providers/notifications_provider.dart';
import '../../orders/presentation/providers/rider_orders_provider.dart';
import '../domain/earnings_models.dart';
import 'providers/earnings_provider.dart';

class RiderEarningsScreen extends ConsumerWidget {
  const RiderEarningsScreen({super.key});

  void _showWithdrawSheet(
    BuildContext context,
    WidgetRef ref,
    EarningsWalletState wallet,
    String bankName,
    String maskedAccount,
  ) {
    final amountCtrl = TextEditingController(
      text: wallet.availableWalletBalance.toStringAsFixed(0),
    );
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceContainerLowest,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) => Padding(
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
              'Withdraw to Bank',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 6),
            Text(
              'Transferring to $bankName ($maskedAccount). Available: ₹${wallet.availableWalletBalance.toStringAsFixed(0)}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 14),
            TextField(
              controller: amountCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Withdrawal Amount (₹)',
                prefixIcon: Icon(Icons.currency_rupee_rounded),
              ),
            ),
            const SizedBox(height: 16),
            PrimaryButton(
              label: 'Confirm Instant Payout',
              onPressed: () {
                final amount = double.tryParse(amountCtrl.text.trim()) ?? 0;
                if (amount <= 0 || amount > wallet.availableWalletBalance) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Enter a valid amount within balance'),
                      backgroundColor: AppColors.error,
                    ),
                  );
                  return;
                }
                ref.read(earningsWalletProvider.notifier).withdrawToBank(
                      amount: amount,
                      bankName: bankName,
                      maskedAccount: maskedAccount,
                    );
                Navigator.of(sheetCtx).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Payout request of ₹${amount.toStringAsFixed(0)} initiated!',
                    ),
                    backgroundColor: AppColors.emeraldGreen,
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wallet = ref.watch(earningsWalletProvider);
    final walletNotifier = ref.read(earningsWalletProvider.notifier);
    final breakdown = ref.watch(computedEarningsBreakdownProvider);
    final partner = ref.watch(deliveryPartnerProvider);
    final ordersState = ref.watch(riderOrdersProvider);
    final unreadCount =
        ref.watch(notificationsAndSupportProvider).unreadCount;

    final topPadding = MediaQuery.of(context).padding.top;

    final chartValues = wallet.selectedPeriod == EarningsPeriod.today
        ? const [420.0, 560.0, 490.0, 620.0, 710.0, 580.0, 690.0]
        : wallet.selectedPeriod == EarningsPeriod.thisWeek
            ? const [620.0, 740.0, 590.0, 810.0, 920.0, 980.0, 860.0]
            : const [3200.0, 3850.0, 4100.0, 4560.0];
    final chartLabels = wallet.selectedPeriod == EarningsPeriod.thisMonth
        ? const ['W1', 'W2', 'W3', 'W4']
        : const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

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
                        'HUMUMAR EARNINGS',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: AppColors.secondary,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.0,
                            ),
                      ),
                      Text(
                        'Earnings & Wallet',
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

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Period Selector Pills
                  Row(
                    children: EarningsPeriod.values.map((period) {
                      final selected = wallet.selectedPeriod == period;
                      return Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(
                            right: period == EarningsPeriod.thisMonth ? 0 : 8,
                          ),
                          child: InkWell(
                            onTap: () => walletNotifier.selectPeriod(period),
                            borderRadius: AppDimensions.roundedFull,
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 9),
                              decoration: BoxDecoration(
                                color: selected
                                    ? AppColors.primary
                                    : AppColors.surfaceContainerLowest,
                                borderRadius: AppDimensions.roundedFull,
                                border: Border.all(
                                  color: selected
                                      ? AppColors.primary
                                      : AppColors.borderLight,
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  period.label,
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelMedium
                                      ?.copyWith(
                                        color: selected
                                            ? Colors.white
                                            : AppColors.textPrimary,
                                        fontWeight: FontWeight.w700,
                                      ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 14),

                  // Total Earnings + Wallet Summary Card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerLowest,
                      borderRadius: AppDimensions.roundedXl,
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
                              child: Text(
                                '${wallet.selectedPeriod.label} Earnings',
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(
                                      color: AppColors.textSecondary,
                                      fontWeight: FontWeight.w600,
                                    ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            StatusBadge(
                              label: '${partner.stats.deliveries} Total Trips',
                              backgroundColor: AppColors.emeraldTint,
                              foregroundColor: AppColors.emeraldGreen,
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '₹${breakdown.total.toStringAsFixed(0)}',
                          style: Theme.of(context)
                              .textTheme
                              .displayMedium
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const Divider(height: 22),
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Available Balance',
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                  ),
                                  Text(
                                    '₹${wallet.availableWalletBalance.toStringAsFixed(0)}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(
                                          color: AppColors.emeraldGreen,
                                          fontWeight: FontWeight.w800,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Pending Payout',
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                  ),
                                  Text(
                                    '₹${wallet.pendingPayoutBalance.toStringAsFixed(0)}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(fontWeight: FontWeight.w800),
                                  ),
                                ],
                              ),
                            ),
                            ElevatedButton(
                              onPressed: wallet.availableWalletBalance > 0
                                  ? () => _showWithdrawSheet(
                                        context,
                                        ref,
                                        wallet,
                                        partner.bankDetails.bankName,
                                        partner.bankDetails.maskedAccountNumber,
                                      )
                                  : null,
                              style: ElevatedButton.styleFrom(
                                minimumSize: const Size(96, 40),
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 14),
                              ),
                              child: const Text('Withdraw'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Bank: ${partner.bankDetails.bankName} (${partner.bankDetails.maskedAccountNumber})',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // Earnings Breakdown Card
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
                        Text(
                          'Earnings Breakdown',
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                        ),
                        const SizedBox(height: 10),
                        _BreakdownRow(
                          label: 'Base Delivery Pay',
                          amount: breakdown.basePay,
                        ),
                        _BreakdownRow(
                          label: 'Distance Pay',
                          amount: breakdown.distancePay,
                        ),
                        _BreakdownRow(
                          label: 'Incentives & Surge',
                          amount: breakdown.incentives,
                          highlight: true,
                        ),
                        _BreakdownRow(
                          label: 'Customer Tips',
                          amount: breakdown.tips,
                        ),
                        _BreakdownRow(
                          label: 'Adjustments',
                          amount: breakdown.adjustments,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // Earnings Bar Chart Card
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
                        Text(
                          'Earnings Trend',
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                        ),
                        const SizedBox(height: 14),
                        SizedBox(
                          width: double.infinity,
                          height: 160,
                          child: CustomPaint(
                            painter: _EarningsBarChartPainter(
                              values: chartValues,
                              labels: chartLabels,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // Incentives & Milestones
                  Text(
                    'Active Incentives',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 8),
                  _IncentiveMilestoneCard(
                    milestone: IncentiveMilestone(
                      id: 'inc-1',
                      title: 'Daily 10-Order Milestone',
                      subtitle: 'Complete 10 deliveries before 11:00 PM',
                      completedCount: ordersState.todayCompletedCount,
                      targetCount: ordersState.dailyTargetGoal,
                      rewardAmount: 150,
                      tag: 'Daily Goal',
                    ),
                  ),
                  const SizedBox(height: 10),
                  const _IncentiveMilestoneCard(
                    milestone: IncentiveMilestone(
                      id: 'inc-2',
                      title: 'Weekend Peak Streak',
                      subtitle: 'Deliver 25 orders Sat–Sun without rejects',
                      completedCount: 19,
                      targetCount: 25,
                      rewardAmount: 400,
                      tag: 'Weekend Bonus',
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Payout History
                  Text(
                    'Payout History',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerLowest,
                      borderRadius: AppDimensions.roundedLg,
                      border: Border.all(color: AppColors.borderLight),
                    ),
                    child: Column(
                      children: [
                        for (int i = 0; i < wallet.payoutHistory.length; i++) ...[
                          Padding(
                            padding: const EdgeInsets.all(14),
                            child: Row(
                              children: [
                                Container(
                                  width: 38,
                                  height: 38,
                                  decoration: BoxDecoration(
                                    color: wallet.payoutHistory[i].isSettled
                                        ? AppColors.emeraldTint
                                        : AppColors.amberBg,
                                    borderRadius: AppDimensions.roundedDefault,
                                  ),
                                  child: Icon(
                                    wallet.payoutHistory[i].isSettled
                                        ? Icons.check_circle_outline_rounded
                                        : Icons.schedule_rounded,
                                    color: wallet.payoutHistory[i].isSettled
                                        ? AppColors.emeraldGreen
                                        : AppColors.amberText,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        wallet.payoutHistory[i].title,
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelLarge
                                            ?.copyWith(
                                                fontWeight: FontWeight.w700),
                                      ),
                                      Text(
                                        '${wallet.payoutHistory[i].dateLabel} • ${wallet.payoutHistory[i].referenceCode}',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '₹${wallet.payoutHistory[i].amount.toStringAsFixed(0)}',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(fontWeight: FontWeight.w800),
                                ),
                              ],
                            ),
                          ),
                          if (i < wallet.payoutHistory.length - 1)
                            const Divider(height: 1),
                        ],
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

class _BreakdownRow extends StatelessWidget {
  const _BreakdownRow({
    required this.label,
    required this.amount,
    this.highlight = false,
  });

  final String label;
  final double amount;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: highlight
                      ? AppColors.emeraldGreen
                      : AppColors.textPrimary,
                  fontWeight: highlight ? FontWeight.w700 : FontWeight.w500,
                ),
          ),
          Text(
            '₹${amount.toStringAsFixed(0)}',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: highlight
                      ? AppColors.emeraldGreen
                      : AppColors.textPrimary,
                  fontWeight: FontWeight.w800,
                ),
          ),
        ],
      ),
    );
  }
}

class _IncentiveMilestoneCard extends StatelessWidget {
  const _IncentiveMilestoneCard({required this.milestone});
  final IncentiveMilestone milestone;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: AppDimensions.roundedLg,
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              StatusBadge(
                label: milestone.tag,
                backgroundColor: AppColors.amberBg,
                foregroundColor: AppColors.amberText,
              ),
              const Spacer(),
              Text(
                '+₹${milestone.rewardAmount} Bonus',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: AppColors.emeraldGreen,
                      fontWeight: FontWeight.w800,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            milestone.title,
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          Text(
            milestone.subtitle,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: AppDimensions.roundedFull,
                  child: LinearProgressIndicator(
                    value: milestone.progress,
                    minHeight: 7,
                    backgroundColor: AppColors.surfaceContainerLow,
                    color: milestone.isUnlocked
                        ? AppColors.emeraldGreen
                        : AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                '${milestone.completedCount}/${milestone.targetCount}',
                style: Theme.of(context)
                    .textTheme
                    .labelMedium
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EarningsBarChartPainter extends CustomPainter {
  _EarningsBarChartPainter({required this.values, required this.labels});
  final List<double> values;
  final List<String> labels;

  @override
  void paint(Canvas canvas, Size size) {
    const bottomPad = 24.0;
    const topPad = 14.0;
    final chartH = size.height - bottomPad - topPad;
    final maxVal = values.reduce((a, b) => a > b ? a : b) * 1.15;

    final gridPaint = Paint()
      ..color = AppColors.borderLight
      ..strokeWidth = 1;
    for (int g = 0; g <= 2; g++) {
      final y = topPad + chartH * (g / 2);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final slotW = size.width / values.length;
    final barW = (slotW * 0.48).clamp(16.0, 34.0);

    for (int i = 0; i < values.length; i++) {
      final barH = (values[i] / maxVal) * chartH;
      final left = i * slotW + (slotW - barW) / 2;
      final top = topPad + chartH - barH;
      final isPeak = values[i] == values.reduce((a, b) => a > b ? a : b);

      canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(left, top, barW, barH),
          topLeft: const Radius.circular(6),
          topRight: const Radius.circular(6),
        ),
        Paint()..color = isPeak ? AppColors.primary : AppColors.primaryFixed,
      );

      final tp = TextPainter(
        text: TextSpan(
          text: labels[i],
          style: TextStyle(
            fontSize: 11,
            fontWeight: isPeak ? FontWeight.w800 : FontWeight.w600,
            color: isPeak ? AppColors.primary : AppColors.textSecondary,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(
        canvas,
        Offset(left + (barW - tp.width) / 2, topPad + chartH + 6),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _EarningsBarChartPainter oldDelegate) =>
      oldDelegate.values != values || oldDelegate.labels != labels;
}
