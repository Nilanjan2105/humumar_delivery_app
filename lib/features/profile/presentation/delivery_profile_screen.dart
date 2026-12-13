import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../shared/widgets/custom_input.dart';
import '../../../shared/widgets/document_upload_card.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/profile_card.dart';
import '../../../shared/widgets/settings_menu_item.dart';
import '../../../shared/widgets/status_badge.dart';
import '../../delivery/domain/delivery_models.dart';
import '../../delivery/presentation/providers/delivery_provider.dart';

class DeliveryProfileScreen extends ConsumerWidget {
  const DeliveryProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(deliveryPartnerProvider);
    final notifier = ref.read(deliveryPartnerProvider.notifier);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          // Crimson Top Header Bar
          _ProfileHeaderBar(
            unreadCount: state.unreadNotifications,
            onNotificationTap: () {
              notifier.clearNotifications();
              _showNotificationsSheet(context, state);
            },
            onSettingsTap: () =>
                _showAccountSettingsSheet(context, ref, state),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Profile Card + 3-Column Metrics
                  ProfileCard(
                    user: state.user,
                    stats: state.stats,
                    accountStatus: state.accountStatus,
                    onEditTap: () =>
                        _showPersonalInfoSheet(context, ref, state.user),
                    onToggleOnline: () {
                      notifier.toggleOnlineStatus();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            !state.stats.isOnline
                                ? 'You are now Online and visible for deliveries'
                                : 'You are now Offline',
                          ),
                          backgroundColor: !state.stats.isOnline
                              ? AppColors.emeraldGreen
                              : AppColors.inverseSurface,
                          duration: const Duration(seconds: 1),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 18),

                  // 1. Personal Information
                  SettingsCardGroup(
                    sectionTitle: 'Personal & Vehicle',
                    children: [
                      SettingsMenuItem(
                        icon: Icons.person_outline_rounded,
                        title: 'Personal Information',
                        subtitle:
                            '${state.user.fullname} • ${state.user.cityLocation}',
                        onTap: () =>
                            _showPersonalInfoSheet(context, ref, state.user),
                      ),
                      const Divider(height: 1, indent: 52),
                      SettingsMenuItem(
                        icon: Icons.two_wheeler_outlined,
                        title: 'Vehicle Information',
                        subtitle:
                            '${state.vehicle.vehicleType.label} • ${state.vehicle.registrationNumber}',
                        onTap: () =>
                            _showVehicleInfoSheet(context, ref, state.vehicle),
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  // 3. Bank & Payment Details + 4. Documents & Verification
                  SettingsCardGroup(
                    sectionTitle: 'Payouts & Verification',
                    children: [
                      SettingsMenuItem(
                        icon: Icons.account_balance_outlined,
                        title: 'Bank & Payment Details',
                        subtitle:
                            '${state.bankDetails.bankName} (${state.bankDetails.maskedAccountNumber})',
                        onTap: () => _showBankDetailsSheet(
                          context,
                          ref,
                          state.bankDetails,
                        ),
                      ),
                      const Divider(height: 1, indent: 52),
                      SettingsMenuItem(
                        icon: Icons.verified_user_outlined,
                        title: 'Documents & Verification',
                        subtitle: 'Aadhaar, Driving Licence, RC & Insurance',
                        trailing:
                            StatusBadge.fromAccountStatus(state.accountStatus),
                        onTap: () =>
                            _showDocumentsSheet(context, ref, state),
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  // 5. Account Settings + 6. Help & Support
                  SettingsCardGroup(
                    sectionTitle: 'Preferences & Support',
                    children: [
                      SettingsMenuItem(
                        icon: Icons.settings_outlined,
                        title: 'Account Settings',
                        subtitle:
                            'Password, notifications, ${state.language}, policies',
                        onTap: () =>
                            _showAccountSettingsSheet(context, ref, state),
                      ),
                      const Divider(height: 1, indent: 52),
                      SettingsMenuItem(
                        icon: Icons.help_outline_rounded,
                        title: 'Help & Support',
                        subtitle: 'Rider support, FAQs, report issue & about',
                        onTap: () => _showHelpSupportSheet(context),
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  // Separate Logout Card
                  SettingsCardGroup(
                    children: [
                      SettingsMenuItem(
                        icon: Icons.logout_rounded,
                        title: 'Logout',
                        isDestructive: true,
                        onTap: () => _confirmLogout(context, ref),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmLogout(BuildContext context, WidgetRef ref) {
    showDialog<void>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: AppColors.surfaceContainerLowest,
        shape: RoundedRectangleBorder(
          borderRadius: AppDimensions.roundedLg,
          side: const BorderSide(color: AppColors.borderLight),
        ),
        title: const Text('Log out'),
        content: const Text('Are you sure you want to log out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(dialogCtx).pop();
              ref.read(deliveryPartnerProvider.notifier).logout();
              context.go('/login');
            },
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(100, 44),
            ),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }

  void _showNotificationsSheet(
    BuildContext context,
    DeliveryPartnerState state,
  ) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surfaceContainerLowest,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Partner Notifications',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 14),
            _AlertTile(
              icon: Icons.verified_rounded,
              iconColor: AppColors.emeraldGreen,
              title: 'Weekly Payout Settled',
              subtitle: state.bankDetails.lastPayoutLabel,
            ),
            const SizedBox(height: 10),
            const _AlertTile(
              icon: Icons.description_outlined,
              iconColor: AppColors.amberText,
              title: 'RC Document Under Review',
              subtitle:
                  'Vehicle RC copy is currently being reviewed by operations.',
            ),
          ],
        ),
      ),
    );
  }

  void _showPersonalInfoSheet(
    BuildContext context,
    WidgetRef ref,
    DeliveryPartnerUser user,
  ) {
    final nameCtrl = TextEditingController(text: user.fullname);
    final mobileCtrl = TextEditingController(text: user.mobile);
    final emailCtrl = TextEditingController(text: user.email);
    final dobCtrl = TextEditingController(text: user.dateOfBirth);
    final cityCtrl = TextEditingController(text: user.cityLocation);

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
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Personal Information',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 14),
              CustomInput(
                label: 'Edit Name',
                hintText: 'Full Name',
                prefixIcon: Icons.person_outline_rounded,
                controller: nameCtrl,
              ),
              const SizedBox(height: 12),
              CustomInput(
                label: 'Mobile Number',
                hintText: '+91 98765 43210',
                prefixIcon: Icons.phone_outlined,
                controller: mobileCtrl,
              ),
              const SizedBox(height: 12),
              CustomInput(
                label: 'Email Address',
                hintText: 'Email Address',
                prefixIcon: Icons.mail_outline_rounded,
                controller: emailCtrl,
              ),
              const SizedBox(height: 12),
              CustomInput(
                label: 'Date of Birth',
                hintText: 'DD MMM YYYY',
                prefixIcon: Icons.calendar_today_outlined,
                controller: dobCtrl,
              ),
              const SizedBox(height: 12),
              CustomInput(
                label: 'Address / City',
                hintText: 'City, State',
                prefixIcon: Icons.location_on_outlined,
                controller: cityCtrl,
              ),
              const SizedBox(height: 18),
              PrimaryButton(
                label: 'Save Personal Information',
                onPressed: () {
                  ref.read(deliveryPartnerProvider.notifier).updatePersonalInfo(
                        fullname: nameCtrl.text,
                        mobile: mobileCtrl.text,
                        email: emailCtrl.text,
                        dateOfBirth: dobCtrl.text,
                        cityLocation: cityCtrl.text,
                      );
                  Navigator.of(sheetCtx).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Personal information updated'),
                      backgroundColor: AppColors.emeraldGreen,
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showVehicleInfoSheet(
    BuildContext context,
    WidgetRef ref,
    DeliveryVehicle vehicle,
  ) {
    var selectedType = vehicle.vehicleType;
    final regCtrl = TextEditingController(text: vehicle.registrationNumber);
    final modelCtrl = TextEditingController(text: vehicle.vehicleModel);
    final dlCtrl = TextEditingController(text: vehicle.drivingLicenceNumber);
    final colourCtrl = TextEditingController(text: vehicle.vehicleColour);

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
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Vehicle Information',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<VehicleType>(
                  initialValue: selectedType,
                  decoration: const InputDecoration(
                    labelText: 'Vehicle Type',
                    prefixIcon: Icon(Icons.two_wheeler_outlined),
                  ),
                  items: VehicleType.values
                      .map(
                        (t) => DropdownMenuItem(value: t, child: Text(t.label)),
                      )
                      .toList(),
                  onChanged: (val) {
                    if (val != null) setSheetState(() => selectedType = val);
                  },
                ),
                const SizedBox(height: 12),
                CustomInput(
                  label: 'Registration Number',
                  hintText: 'WB 06 AB 4829',
                  prefixIcon: Icons.confirmation_number_outlined,
                  controller: regCtrl,
                ),
                const SizedBox(height: 12),
                CustomInput(
                  label: 'Vehicle Model & Colour',
                  hintText: 'Honda Activa 6G',
                  prefixIcon: Icons.directions_bike_outlined,
                  controller: modelCtrl,
                ),
                const SizedBox(height: 12),
                CustomInput(
                  label: 'Driving Licence',
                  hintText: 'DL Number',
                  prefixIcon: Icons.badge_outlined,
                  controller: dlCtrl,
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.emeraldTint,
                    borderRadius: AppDimensions.roundedMd,
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.shield_outlined,
                        color: AppColors.emeraldGreen,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Insurance Details: Active (valid till ${vehicle.insuranceExpiry})',
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: AppColors.emeraldGreen,
                                    fontWeight: FontWeight.w700,
                                  ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                PrimaryButton(
                  label: 'Save Vehicle Details',
                  onPressed: () {
                    ref
                        .read(deliveryPartnerProvider.notifier)
                        .updateVehicleInfo(
                          vehicleType: selectedType,
                          registrationNumber: regCtrl.text,
                          drivingLicenceNumber: dlCtrl.text,
                          vehicleModel: modelCtrl.text,
                          vehicleColour: colourCtrl.text,
                        );
                    Navigator.of(sheetCtx).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Vehicle information updated'),
                        backgroundColor: AppColors.emeraldGreen,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showBankDetailsSheet(
    BuildContext context,
    WidgetRef ref,
    BankDetails bank,
  ) {
    final holderCtrl = TextEditingController(text: bank.accountHolderName);
    final bankCtrl = TextEditingController(text: bank.bankName);
    final accCtrl = TextEditingController(text: bank.accountNumber);
    final ifscCtrl = TextEditingController(text: bank.ifscCode);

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
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Bank & Payment Details',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLow,
                  borderRadius: AppDimensions.roundedMd,
                  border: Border.all(color: AppColors.borderLight),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.history_rounded,
                      color: AppColors.primary,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Payment History',
                            style: Theme.of(context)
                                .textTheme
                                .labelLarge
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          Text(
                            '${bank.lastPayoutLabel} • ${bank.maskedAccountNumber}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              CustomInput(
                label: 'Account Holder Name',
                hintText: 'Account Holder Name',
                prefixIcon: Icons.person_outline_rounded,
                controller: holderCtrl,
              ),
              const SizedBox(height: 12),
              CustomInput(
                label: 'Bank Name',
                hintText: 'State Bank of India',
                prefixIcon: Icons.account_balance_outlined,
                controller: bankCtrl,
              ),
              const SizedBox(height: 12),
              CustomInput(
                label: 'Account Number',
                hintText: 'Enter account number',
                prefixIcon: Icons.numbers_rounded,
                controller: accCtrl,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 12),
              CustomInput(
                label: 'IFSC Code',
                hintText: 'SBIN0001842',
                prefixIcon: Icons.code_rounded,
                controller: ifscCtrl,
                textCapitalization: TextCapitalization.characters,
              ),
              const SizedBox(height: 18),
              PrimaryButton(
                label: 'Update Bank Details',
                onPressed: () {
                  ref.read(deliveryPartnerProvider.notifier).updateBankDetails(
                        accountHolderName: holderCtrl.text,
                        bankName: bankCtrl.text,
                        accountNumber: accCtrl.text,
                        ifscCode: ifscCtrl.text,
                      );
                  Navigator.of(sheetCtx).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Bank details updated'),
                      backgroundColor: AppColors.emeraldGreen,
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showDocumentsSheet(
    BuildContext context,
    WidgetRef ref,
    DeliveryPartnerState initialState,
  ) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceContainerLowest,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.78,
        maxChildSize: 0.92,
        builder: (ctx, scrollCtrl) => Consumer(
          builder: (c, modalRef, _) {
            final live = modalRef.watch(deliveryPartnerProvider);
            return ListView(
              controller: scrollCtrl,
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'Documents & Verification',
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                    ),
                    StatusBadge.fromAccountStatus(live.accountStatus),
                  ],
                ),
                const SizedBox(height: 14),
                for (final kind in [
                  DocumentKind.aadhaarCard,
                  DocumentKind.drivingLicence,
                  DocumentKind.vehicleRc,
                  DocumentKind.vehicleInsurance,
                  DocumentKind.profilePhoto,
                ]) ...[
                  DocumentUploadCard(
                    document: live.documents[kind]!,
                    onUploadSourceSelected: (source) {
                      modalRef
                          .read(deliveryPartnerProvider.notifier)
                          .updateDocument(
                            kind,
                            DeliveryDocument(
                              kind: kind,
                              status: DocumentStatus.underReview,
                              fileName:
                                  '${kind.name}_${source.toLowerCase()}.jpg',
                              sourceLabel: source,
                              progress: 1.0,
                            ),
                          );
                    },
                    onPreviewTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Previewing ${live.documents[kind]?.fileName ?? kind.title}',
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                ],
              ],
            );
          },
        ),
      ),
    );
  }

  void _showAccountSettingsSheet(
    BuildContext context,
    WidgetRef ref,
    DeliveryPartnerState initialState,
  ) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surfaceContainerLowest,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) => Consumer(
        builder: (ctx, modalRef, _) {
          final live = modalRef.watch(deliveryPartnerProvider);
          return Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Account Settings',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 12),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    activeTrackColor: AppColors.emeraldGreen,
                    title: const Text('New Delivery Alerts'),
                    subtitle: const Text('High-priority sound for new orders'),
                    value: live.orderAlertsEnabled,
                    onChanged: (v) => modalRef
                        .read(deliveryPartnerProvider.notifier)
                        .updatePreferences(orderAlerts: v),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    activeTrackColor: AppColors.primary,
                    title: const Text('Payout & Bonus Alerts'),
                    subtitle:
                        const Text('Weekly settlements and surge incentives'),
                    value: live.earningAlertsEnabled,
                    onChanged: (v) => modalRef
                        .read(deliveryPartnerProvider.notifier)
                        .updatePreferences(earningAlerts: v),
                  ),
                  const Divider(height: 16),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.translate_rounded),
                    title: const Text('Language'),
                    trailing: DropdownButton<String>(
                      value: live.language,
                      underline: const SizedBox.shrink(),
                      items: const [
                        DropdownMenuItem(value: 'English', child: Text('English')),
                        DropdownMenuItem(value: 'Hindi', child: Text('हिन्दी')),
                        DropdownMenuItem(value: 'Bengali', child: Text('বাংলা')),
                      ],
                      onChanged: (val) {
                        if (val != null) {
                          modalRef
                              .read(deliveryPartnerProvider.notifier)
                              .updatePreferences(language: val);
                        }
                      },
                    ),
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.lock_reset_rounded),
                    title: const Text('Change Password'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () {
                      Navigator.of(sheetCtx).pop();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('OTP sent to change password'),
                        ),
                      );
                    },
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.privacy_tip_outlined),
                    title: const Text('Privacy Policy & Terms'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => Navigator.of(sheetCtx).pop(),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _showHelpSupportSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surfaceContainerLowest,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Help & Support',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const CircleAvatar(
                backgroundColor: AppColors.primaryFixed,
                child: Icon(Icons.support_agent_rounded, color: AppColors.primary),
              ),
              title: const Text('Contact Rider Support'),
              subtitle: const Text('24x7 Helpline: +91 1800 120 8899'),
              onTap: () => Navigator.of(ctx).pop(),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const CircleAvatar(
                backgroundColor: AppColors.emeraldTint,
                child: Icon(Icons.quiz_outlined, color: AppColors.emeraldGreen),
              ),
              title: const Text('FAQs & Payout Guide'),
              subtitle: const Text('Delivery zones, incentives & surge rules'),
              onTap: () => Navigator.of(ctx).pop(),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const CircleAvatar(
                backgroundColor: AppColors.amberBg,
                child: Icon(
                  Icons.report_problem_outlined,
                  color: AppColors.amberText,
                ),
              ),
              title: const Text('Report a Problem'),
              subtitle: const Text('Order issues, app bugs, or SOS assistance'),
              onTap: () => Navigator.of(ctx).pop(),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const CircleAvatar(
                backgroundColor: AppColors.surfaceContainerLow,
                child: Icon(Icons.info_outline_rounded, color: AppColors.textPrimary),
              ),
              title: const Text('About Humumar'),
              subtitle: const Text('Humumar Delivery Partner v1.0.0'),
              onTap: () => Navigator.of(ctx).pop(),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileHeaderBar extends StatelessWidget {
  const _ProfileHeaderBar({
    required this.unreadCount,
    required this.onNotificationTap,
    required this.onSettingsTap,
  });

  final int unreadCount;
  final VoidCallback onNotificationTap;
  final VoidCallback onSettingsTap;

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;
    return Container(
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
                  'HUMUMAR',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.0,
                    color: AppColors.secondary,
                  ),
                ),
                Text(
                  'Delivery Partner Profile',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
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
                      width: 15,
                      height: 15,
                      decoration: BoxDecoration(
                        color: AppColors.secondary,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.primary, width: 1.5),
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
          IconButton(
            onPressed: onSettingsTap,
            constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
            icon: const Icon(
              Icons.settings_outlined,
              color: Colors.white,
              size: 23,
            ),
          ),
        ],
      ),
    );
  }
}

class _AlertTile extends StatelessWidget {
  const _AlertTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: AppDimensions.roundedMd,
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: iconColor, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context)
                      .textTheme
                      .labelLarge
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
