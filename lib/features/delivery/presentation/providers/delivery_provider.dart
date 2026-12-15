import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/delivery_models.dart';

class DeliveryPartnerNotifier extends StateNotifier<DeliveryPartnerState> {
  DeliveryPartnerNotifier() : super(_initialState());

  static DeliveryPartnerState _initialState() {
    final now = DateTime.now();
    const userId = 'd-user-44a1-9e02';

    return DeliveryPartnerState(
      user: DeliveryPartnerUser(
        id: userId,
        fullname: 'Nilanjan Paul',
        email: 'nilanjan.paul@humumar.in',
        mobile: '+91 98765 43210',
        dateOfBirth: '14 Aug 1998',
        cityLocation: 'Kolkata, West Bengal',
        profilePhotoName: 'nilanjan_avatar.jpg',
        active: true,
        emailVerifiedStatus: true,
        mobileVerified: true,
        createdAt: now.subtract(const Duration(days: 45)),
        updatedAt: now,
      ),
      vehicle: const DeliveryVehicle(
        vehicleType: VehicleType.scooter,
        registrationNumber: 'WB 06 AB 4829',
        drivingLicenceNumber: 'WB06-20190048192',
        vehicleModel: 'Honda Activa 6G',
        vehicleColour: 'Rebel Red',
        insuranceExpiry: 'Dec 2027',
      ),
      documents: {
        DocumentKind.profilePhoto: const DeliveryDocument(
          kind: DocumentKind.profilePhoto,
          status: DocumentStatus.verified,
          fileName: 'rider_selfie.jpg',
          sourceLabel: 'Camera',
          progress: 1.0,
        ),
        DocumentKind.drivingLicence: const DeliveryDocument(
          kind: DocumentKind.drivingLicence,
          status: DocumentStatus.verified,
          fileName: 'driving_licence_wb06.pdf',
          sourceLabel: 'Gallery',
          progress: 1.0,
        ),
        DocumentKind.aadhaarCard: const DeliveryDocument(
          kind: DocumentKind.aadhaarCard,
          status: DocumentStatus.verified,
          fileName: 'aadhaar_masked.jpg',
          sourceLabel: 'Gallery',
          progress: 1.0,
        ),
        DocumentKind.vehicleRc: const DeliveryDocument(
          kind: DocumentKind.vehicleRc,
          status: DocumentStatus.underReview,
          fileName: 'vehicle_rc_2025.jpg',
          sourceLabel: 'Camera',
          progress: 1.0,
        ),
        DocumentKind.vehicleInsurance: const DeliveryDocument(
          kind: DocumentKind.vehicleInsurance,
          status: DocumentStatus.verified,
          fileName: 'insurance_policy.pdf',
          sourceLabel: 'Gallery',
          progress: 1.0,
        ),
      },
      bankDetails: const BankDetails(
        accountHolderName: 'Nilanjan Paul',
        bankName: 'State Bank of India',
        accountNumber: '384910294821',
        ifscCode: 'SBIN0001842',
      ),
      stats: const DeliveryStats(
        deliveries: 142,
        rating: 4.8,
        totalEarnings: 4250,
        isOnline: true,
      ),
      accountStatus: OverallAccountStatus.verified,
      session: UserLoginSession(
        id: 1,
        userId: userId,
        deviceKey: 'flutter-delivery-device-01',
        refreshToken: 912481,
        loginTime: now,
      ),
    );
  }

  void login({required String mobile, bool rememberMe = true}) {
    final now = DateTime.now();
    state = state.copyWith(
      isAuthenticated: true,
      rememberMe: rememberMe,
      session: UserLoginSession(
        id: (state.session?.id ?? 0) + 1,
        userId: state.user.id,
        deviceKey: 'flutter-delivery-device-01',
        refreshToken: now.millisecondsSinceEpoch % 999999,
        loginTime: now,
      ),
    );
  }

  void logout() {
    state = state.copyWith(
      isAuthenticated: false,
      session: null,
    );
  }

  void toggleOnlineStatus() {
    state = state.copyWith(
      stats: state.stats.copyWith(isOnline: !state.stats.isOnline),
    );
  }

  void recordCompletedDelivery(double payout) {
    state = state.copyWith(
      stats: state.stats.copyWith(
        deliveries: state.stats.deliveries + 1,
        totalEarnings: state.stats.totalEarnings + payout.round(),
      ),
    );
  }

  void saveRegistrationProgress(int stepIndex) {
    state = state.copyWith(savedRegistrationStep: stepIndex);
  }

  void registerPartner({
    required String fullname,
    required String mobile,
    required String email,
    required String dateOfBirth,
    required String cityLocation,
    String? profilePhotoName,
    required VehicleType vehicleType,
    required String registrationNumber,
    required String drivingLicenceNumber,
    required String vehicleModel,
    required String vehicleColour,
    required Map<DocumentKind, DeliveryDocument> uploadedDocuments,
  }) {
    final now = DateTime.now();
    final newUserId = 'd-user-${now.millisecondsSinceEpoch}';
    final cleanMobile =
        mobile.trim().startsWith('+91') ? mobile.trim() : '+91 ${mobile.trim()}';

    state = state.copyWith(
      user: DeliveryPartnerUser(
        id: newUserId,
        fullname: fullname.trim(),
        email: email.trim().isEmpty
            ? 'rider.${now.millisecondsSinceEpoch % 1000}@humumar.in'
            : email.trim(),
        mobile: cleanMobile,
        dateOfBirth: dateOfBirth.trim(),
        cityLocation: cityLocation.trim(),
        profilePhotoName: profilePhotoName,
        active: true,
        emailVerifiedStatus: email.trim().isNotEmpty,
        mobileVerified: true,
        createdAt: now,
        updatedAt: now,
      ),
      vehicle: DeliveryVehicle(
        vehicleType: vehicleType,
        registrationNumber: registrationNumber.trim().toUpperCase(),
        drivingLicenceNumber: drivingLicenceNumber.trim().toUpperCase(),
        vehicleModel: vehicleModel.trim(),
        vehicleColour: vehicleColour.trim(),
      ),
      documents: Map<DocumentKind, DeliveryDocument>.from(uploadedDocuments),
      bankDetails: state.bankDetails.copyWith(
        accountHolderName: fullname.trim(),
      ),
      stats: const DeliveryStats(
        deliveries: 0,
        rating: 5.0,
        totalEarnings: 0,
        isOnline: false,
      ),
      accountStatus: OverallAccountStatus.pending,
      savedRegistrationStep: 0,
      unreadNotifications: 1,
    );
  }

  void updatePersonalInfo({
    required String fullname,
    required String mobile,
    required String email,
    required String dateOfBirth,
    required String cityLocation,
  }) {
    state = state.copyWith(
      user: state.user.copyWith(
        fullname: fullname.trim(),
        mobile: mobile.trim(),
        email: email.trim(),
        dateOfBirth: dateOfBirth.trim(),
        cityLocation: cityLocation.trim(),
        updatedAt: DateTime.now(),
      ),
    );
  }

  void updateVehicleInfo({
    required VehicleType vehicleType,
    required String registrationNumber,
    required String drivingLicenceNumber,
    required String vehicleModel,
    required String vehicleColour,
  }) {
    state = state.copyWith(
      vehicle: state.vehicle.copyWith(
        vehicleType: vehicleType,
        registrationNumber: registrationNumber.trim().toUpperCase(),
        drivingLicenceNumber: drivingLicenceNumber.trim().toUpperCase(),
        vehicleModel: vehicleModel.trim(),
        vehicleColour: vehicleColour.trim(),
      ),
    );
  }

  void updateBankDetails({
    required String accountHolderName,
    required String bankName,
    required String accountNumber,
    required String ifscCode,
  }) {
    state = state.copyWith(
      bankDetails: state.bankDetails.copyWith(
        accountHolderName: accountHolderName.trim(),
        bankName: bankName.trim(),
        accountNumber: accountNumber.trim(),
        ifscCode: ifscCode.trim().toUpperCase(),
      ),
    );
  }

  void updateDocument(DocumentKind kind, DeliveryDocument document) {
    final updated = Map<DocumentKind, DeliveryDocument>.from(state.documents);
    updated[kind] = document;
    state = state.copyWith(documents: updated);
  }

  void updatePreferences({
    bool? orderAlerts,
    bool? earningAlerts,
    String? language,
  }) {
    state = state.copyWith(
      orderAlertsEnabled: orderAlerts ?? state.orderAlertsEnabled,
      earningAlertsEnabled: earningAlerts ?? state.earningAlertsEnabled,
      language: language ?? state.language,
    );
  }

  void clearNotifications() {
    state = state.copyWith(unreadNotifications: 0);
  }
}

final deliveryPartnerProvider =
    StateNotifierProvider<DeliveryPartnerNotifier, DeliveryPartnerState>(
  (ref) => DeliveryPartnerNotifier(),
);
