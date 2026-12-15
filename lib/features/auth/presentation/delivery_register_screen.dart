import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../shared/widgets/custom_input.dart';
import '../../../shared/widgets/delivery_rider_illustration.dart';
import '../../../shared/widgets/document_upload_card.dart';
import '../../../shared/widgets/humumar_header.dart';
import '../../../shared/widgets/password_input.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/status_badge.dart';
import '../../../shared/widgets/step_progress.dart';
import '../../delivery/domain/delivery_models.dart';
import '../../delivery/presentation/providers/delivery_provider.dart';

class DeliveryRegisterScreen extends ConsumerStatefulWidget {
  const DeliveryRegisterScreen({super.key});

  @override
  ConsumerState<DeliveryRegisterScreen> createState() =>
      _DeliveryRegisterScreenState();
}

class _DeliveryRegisterScreenState
    extends ConsumerState<DeliveryRegisterScreen> {
  int _currentStep = 0;
  bool _isSubmitting = false;

  final _step1FormKey = GlobalKey<FormState>();
  final _step2FormKey = GlobalKey<FormState>();

  // Step 1: Personal Information
  String? _profilePhotoName;
  final _fullNameCtrl = TextEditingController();
  final _mobileCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _dobCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmPasswordCtrl = TextEditingController();
  bool _isMobileOtpVerified = false;

  // Step 2: Vehicle Details
  VehicleType _vehicleType = VehicleType.scooter;
  final _regNumberCtrl = TextEditingController();
  final _licenceCtrl = TextEditingController();
  final _vehicleModelCtrl = TextEditingController();
  final _vehicleColourCtrl = TextEditingController();

  // Step 3: Documents & Consent
  late Map<DocumentKind, DeliveryDocument> _documents;
  bool _acceptedTerms = false;

  @override
  void initState() {
    super.initState();
    _documents = {
      for (final kind in DocumentKind.values)
        kind: DeliveryDocument(
          kind: kind,
          status: DocumentStatus.notUploaded,
        ),
    };
  }

  @override
  void dispose() {
    _fullNameCtrl.dispose();
    _mobileCtrl.dispose();
    _emailCtrl.dispose();
    _dobCtrl.dispose();
    _cityCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmPasswordCtrl.dispose();
    _regNumberCtrl.dispose();
    _licenceCtrl.dispose();
    _vehicleModelCtrl.dispose();
    _vehicleColourCtrl.dispose();
    super.dispose();
  }

  void _handleBack() {
    if (_currentStep > 0) {
      setState(() => _currentStep -= 1);
    } else {
      context.go('/login');
    }
  }

  void _handleContinue() {
    if (_currentStep == 0) {
      if (!(_step1FormKey.currentState?.validate() ?? false)) return;
      ref.read(deliveryPartnerProvider.notifier).saveRegistrationProgress(1);
      setState(() => _currentStep = 1);
    } else if (_currentStep == 1) {
      if (!(_step2FormKey.currentState?.validate() ?? false)) return;
      ref.read(deliveryPartnerProvider.notifier).saveRegistrationProgress(2);
      setState(() => _currentStep = 2);
    } else {
      _submitRegistration();
    }
  }

  Future<void> _pickDateOfBirth() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(1998, 8, 14),
      firstDate: DateTime(1960),
      lastDate: DateTime.now().subtract(const Duration(days: 365 * 18)),
    );
    if (picked != null) {
      const months = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec',
      ];
      setState(() {
        _dobCtrl.text =
            '${picked.day.toString().padLeft(2, '0')} ${months[picked.month - 1]} ${picked.year}';
      });
    }
  }

  void _showMobileOtpDialog() {
    final digits = _mobileCtrl.text.replaceAll(RegExp(r'\D'), '');
    if (digits.length != 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid 10-digit mobile number first'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    final otpCtrl = TextEditingController(text: '482910');
    showDialog<void>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: AppColors.surfaceContainerLowest,
        shape: RoundedRectangleBorder(
          borderRadius: AppDimensions.roundedLg,
          side: const BorderSide(color: AppColors.borderLight),
        ),
        title: const Text('Verify Mobile Number'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Enter the 6-digit OTP sent to +91 $digits',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: otpCtrl,
              keyboardType: TextInputType.number,
              maxLength: 6,
              decoration: const InputDecoration(
                counterText: '',
                hintText: '6-digit OTP',
                prefixIcon: Icon(Icons.pin_outlined),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(dialogCtx).pop();
              setState(() => _isMobileOtpVerified = true);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Mobile number verified with OTP!'),
                  backgroundColor: AppColors.emeraldGreen,
                ),
              );
            },
            style: ElevatedButton.styleFrom(minimumSize: const Size(96, 42)),
            child: const Text('Verify'),
          ),
        ],
      ),
    );
  }

  void _pickProfilePhoto(String source) {
    setState(() {
      _profilePhotoName = 'rider_photo_${source.toLowerCase()}.jpg';
      _documents[DocumentKind.profilePhoto] = DeliveryDocument(
        kind: DocumentKind.profilePhoto,
        status: DocumentStatus.verified,
        fileName: _profilePhotoName,
        sourceLabel: source,
        progress: 1.0,
      );
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Profile photo attached from $source'),
        backgroundColor: AppColors.emeraldGreen,
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void _showProfilePhotoPicker() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surfaceContainerLowest,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetCtx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Upload Profile Photograph',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 12),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const CircleAvatar(
                  backgroundColor: AppColors.primaryFixed,
                  child: Icon(Icons.camera_alt_outlined, color: AppColors.primary),
                ),
                title: const Text('Take Selfie with Camera'),
                onTap: () {
                  Navigator.of(sheetCtx).pop();
                  _pickProfilePhoto('Camera');
                },
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const CircleAvatar(
                  backgroundColor: AppColors.emeraldTint,
                  child: Icon(
                    Icons.photo_library_outlined,
                    color: AppColors.emeraldGreen,
                  ),
                ),
                title: const Text('Select from Gallery'),
                onTap: () {
                  Navigator.of(sheetCtx).pop();
                  _pickProfilePhoto('Gallery');
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _simulateDocumentUpload(DocumentKind kind, String source) async {
    final ext = kind == DocumentKind.drivingLicence ? 'pdf' : 'jpg';
    final fileName = '${kind.name}_${source.toLowerCase()}.$ext';

    setState(() {
      _documents[kind] = DeliveryDocument(
        kind: kind,
        status: DocumentStatus.uploading,
        fileName: fileName,
        sourceLabel: source,
        progress: 0.35,
      );
    });

    await Future<void>.delayed(const Duration(milliseconds: 220));
    if (!mounted) return;
    setState(() {
      _documents[kind] = _documents[kind]!.copyWith(progress: 0.78);
    });

    await Future<void>.delayed(const Duration(milliseconds: 220));
    if (!mounted) return;
    setState(() {
      _documents[kind] = DeliveryDocument(
        kind: kind,
        status: kind == DocumentKind.profilePhoto
            ? DocumentStatus.verified
            : DocumentStatus.underReview,
        fileName: fileName,
        sourceLabel: source,
        progress: 1.0,
      );
    });
  }

  void _previewDocument(DeliveryDocument doc) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfaceContainerLowest,
        shape: RoundedRectangleBorder(
          borderRadius: AppDimensions.roundedLg,
          side: const BorderSide(color: AppColors.borderLight),
        ),
        title: Text(doc.kind.title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: double.infinity,
              height: 150,
              decoration: BoxDecoration(
                color: AppColors.surfaceContainerLow,
                borderRadius: AppDimensions.roundedMd,
                border: Border.all(color: AppColors.borderLight),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.description_outlined,
                    size: 46,
                    color: AppColors.primary,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    doc.fileName ?? 'document.jpg',
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  const SizedBox(height: 4),
                  StatusBadge.fromDocumentStatus(doc.status),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _submitRegistration() async {
    final missingDocs = _documents.values
        .where((d) => d.status == DocumentStatus.notUploaded)
        .toList();

    if (missingDocs.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please upload ${missingDocs.first.kind.title} (${missingDocs.length} remaining)',
          ),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    if (!_acceptedTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please accept Terms & Conditions and Privacy Policy to continue',
          ),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    await Future<void>.delayed(const Duration(milliseconds: 550));
    if (!mounted) return;

    ref.read(deliveryPartnerProvider.notifier).registerPartner(
          fullname: _fullNameCtrl.text,
          mobile: _mobileCtrl.text,
          email: _emailCtrl.text,
          dateOfBirth: _dobCtrl.text,
          cityLocation: _cityCtrl.text,
          profilePhotoName: _profilePhotoName,
          vehicleType: _vehicleType,
          registrationNumber: _regNumberCtrl.text,
          drivingLicenceNumber: _licenceCtrl.text,
          vehicleModel: _vehicleModelCtrl.text,
          vehicleColour: _vehicleColourCtrl.text,
          uploadedDocuments: _documents,
        );

    setState(() => _isSubmitting = false);

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: AppColors.surfaceContainerLowest,
        shape: RoundedRectangleBorder(
          borderRadius: AppDimensions.roundedLg,
          side: const BorderSide(color: AppColors.borderLight),
        ),
        contentPadding: const EdgeInsets.all(24),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 68,
              height: 68,
              decoration: const BoxDecoration(
                color: AppColors.emeraldTint,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_circle_outline_rounded,
                color: AppColors.emeraldGreen,
                size: 38,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Registration Submitted!',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Your delivery partner profile and documents have been submitted for verification.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
            ),
            const SizedBox(height: 14),
            const StatusBadge(
              label: 'Document Verification: Pending Review',
              backgroundColor: AppColors.amberBg,
              foregroundColor: AppColors.amberText,
              icon: Icons.hourglass_top_rounded,
            ),
            const SizedBox(height: 22),
            PrimaryButton(
              label: 'Go to Login',
              onPressed: () {
                Navigator.of(dialogCtx).pop();
                context.go('/login');
              },
            ),
            const SizedBox(height: 10),
            SecondaryButton(
              label: 'Track Verification Status',
              onPressed: () {
                Navigator.of(dialogCtx).pop();
                context.go('/verification-status');
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        child: Column(
          children: [
            HumumarHeader(
              showBackButton: true,
              showCornerRider: true,
              onBack: _handleBack,
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              child: Column(
                children: [
                  Text(
                    'Create Account',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Join our delivery partner community',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                  ),
                  const SizedBox(height: 20),

                  // 3-step horizontal progress indicator
                  StepProgress(
                    currentStep: _currentStep,
                    onStepTap: (idx) {
                      if (idx < _currentStep) {
                        setState(() => _currentStep = idx);
                      }
                    },
                  ),
                  const SizedBox(height: 22),

                  if (_currentStep == 0) _buildStep1Personal(context),
                  if (_currentStep == 1) _buildStep2Vehicle(context),
                  if (_currentStep == 2) _buildStep3Documents(context),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep1Personal(BuildContext context) {
    return Form(
      key: _step1FormKey,
      child: Column(
        children: [
          // Profile Photo Upload Avatar
          GestureDetector(
            onTap: _showProfilePhotoPicker,
            child: Column(
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: 84,
                      height: 84,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: _profilePhotoName != null
                              ? AppColors.emeraldGreen
                              : AppColors.primaryFixed,
                          width: 2.5,
                        ),
                      ),
                      child: const ClipOval(
                        child: DeliveryRiderBustIllustration(),
                      ),
                    ),
                    Positioned(
                      right: -2,
                      bottom: -2,
                      child: Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: AppColors.surfaceContainerLowest,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.borderLight),
                          boxShadow: AppDimensions.shadowCard,
                        ),
                        child: Icon(
                          _profilePhotoName != null
                              ? Icons.check_circle_rounded
                              : Icons.camera_alt_outlined,
                          size: 16,
                          color: _profilePhotoName != null
                              ? AppColors.emeraldGreen
                              : AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  _profilePhotoName ?? 'Tap to upload profile photo',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: _profilePhotoName != null
                            ? AppColors.emeraldGreen
                            : AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          CustomInput(
            label: 'Full Name',
            hintText: 'e.g. Nilanjan Paul',
            prefixIcon: Icons.person_outline_rounded,
            controller: _fullNameCtrl,
            isRequired: true,
            textCapitalization: TextCapitalization.words,
            validator: (v) => (v == null || v.trim().isEmpty)
                ? 'Full name is required'
                : null,
          ),
          const SizedBox(height: 14),

          MobileNumberInput(
            controller: _mobileCtrl,
            trailingAction: Padding(
              padding: const EdgeInsets.only(right: 6),
              child: TextButton(
                onPressed: _isMobileOtpVerified ? null : _showMobileOtpDialog,
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  minimumSize: const Size(0, 34),
                ),
                child: Text(
                  _isMobileOtpVerified ? 'Verified ✓' : 'Verify OTP',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: _isMobileOtpVerified
                            ? AppColors.emeraldGreen
                            : AppColors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
            ),
            validator: (v) {
              final digits = (v ?? '').replaceAll(RegExp(r'\D'), '');
              if (digits.length != 10) {
                return 'Enter a valid 10-digit mobile number';
              }
              return null;
            },
          ),
          const SizedBox(height: 14),

          CustomInput(
            label: 'Email Address',
            hintText: 'you@example.com',
            prefixIcon: Icons.mail_outline_rounded,
            controller: _emailCtrl,
            keyboardType: TextInputType.emailAddress,
            isOptional: true,
            validator: (v) {
              final val = (v ?? '').trim();
              if (val.isNotEmpty && !val.contains('@')) {
                return 'Enter a valid email address';
              }
              return null;
            },
          ),
          const SizedBox(height: 14),

          CustomInput(
            label: 'Date of Birth',
            hintText: 'DD MMM YYYY',
            prefixIcon: Icons.calendar_today_outlined,
            controller: _dobCtrl,
            isRequired: true,
            readOnly: true,
            onTap: _pickDateOfBirth,
            validator: (v) => (v == null || v.trim().isEmpty)
                ? 'Please select your date of birth'
                : null,
          ),
          const SizedBox(height: 14),

          CustomInput(
            label: 'City / Location',
            hintText: 'e.g. Kolkata, West Bengal',
            prefixIcon: Icons.location_on_outlined,
            controller: _cityCtrl,
            isRequired: true,
            textCapitalization: TextCapitalization.words,
            validator: (v) => (v == null || v.trim().isEmpty)
                ? 'City / location is required'
                : null,
          ),
          const SizedBox(height: 14),

          PasswordInput(
            label: 'Create Password',
            hintText: 'Min. 8 characters',
            controller: _passwordCtrl,
            isRequired: true,
            validator: (v) {
              if (v == null || v.length < 8) {
                return 'Password must be at least 8 characters';
              }
              return null;
            },
          ),
          const SizedBox(height: 14),

          PasswordInput(
            label: 'Confirm Password',
            hintText: 'Re-enter password',
            controller: _confirmPasswordCtrl,
            isRequired: true,
            validator: (v) {
              if (v == null || v.isEmpty) {
                return 'Please confirm your password';
              }
              if (v != _passwordCtrl.text) {
                return 'Passwords do not match';
              }
              return null;
            },
          ),
          const SizedBox(height: 22),

          PrimaryButton(
            label: 'Continue',
            trailingIcon: Icons.arrow_forward_rounded,
            onPressed: _handleContinue,
          ),
          const SizedBox(height: 12),

          TextButton(
            onPressed: () => context.go('/login'),
            child: Text.rich(
              TextSpan(
                text: 'Already have an account? ',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textPrimary,
                    ),
                children: const [
                  TextSpan(
                    text: 'Login',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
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

  Widget _buildStep2Vehicle(BuildContext context) {
    final requiresRegistration = _vehicleType != VehicleType.bicycle;

    return Form(
      key: _step2FormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text.rich(
            TextSpan(
              text: 'Vehicle Type',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
              children: const [
                TextSpan(
                  text: ' *',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          DropdownButtonFormField<VehicleType>(
            initialValue: _vehicleType,
            decoration: const InputDecoration(
              prefixIcon: Icon(
                Icons.two_wheeler_outlined,
                color: AppColors.textSecondary,
              ),
            ),
            items: VehicleType.values.map((type) {
              return DropdownMenuItem(
                value: type,
                child: Text(type.label),
              );
            }).toList(),
            onChanged: (val) {
              if (val != null) setState(() => _vehicleType = val);
            },
          ),
          const SizedBox(height: 14),

          CustomInput(
            label: 'Vehicle Registration Number',
            hintText: requiresRegistration
                ? 'e.g. WB 06 AB 4829'
                : 'Optional for Bicycle',
            prefixIcon: Icons.confirmation_number_outlined,
            controller: _regNumberCtrl,
            isRequired: requiresRegistration,
            textCapitalization: TextCapitalization.characters,
            validator: (v) {
              if (requiresRegistration && (v == null || v.trim().isEmpty)) {
                return 'Vehicle registration number is required';
              }
              return null;
            },
          ),
          const SizedBox(height: 14),

          CustomInput(
            label: 'Driving Licence Number',
            hintText: requiresRegistration
                ? 'e.g. WB06-20190048192'
                : 'Optional for Bicycle',
            prefixIcon: Icons.badge_outlined,
            controller: _licenceCtrl,
            isRequired: requiresRegistration,
            textCapitalization: TextCapitalization.characters,
            validator: (v) {
              if (requiresRegistration && (v == null || v.trim().isEmpty)) {
                return 'Driving licence number is required';
              }
              return null;
            },
          ),
          const SizedBox(height: 14),

          CustomInput(
            label: 'Vehicle Model',
            hintText: 'e.g. Honda Activa 6G / Hero Splendor',
            prefixIcon: Icons.directions_bike_outlined,
            controller: _vehicleModelCtrl,
            isRequired: true,
            textCapitalization: TextCapitalization.words,
            validator: (v) => (v == null || v.trim().isEmpty)
                ? 'Vehicle model is required'
                : null,
          ),
          const SizedBox(height: 14),

          CustomInput(
            label: 'Vehicle Colour',
            hintText: 'e.g. Red / Matte Black',
            prefixIcon: Icons.palette_outlined,
            controller: _vehicleColourCtrl,
            isRequired: true,
            textCapitalization: TextCapitalization.words,
            validator: (v) => (v == null || v.trim().isEmpty)
                ? 'Vehicle colour is required'
                : null,
          ),
          const SizedBox(height: 24),

          Row(
            children: [
              Expanded(
                flex: 2,
                child: SecondaryButton(
                  label: 'Back',
                  onPressed: _handleBack,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 3,
                child: PrimaryButton(
                  label: 'Continue',
                  trailingIcon: Icons.arrow_forward_rounded,
                  onPressed: _handleContinue,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStep3Documents(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.amberBg.withValues(alpha: 0.6),
            borderRadius: AppDimensions.roundedMd,
            border: Border.all(color: AppColors.borderLight),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.info_outline_rounded,
                color: AppColors.amberText,
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Upload clear copies via Camera or Gallery. Status badges track verification.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w500,
                      ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        for (final kind in DocumentKind.values) ...[
          DocumentUploadCard(
            document: _documents[kind]!,
            onUploadSourceSelected: (source) =>
                _simulateDocumentUpload(kind, source),
            onPreviewTap: () => _previewDocument(_documents[kind]!),
          ),
          const SizedBox(height: 12),
        ],

        // Consent Checkbox
        InkWell(
          onTap: () => setState(() => _acceptedTerms = !_acceptedTerms),
          borderRadius: AppDimensions.roundedMd,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Checkbox(
                  value: _acceptedTerms,
                  activeColor: AppColors.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4),
                  ),
                  onChanged: (val) =>
                      setState(() => _acceptedTerms = val ?? false),
                ),
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      text: 'I agree to the ',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.textPrimary,
                          ),
                      children: const [
                        TextSpan(
                          text: 'Terms & Conditions',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        TextSpan(text: ' and '),
                        TextSpan(
                          text: 'Privacy Policy',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        Row(
          children: [
            Expanded(
              flex: 2,
              child: SecondaryButton(
                label: 'Back',
                onPressed: _handleBack,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 4,
              child: PrimaryButton(
                label: 'Submit Registration',
                isLoading: _isSubmitting,
                onPressed: _handleContinue,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Center(
          child: TextButton(
            onPressed: () => context.go('/login'),
            child: Text.rich(
              TextSpan(
                text: 'Already have an account? ',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textPrimary,
                    ),
                children: const [
                  TextSpan(
                    text: 'Login',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
