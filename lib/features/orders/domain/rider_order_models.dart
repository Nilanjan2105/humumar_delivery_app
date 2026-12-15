// Domain models for Delivery Partner Orders, Category-specific delivery
// workflows, and 7-stage active delivery progression.

enum OrderVertical {
  food('Food', 'Verify restaurant seal & KOT number'),
  grocery('Grocery', 'Verify bag count & handle fragile items'),
  fashion('Fashion', 'Check outer tamper-proof parcel seal'),
  parcel('Parcel', 'Confirm sender pickup & receiver handover OTP');

  const OrderVertical(this.label, this.handlingInstruction);
  final String label;
  final String handlingInstruction;
}

enum RiderOrderStage {
  incomingRequest('New Request'),
  orderAccepted('Order Accepted'),
  goingToPickup('Going to Pickup'),
  arrivedAtPickup('Arrived at Pickup'),
  orderPickedUp('Order Picked Up'),
  onTheWay('On the Way'),
  arrivedAtDestination('Arrived at Destination'),
  delivered('Delivered'),
  cancelled('Cancelled');

  const RiderOrderStage(this.label);
  final String label;

  bool get isActive =>
      this != incomingRequest &&
      this != delivered &&
      this != cancelled;

  RiderOrderStage? get nextStage {
    switch (this) {
      case RiderOrderStage.incomingRequest:
        return RiderOrderStage.orderAccepted;
      case RiderOrderStage.orderAccepted:
        return RiderOrderStage.goingToPickup;
      case RiderOrderStage.goingToPickup:
        return RiderOrderStage.arrivedAtPickup;
      case RiderOrderStage.arrivedAtPickup:
        return RiderOrderStage.orderPickedUp;
      case RiderOrderStage.orderPickedUp:
        return RiderOrderStage.onTheWay;
      case RiderOrderStage.onTheWay:
        return RiderOrderStage.arrivedAtDestination;
      case RiderOrderStage.arrivedAtDestination:
        return RiderOrderStage.delivered;
      case RiderOrderStage.delivered:
      case RiderOrderStage.cancelled:
        return null;
    }
  }

  String get actionButtonLabel {
    switch (this) {
      case RiderOrderStage.incomingRequest:
        return 'Accept Order';
      case RiderOrderStage.orderAccepted:
        return 'Start Heading to Pickup';
      case RiderOrderStage.goingToPickup:
        return 'Arrived at Pickup';
      case RiderOrderStage.arrivedAtPickup:
        return 'Confirm Order Picked Up';
      case RiderOrderStage.orderPickedUp:
        return 'Start Delivery Trip';
      case RiderOrderStage.onTheWay:
        return 'Arrived at Destination';
      case RiderOrderStage.arrivedAtDestination:
        return 'Verify OTP & Complete Delivery';
      case RiderOrderStage.delivered:
        return 'Delivered';
      case RiderOrderStage.cancelled:
        return 'Cancelled';
    }
  }

  double get routeProgress {
    switch (this) {
      case RiderOrderStage.incomingRequest:
      case RiderOrderStage.orderAccepted:
        return 0.12;
      case RiderOrderStage.goingToPickup:
        return 0.28;
      case RiderOrderStage.arrivedAtPickup:
        return 0.45;
      case RiderOrderStage.orderPickedUp:
        return 0.56;
      case RiderOrderStage.onTheWay:
        return 0.78;
      case RiderOrderStage.arrivedAtDestination:
        return 0.96;
      case RiderOrderStage.delivered:
        return 1.0;
      case RiderOrderStage.cancelled:
        return 0.0;
    }
  }
}

class RiderOrder {
  const RiderOrder({
    required this.id,
    required this.invoiceId,
    required this.vertical,
    required this.merchantName,
    required this.merchantPhone,
    required this.pickupAddress,
    required this.customerName,
    required this.customerPhone,
    required this.dropAddress,
    required this.distanceKm,
    required this.estimatedMinutes,
    required this.itemCount,
    required this.basePay,
    required this.distancePay,
    required this.surgeBonus,
    required this.tipAmount,
    required this.pickupPin,
    required this.deliveryOtp,
    required this.stage,
    required this.assignedAt,
    this.completedAt,
    this.handlingNote = '',
    this.cancellationReason,
  });

  final String id;
  final String invoiceId;
  final OrderVertical vertical;
  final String merchantName;
  final String merchantPhone;
  final String pickupAddress;
  final String customerName;
  final String customerPhone;
  final String dropAddress;
  final double distanceKm;
  final int estimatedMinutes;
  final int itemCount;
  final double basePay;
  final double distancePay;
  final double surgeBonus;
  final double tipAmount;
  final String pickupPin;
  final String deliveryOtp;
  final RiderOrderStage stage;
  final DateTime assignedAt;
  final DateTime? completedAt;
  final String handlingNote;
  final String? cancellationReason;

  double get totalPayout => basePay + distancePay + surgeBonus + tipAmount;

  RiderOrder copyWith({
    RiderOrderStage? stage,
    DateTime? completedAt,
    String? cancellationReason,
  }) {
    return RiderOrder(
      id: id,
      invoiceId: invoiceId,
      vertical: vertical,
      merchantName: merchantName,
      merchantPhone: merchantPhone,
      pickupAddress: pickupAddress,
      customerName: customerName,
      customerPhone: customerPhone,
      dropAddress: dropAddress,
      distanceKm: distanceKm,
      estimatedMinutes: estimatedMinutes,
      itemCount: itemCount,
      basePay: basePay,
      distancePay: distancePay,
      surgeBonus: surgeBonus,
      tipAmount: tipAmount,
      pickupPin: pickupPin,
      deliveryOtp: deliveryOtp,
      stage: stage ?? this.stage,
      assignedAt: assignedAt,
      completedAt: completedAt ?? this.completedAt,
      handlingNote: handlingNote,
      cancellationReason: cancellationReason ?? this.cancellationReason,
    );
  }
}
