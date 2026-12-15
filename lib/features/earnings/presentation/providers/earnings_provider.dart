import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../orders/presentation/providers/rider_orders_provider.dart';
import '../../domain/earnings_models.dart';

class EarningsWalletState {
  const EarningsWalletState({
    required this.selectedPeriod,
    required this.availableWalletBalance,
    required this.pendingPayoutBalance,
    required this.payoutHistory,
    required this.withdrawnTotal,
  });

  final EarningsPeriod selectedPeriod;
  final double availableWalletBalance;
  final double pendingPayoutBalance;
  final List<PayoutTransaction> payoutHistory;
  final double withdrawnTotal;

  EarningsWalletState copyWith({
    EarningsPeriod? selectedPeriod,
    double? availableWalletBalance,
    double? pendingPayoutBalance,
    List<PayoutTransaction>? payoutHistory,
    double? withdrawnTotal,
  }) {
    return EarningsWalletState(
      selectedPeriod: selectedPeriod ?? this.selectedPeriod,
      availableWalletBalance:
          availableWalletBalance ?? this.availableWalletBalance,
      pendingPayoutBalance: pendingPayoutBalance ?? this.pendingPayoutBalance,
      payoutHistory: payoutHistory ?? this.payoutHistory,
      withdrawnTotal: withdrawnTotal ?? this.withdrawnTotal,
    );
  }
}

class EarningsWalletNotifier extends StateNotifier<EarningsWalletState> {
  EarningsWalletNotifier()
      : super(
          const EarningsWalletState(
            selectedPeriod: EarningsPeriod.today,
            availableWalletBalance: 940.0,
            pendingPayoutBalance: 380.0,
            withdrawnTotal: 0.0,
            payoutHistory: [
              PayoutTransaction(
                id: 'pay-01',
                title: 'Weekly Bank Settlement',
                dateLabel: 'Mon, 14 Dec • 09:30 AM',
                amount: 1840,
                isSettled: true,
                referenceCode: 'UTR482910442',
              ),
              PayoutTransaction(
                id: 'pay-02',
                title: 'Peak Weekend Streak Bonus',
                dateLabel: 'Sun, 13 Dec • 11:00 PM',
                amount: 350,
                isSettled: true,
                referenceCode: 'INC9920144',
              ),
              PayoutTransaction(
                id: 'pay-03',
                title: 'Weekly Bank Settlement',
                dateLabel: 'Mon, 07 Dec • 09:15 AM',
                amount: 2060,
                isSettled: true,
                referenceCode: 'UTR479100231',
              ),
            ],
          ),
        );

  void selectPeriod(EarningsPeriod period) {
    state = state.copyWith(selectedPeriod: period);
  }

  void withdrawToBank({
    required double amount,
    required String bankName,
    required String maskedAccount,
  }) {
    if (amount <= 0 || amount > state.availableWalletBalance) return;
    final tx = PayoutTransaction(
      id: 'pay-${DateTime.now().millisecondsSinceEpoch}',
      title: 'Instant Payout → $bankName ($maskedAccount)',
      dateLabel: 'Just now',
      amount: amount,
      isSettled: false,
      referenceCode: 'REQ${DateTime.now().millisecondsSinceEpoch % 999999}',
    );
    state = state.copyWith(
      availableWalletBalance: state.availableWalletBalance - amount,
      pendingPayoutBalance: state.pendingPayoutBalance + amount,
      withdrawnTotal: state.withdrawnTotal + amount,
      payoutHistory: [tx, ...state.payoutHistory],
    );
  }
}

final earningsWalletProvider =
    StateNotifierProvider<EarningsWalletNotifier, EarningsWalletState>((ref) {
  return EarningsWalletNotifier();
});

/// Computes dynamic breakdown & incentive progress synced with `riderOrdersProvider`.
final computedEarningsBreakdownProvider = Provider<EarningsBreakdown>((ref) {
  final wallet = ref.watch(earningsWalletProvider);
  final orders = ref.watch(riderOrdersProvider).completedOrders;

  final sessionBase = orders.fold<double>(0, (s, o) => s + o.basePay);
  final sessionDist = orders.fold<double>(0, (s, o) => s + o.distancePay);
  final sessionSurge = orders.fold<double>(0, (s, o) => s + o.surgeBonus);
  final sessionTips = orders.fold<double>(0, (s, o) => s + o.tipAmount);

  switch (wallet.selectedPeriod) {
    case EarningsPeriod.today:
      return EarningsBreakdown(
        basePay: 280 + sessionBase,
        distancePay: 145 + sessionDist,
        incentives: 95 + sessionSurge,
        tips: 30 + sessionTips,
        adjustments: 15,
      );
    case EarningsPeriod.thisWeek:
      return EarningsBreakdown(
        basePay: 1960 + sessionBase,
        distancePay: 1120 + sessionDist,
        incentives: 680 + sessionSurge,
        tips: 240 + sessionTips,
        adjustments: 50,
      );
    case EarningsPeriod.thisMonth:
      return EarningsBreakdown(
        basePay: 7850 + sessionBase,
        distancePay: 4480 + sessionDist,
        incentives: 2450 + sessionSurge,
        tips: 810 + sessionTips,
        adjustments: 120,
      );
  }
});
