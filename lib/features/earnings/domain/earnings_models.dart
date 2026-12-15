// Domain models for Delivery Partner Earnings, Wallet, Payouts, and Incentives.

enum EarningsPeriod {
  today('Today'),
  thisWeek('This Week'),
  thisMonth('This Month');

  const EarningsPeriod(this.label);
  final String label;
}

class PayoutTransaction {
  const PayoutTransaction({
    required this.id,
    required this.title,
    required this.dateLabel,
    required this.amount,
    required this.isSettled,
    required this.referenceCode,
  });

  final String id;
  final String title;
  final String dateLabel;
  final double amount;
  final bool isSettled;
  final String referenceCode;
}

class IncentiveMilestone {
  const IncentiveMilestone({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.completedCount,
    required this.targetCount,
    required this.rewardAmount,
    required this.tag,
  });

  final String id;
  final String title;
  final String subtitle;
  final int completedCount;
  final int targetCount;
  final int rewardAmount;
  final String tag;

  double get progress =>
      targetCount <= 0 ? 0.0 : (completedCount / targetCount).clamp(0.0, 1.0);
  bool get isUnlocked => completedCount >= targetCount;
}

class EarningsBreakdown {
  const EarningsBreakdown({
    required this.basePay,
    required this.distancePay,
    required this.incentives,
    required this.tips,
    required this.adjustments,
  });

  final double basePay;
  final double distancePay;
  final double incentives;
  final double tips;
  final double adjustments;

  double get total => basePay + distancePay + incentives + tips + adjustments;
}
