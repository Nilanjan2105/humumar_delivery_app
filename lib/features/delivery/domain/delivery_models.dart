// Domain models for the Humumar Delivery Partner App.
// Mapped to `delevary_user` and `user_login_session` in Hamumar.pdf,
// extended with rider vehicle, documents, bank details, and stats.

enum VehicleType {
  motorcycle('Motorcycle'),
  scooter('Scooter'),
  bicycle('Bicycle'),
  electricScooter('Electric Scooter');

  const VehicleType(this.label);
  final String label;
}

enum DocumentStatus {
  notUploaded('Not Uploaded'),
  uploading('Uploading'),
  underReview('Under Review'),
  verified('Verified'),
  rejected('Rejected');

  const DocumentStatus(this.label);
  final String label;
}

enum DocumentKind {
  profilePhoto('Profile Photograph', 'Clear front-facing rider selfie'),
  drivingLicence('Driving Licence', 'Front & back valid DL copy'),
  aadhaarCard('Aadhaar Card', 'Government identity verification'),
  vehicleRc('Vehicle Registration Certificate (RC)', 'Valid vehicle RC book'),
  vehicleInsurance('Vehicle Insurance', 'Active third-party / comprehensive');

  const DocumentKind(this.title, this.subtitle);
  final String title;
  final String subtitle;
}

enum OverallAccountStatus {
  verified('Verified Partner'),
  pending('Pending Review'),
  rejected('Action Needed');

  const OverallAccountStatus(this.label);
  final String label;
}

/// Maps to `delevary_user` in Hamumar.pdf.
class DeliveryPartnerUser {
  const DeliveryPartnerUser({
    required this.id,
    required this.fullname,
    required this.email,
    required this.mobile,
    required this.dateOfBirth,
    required this.cityLocation,
    this.profilePhotoName,
    this.active = true,
    this.emailVerifiedStatus = true,
    this.mobileVerified = true,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String fullname;
  final String email;
  final String mobile;
  final String dateOfBirth;
  final String cityLocation;
  final String? profilePhotoName;
  final bool active;
  final bool emailVerifiedStatus;
  final bool mobileVerified;
  final DateTime createdAt;
  final DateTime updatedAt;

  String get initials {
    final parts = fullname.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'DP';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  DeliveryPartnerUser copyWith({
    String? fullname,
    String? email,
    String? mobile,
    String? dateOfBirth,
    String? cityLocation,
    String? profilePhotoName,
    bool? active,
    bool? emailVerifiedStatus,
    bool? mobileVerified,
    DateTime? updatedAt,
  }) {
    return DeliveryPartnerUser(
      id: id,
      fullname: fullname ?? this.fullname,
      email: email ?? this.email,
      mobile: mobile ?? this.mobile,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      cityLocation: cityLocation ?? this.cityLocation,
      profilePhotoName: profilePhotoName ?? this.profilePhotoName,
      active: active ?? this.active,
      emailVerifiedStatus: emailVerifiedStatus ?? this.emailVerifiedStatus,
      mobileVerified: mobileVerified ?? this.mobileVerified,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class DeliveryVehicle {
  const DeliveryVehicle({
    required this.vehicleType,
    required this.registrationNumber,
    required this.drivingLicenceNumber,
    required this.vehicleModel,
    required this.vehicleColour,
    this.insuranceExpiry = 'Dec 2027',
  });

  final VehicleType vehicleType;
  final String registrationNumber;
  final String drivingLicenceNumber;
  final String vehicleModel;
  final String vehicleColour;
  final String insuranceExpiry;

  DeliveryVehicle copyWith({
    VehicleType? vehicleType,
    String? registrationNumber,
    String? drivingLicenceNumber,
    String? vehicleModel,
    String? vehicleColour,
    String? insuranceExpiry,
  }) {
    return DeliveryVehicle(
      vehicleType: vehicleType ?? this.vehicleType,
      registrationNumber: registrationNumber ?? this.registrationNumber,
      drivingLicenceNumber: drivingLicenceNumber ?? this.drivingLicenceNumber,
      vehicleModel: vehicleModel ?? this.vehicleModel,
      vehicleColour: vehicleColour ?? this.vehicleColour,
      insuranceExpiry: insuranceExpiry ?? this.insuranceExpiry,
    );
  }
}

class DeliveryDocument {
  const DeliveryDocument({
    required this.kind,
    required this.status,
    this.fileName,
    this.sourceLabel,
    this.progress = 0.0,
  });

  final DocumentKind kind;
  final DocumentStatus status;
  final String? fileName;
  final String? sourceLabel;
  final double progress;

  DeliveryDocument copyWith({
    DocumentStatus? status,
    String? fileName,
    String? sourceLabel,
    double? progress,
  }) {
    return DeliveryDocument(
      kind: kind,
      status: status ?? this.status,
      fileName: fileName ?? this.fileName,
      sourceLabel: sourceLabel ?? this.sourceLabel,
      progress: progress ?? this.progress,
    );
  }
}

class BankDetails {
  const BankDetails({
    required this.accountHolderName,
    required this.bankName,
    required this.accountNumber,
    required this.ifscCode,
    this.lastPayoutLabel = '₹1,840 settled on Monday',
  });

  final String accountHolderName;
  final String bankName;
  final String accountNumber;
  final String ifscCode;
  final String lastPayoutLabel;

  String get maskedAccountNumber {
    final clean = accountNumber.replaceAll(RegExp(r'\s+'), '');
    if (clean.length <= 4) return clean;
    final tail = clean.substring(clean.length - 4);
    return '•••• •••• $tail';
  }

  BankDetails copyWith({
    String? accountHolderName,
    String? bankName,
    String? accountNumber,
    String? ifscCode,
    String? lastPayoutLabel,
  }) {
    return BankDetails(
      accountHolderName: accountHolderName ?? this.accountHolderName,
      bankName: bankName ?? this.bankName,
      accountNumber: accountNumber ?? this.accountNumber,
      ifscCode: ifscCode ?? this.ifscCode,
      lastPayoutLabel: lastPayoutLabel ?? this.lastPayoutLabel,
    );
  }
}

class DeliveryStats {
  const DeliveryStats({
    required this.deliveries,
    required this.rating,
    required this.totalEarnings,
    required this.isOnline,
  });

  final int deliveries;
  final double rating;
  final int totalEarnings;
  final bool isOnline;

  DeliveryStats copyWith({
    int? deliveries,
    double? rating,
    int? totalEarnings,
    bool? isOnline,
  }) {
    return DeliveryStats(
      deliveries: deliveries ?? this.deliveries,
      rating: rating ?? this.rating,
      totalEarnings: totalEarnings ?? this.totalEarnings,
      isOnline: isOnline ?? this.isOnline,
    );
  }
}

/// Maps to `user_login_session` in Hamumar.pdf.
class UserLoginSession {
  const UserLoginSession({
    required this.id,
    required this.userId,
    required this.deviceKey,
    required this.refreshToken,
    required this.loginTime,
  });

  final int id;
  final String userId;
  final String deviceKey;
  final int refreshToken;
  final DateTime loginTime;
}

class DeliveryPartnerState {
  const DeliveryPartnerState({
    required this.user,
    required this.vehicle,
    required this.documents,
    required this.bankDetails,
    required this.stats,
    required this.accountStatus,
    this.session,
    this.isAuthenticated = false,
    this.rememberMe = true,
    this.orderAlertsEnabled = true,
    this.earningAlertsEnabled = true,
    this.language = 'English',
    this.unreadNotifications = 2,
    this.savedRegistrationStep = 0,
  });

  final DeliveryPartnerUser user;
  final DeliveryVehicle vehicle;
  final Map<DocumentKind, DeliveryDocument> documents;
  final BankDetails bankDetails;
  final DeliveryStats stats;
  final OverallAccountStatus accountStatus;
  final UserLoginSession? session;
  final bool isAuthenticated;
  final bool rememberMe;
  final bool orderAlertsEnabled;
  final bool earningAlertsEnabled;
  final String language;
  final int unreadNotifications;
  final int savedRegistrationStep;

  DeliveryPartnerState copyWith({
    DeliveryPartnerUser? user,
    DeliveryVehicle? vehicle,
    Map<DocumentKind, DeliveryDocument>? documents,
    BankDetails? bankDetails,
    DeliveryStats? stats,
    OverallAccountStatus? accountStatus,
    UserLoginSession? session,
    bool? isAuthenticated,
    bool? rememberMe,
    bool? orderAlertsEnabled,
    bool? earningAlertsEnabled,
    String? language,
    int? unreadNotifications,
    int? savedRegistrationStep,
  }) {
    return DeliveryPartnerState(
      user: user ?? this.user,
      vehicle: vehicle ?? this.vehicle,
      documents: documents ?? this.documents,
      bankDetails: bankDetails ?? this.bankDetails,
      stats: stats ?? this.stats,
      accountStatus: accountStatus ?? this.accountStatus,
      session: session ?? this.session,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      rememberMe: rememberMe ?? this.rememberMe,
      orderAlertsEnabled: orderAlertsEnabled ?? this.orderAlertsEnabled,
      earningAlertsEnabled: earningAlertsEnabled ?? this.earningAlertsEnabled,
      language: language ?? this.language,
      unreadNotifications: unreadNotifications ?? this.unreadNotifications,
      savedRegistrationStep:
          savedRegistrationStep ?? this.savedRegistrationStep,
    );
  }
}
