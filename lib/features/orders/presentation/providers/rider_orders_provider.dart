import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/rider_order_models.dart';

class RiderOrdersState {
  const RiderOrdersState({
    required this.orders,
    this.dailyTargetGoal = 10,
    this.todayBaseCompleted = 7,
  });

  final List<RiderOrder> orders;
  final int dailyTargetGoal;
  final int todayBaseCompleted;

  List<RiderOrder> get incomingRequests => orders
      .where((o) => o.stage == RiderOrderStage.incomingRequest)
      .toList();

  List<RiderOrder> get activeOrders =>
      orders.where((o) => o.stage.isActive).toList();

  List<RiderOrder> get completedOrders =>
      orders.where((o) => o.stage == RiderOrderStage.delivered).toList();

  List<RiderOrder> get cancelledOrders =>
      orders.where((o) => o.stage == RiderOrderStage.cancelled).toList();

  int get todayCompletedCount {
    final sessionDelivered = completedOrders
        .where(
          (o) =>
              o.completedAt != null &&
              DateTime.now().difference(o.completedAt!).inHours < 12,
        )
        .length;
    // Keep initial 7 completed today when initial seeded 2 delivered orders are included.
    return (todayBaseCompleted + (sessionDelivered - 2).clamp(0, 50))
        .clamp(0, 999);
  }

  double get todaySessionEarned {
    return completedOrders.fold<double>(
      0,
      (sum, order) => sum + order.totalPayout,
    );
  }

  RiderOrder? byId(String id) {
    for (final order in orders) {
      if (order.id == id) return order;
    }
    return null;
  }

  RiderOrdersState copyWith({
    List<RiderOrder>? orders,
  }) {
    return RiderOrdersState(
      orders: orders ?? this.orders,
      dailyTargetGoal: dailyTargetGoal,
      todayBaseCompleted: todayBaseCompleted,
    );
  }
}

class RiderOrdersNotifier extends StateNotifier<RiderOrdersState> {
  RiderOrdersNotifier() : super(RiderOrdersState(orders: _seedOrders()));

  static List<RiderOrder> _seedOrders() {
    final now = DateTime.now();
    return [
      RiderOrder(
        id: 'rd-301',
        invoiceId: 'HM-2026-2041',
        vertical: OrderVertical.grocery,
        merchantName: 'Fresh Mart',
        merchantPhone: '+91 98765 43210',
        pickupAddress: 'Park Street, Sector 3, Kolkata',
        customerName: 'Ananya Sen',
        customerPhone: '+91 98301 22410',
        dropAddress: 'Lake Market Road, Ballygunge',
        distanceKm: 2.8,
        estimatedMinutes: 16,
        itemCount: 4,
        basePay: 35,
        distancePay: 19,
        surgeBonus: 10,
        tipAmount: 0,
        pickupPin: '2041',
        deliveryOtp: '4821',
        stage: RiderOrderStage.incomingRequest,
        assignedAt: now.subtract(const Duration(minutes: 1)),
        handlingNote: '2 grocery bags • Keep dairy pack upright',
      ),
      RiderOrder(
        id: 'rd-300',
        invoiceId: 'HM-2026-2038',
        vertical: OrderVertical.food,
        merchantName: 'Sweet Tooth Cafe',
        merchantPhone: '+91 98310 11800',
        pickupAddress: 'Camac Street, Block B',
        customerName: 'Sourav Chatterjee',
        customerPhone: '+91 90074 55109',
        dropAddress: 'Shakespeare Sarani, Flat 4C',
        distanceKm: 2.1,
        estimatedMinutes: 14,
        itemCount: 2,
        basePay: 32,
        distancePay: 14,
        surgeBonus: 12,
        tipAmount: 15,
        pickupPin: '8812',
        deliveryOtp: '7194',
        stage: RiderOrderStage.goingToPickup,
        assignedAt: now.subtract(const Duration(minutes: 7)),
        handlingNote: 'Hot beverage cup + waffle box • Avoid tilting',
      ),
      RiderOrder(
        id: 'rd-299',
        invoiceId: 'HM-2026-2029',
        vertical: OrderVertical.parcel,
        merchantName: 'Metro Hub Express',
        merchantPhone: '+91 98309 44100',
        pickupAddress: 'Esplanade Metro Gate 1',
        customerName: 'Debashis Roy',
        customerPhone: '+91 97480 11298',
        dropAddress: 'Salt Lake Sector 1, BD Block',
        distanceKm: 6.4,
        estimatedMinutes: 26,
        itemCount: 1,
        basePay: 45,
        distancePay: 38,
        surgeBonus: 15,
        tipAmount: 20,
        pickupPin: '5109',
        deliveryOtp: '9912',
        stage: RiderOrderStage.delivered,
        assignedAt: now.subtract(const Duration(hours: 2)),
        completedAt: now.subtract(const Duration(hours: 1, minutes: 32)),
        handlingNote: 'Document envelope • Collect signature/OTP',
      ),
      RiderOrder(
        id: 'rd-298',
        invoiceId: 'HM-2026-2024',
        vertical: OrderVertical.fashion,
        merchantName: 'Urban Loom Studio',
        merchantPhone: '+91 98304 51099',
        pickupAddress: 'Gariahat Crossing',
        customerName: 'Rituja Das',
        customerPhone: '+91 98300 44123',
        dropAddress: 'Elgin Road, Bhawanipore',
        distanceKm: 3.2,
        estimatedMinutes: 18,
        itemCount: 2,
        basePay: 35,
        distancePay: 22,
        surgeBonus: 0,
        tipAmount: 10,
        pickupPin: '3321',
        deliveryOtp: '6401',
        stage: RiderOrderStage.delivered,
        assignedAt: now.subtract(const Duration(hours: 4)),
        completedAt: now.subtract(const Duration(hours: 3, minutes: 38)),
        handlingNote: 'Sealed apparel bag • Handle clean',
      ),
      RiderOrder(
        id: 'rd-297',
        invoiceId: 'HM-2026-2018',
        vertical: OrderVertical.grocery,
        merchantName: 'Green Basket Mart',
        merchantPhone: '+91 98311 77420',
        pickupAddress: 'New Alipore Block M',
        customerName: 'Kunal Bose',
        customerPhone: '+91 98741 80012',
        dropAddress: 'Tollygunge Circular Rd',
        distanceKm: 1.9,
        estimatedMinutes: 12,
        itemCount: 3,
        basePay: 30,
        distancePay: 12,
        surgeBonus: 0,
        tipAmount: 0,
        pickupPin: '1102',
        deliveryOtp: '1102',
        stage: RiderOrderStage.cancelled,
        assignedAt: now.subtract(const Duration(hours: 6)),
        cancellationReason: 'Customer unreachable after 3 call attempts',
      ),
    ];
  }

  void acceptRequest(String orderId) {
    _updateStage(orderId, RiderOrderStage.orderAccepted);
  }

  void rejectRequest(String orderId) {
    final updated = state.orders
        .map(
          (o) => o.id == orderId
              ? o.copyWith(
                  stage: RiderOrderStage.cancelled,
                  cancellationReason: 'Declined by delivery partner',
                )
              : o,
        )
        .toList();
    state = state.copyWith(orders: updated);
  }

  void advanceStage(String orderId) {
    final order = state.byId(orderId);
    if (order == null) return;
    final next = order.stage.nextStage;
    if (next == null) return;
    _updateStage(
      orderId,
      next,
      completedAt: next == RiderOrderStage.delivered ? DateTime.now() : null,
    );
  }

  void cancelWithReason(String orderId, String reason) {
    final updated = state.orders
        .map(
          (o) => o.id == orderId
              ? o.copyWith(
                  stage: RiderOrderStage.cancelled,
                  cancellationReason: reason,
                )
              : o,
        )
        .toList();
    state = state.copyWith(orders: updated);
  }

  void simulateIncomingRequest() {
    final now = DateTime.now();
    final idSuffix = now.millisecondsSinceEpoch % 10000;
    final fresh = RiderOrder(
      id: 'rd-$idSuffix',
      invoiceId: 'HM-2026-$idSuffix',
      vertical: OrderVertical.food,
      merchantName: 'Biryani House Express',
      merchantPhone: '+91 98302 99011',
      pickupAddress: 'Park Circus 7 Point',
      customerName: 'Pratik Ghosh',
      customerPhone: '+91 98744 21098',
      dropAddress: 'Salt Lake FD Block',
      distanceKm: 3.6,
      estimatedMinutes: 19,
      itemCount: 3,
      basePay: 38,
      distancePay: 24,
      surgeBonus: 15,
      tipAmount: 0,
      pickupPin: '6190',
      deliveryOtp: '5514',
      stage: RiderOrderStage.incomingRequest,
      assignedAt: now,
      handlingNote: 'Keep thermal bag zipped • Collect OTP at door',
    );
    state = state.copyWith(orders: [fresh, ...state.orders]);
  }

  void _updateStage(
    String orderId,
    RiderOrderStage stage, {
    DateTime? completedAt,
  }) {
    final updated = state.orders
        .map(
          (o) => o.id == orderId
              ? o.copyWith(stage: stage, completedAt: completedAt)
              : o,
        )
        .toList();
    state = state.copyWith(orders: updated);
  }
}

final riderOrdersProvider =
    StateNotifierProvider<RiderOrdersNotifier, RiderOrdersState>((ref) {
  return RiderOrdersNotifier();
});
