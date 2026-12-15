import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../shared/widgets/humumar_header.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/status_badge.dart';
import '../../delivery/domain/delivery_models.dart';
import '../../delivery/presentation/providers/delivery_provider.dart';

/// Post-registration & Profile-accessible Verification Status Screen.
class VerificationStatusScreen extends ConsumerWidget {
  const VerificationStatusScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final partner = ref.watch(deliveryPartnerProvider);
    final docsVerified = partner.documents.values
        .where((d) => d.status == DocumentStatus.verified)
        .length;
    final totalDocs = partner.documents.length;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        child: Column(
          children: [
            HumumarHeader(
              showBackButton: true,
              onBack: () => Navigator.of(context).maybePop(),
              subtitle: 'Partner Onboarding Verification',
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Verification Status',
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      StatusBadge.fromAccountStatus(partner.accountStatus),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Track your onboarding steps before starting deliveries.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 16),

                  _VerificationStepCard(
                    stepTitle: '1. Personal Details',
                    subtitle:
                        '${partner.user.fullname} • ${partner.user.mobile}',
                    statusLabel: 'Completed',
                    isDone: true,
                    isPending: false,
                  ),
                  const SizedBox(height: 10),
                  _VerificationStepCard(
                    stepTitle: '2. Vehicle Information',
                    subtitle:
                        '${partner.vehicle.vehicleType.label} • ${partner.vehicle.registrationNumber}',
                    statusLabel: 'Completed',
                    isDone: true,
                    isPending: false,
                  ),
                  const SizedBox(height: 10),
                  _VerificationStepCard(
                    stepTitle: '3. Document Verification',
                    subtitle: '$docsVerified / $totalDocs documents approved',
                    statusLabel: docsVerified == totalDocs
                        ? 'Verified'
                        : 'Under Review',
                    isDone: docsVerified == totalDocs,
                    isPending: docsVerified != totalDocs,
                  ),
                  const SizedBox(height: 10),
                  _VerificationStepCard(
                    stepTitle: '4. Bank & Payout Details',
                    subtitle:
                        '${partner.bankDetails.bankName} (${partner.bankDetails.maskedAccountNumber})',
                    statusLabel: partner.accountStatus ==
                            OverallAccountStatus.verified
                        ? 'Verified'
                        : 'Pending',
                    isDone: partner.accountStatus ==
                        OverallAccountStatus.verified,
                    isPending: partner.accountStatus !=
                        OverallAccountStatus.verified,
                  ),
                  const SizedBox(height: 22),

                  PrimaryButton(
                    label: 'Open Rider Dashboard',
                    onPressed: () => context.go('/home'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VerificationStepCard extends StatelessWidget {
  const _VerificationStepCard({
    required this.stepTitle,
    required this.subtitle,
    required this.statusLabel,
    required this.isDone,
    required this.isPending,
  });

  final String stepTitle;
  final String subtitle;
  final String statusLabel;
  final bool isDone;
  final bool isPending;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: AppDimensions.roundedLg,
        border: Border.all(color: AppColors.borderLight),
        boxShadow: AppDimensions.shadowCard,
      ),
      child: Row(
        children: [
          Icon(
            isDone ? Icons.check_circle_rounded : Icons.schedule_rounded,
            color: isDone ? AppColors.emeraldGreen : AppColors.amberText,
            size: 24,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  stepTitle,
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontSize: 15, fontWeight: FontWeight.w800),
                ),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          StatusBadge(
            label: statusLabel,
            backgroundColor:
                isDone ? AppColors.emeraldTint : AppColors.amberBg,
            foregroundColor:
                isDone ? AppColors.emeraldGreen : AppColors.amberText,
          ),
        ],
      ),
    );
  }
}
