import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/status_badge.dart';
import '../../notifications/presentation/providers/notifications_provider.dart';

class RiderSupportScreen extends ConsumerStatefulWidget {
  const RiderSupportScreen({super.key});

  @override
  ConsumerState<RiderSupportScreen> createState() => _RiderSupportScreenState();
}

class _RiderSupportScreenState extends ConsumerState<RiderSupportScreen> {
  final _descCtrl = TextEditingController();
  String _selectedCategory = 'Order-Related Problems';

  static const _categories = [
    'Order-Related Problems',
    'Customer Unavailable',
    'Merchant / Store Delay',
    'Payment Issues',
    'Account Verification',
    'Vehicle / Document Problems',
    'App Technical Issues',
  ];

  @override
  void dispose() {
    _descCtrl.dispose();
    super.dispose();
  }

  void _triggerEmergencySos() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfaceContainerLowest,
        shape: RoundedRectangleBorder(
          borderRadius: AppDimensions.roundedLg,
          side: const BorderSide(color: AppColors.borderLight),
        ),
        title: const Row(
          children: [
            Icon(Icons.emergency_outlined, color: AppColors.error),
            SizedBox(width: 8),
            Text('Emergency SOS'),
          ],
        ),
        content: const Text(
          'Need immediate roadside or safety assistance? This connects directly to Humumar 24×7 Emergency Rider Response.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'SOS alert sent! Safety team is calling you now.',
                  ),
                  backgroundColor: AppColors.error,
                ),
              );
            },
            child: const Text('Call SOS Desk'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(notificationsAndSupportProvider);
    final notifier = ref.read(notificationsAndSupportProvider.notifier);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        title: Text(
          'Help & Support',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 18,
              ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Separated Emergency Assistance Banner
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.errorContainer,
                borderRadius: AppDimensions.roundedLg,
                border: Border.all(
                  color: AppColors.error.withValues(alpha: 0.35),
                ),
              ),
              child: Row(
                children: [
                  const CircleAvatar(
                    backgroundColor: AppColors.error,
                    child: Icon(Icons.sos_rounded, color: Colors.white),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Emergency Assistance',
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    color: AppColors.onErrorContainer,
                                    fontWeight: FontWeight.w800,
                                  ),
                        ),
                        Text(
                          'Accidents, road safety or urgent SOS support',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: AppColors.onErrorContainer,
                              ),
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton(
                    onPressed: _triggerEmergencySos,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.error,
                      minimumSize: const Size(76, 40),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                    ),
                    child: const Text('SOS'),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // Quick Call & Chat Actions
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Calling +91 1800 120 8899...'),
                        ),
                      );
                    },
                    icon: const Icon(Icons.call_outlined, size: 18),
                    label: const Text('Call Support'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Live rider support chat started'),
                        ),
                      );
                    },
                    icon:
                        const Icon(Icons.chat_bubble_outline_rounded, size: 18),
                    label: const Text('Chat Support'),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 18),

            // Submit Support Ticket Form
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
                    'Raise a Support Ticket',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _selectedCategory,
                    decoration: const InputDecoration(
                      labelText: 'Issue Category',
                    ),
                    items: _categories
                        .map(
                          (c) => DropdownMenuItem(value: c, child: Text(c)),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _selectedCategory = v);
                    },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _descCtrl,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Describe the issue',
                      hintText: 'Include order ID or payment details...',
                    ),
                  ),
                  const SizedBox(height: 14),
                  PrimaryButton(
                    label: 'Submit Ticket',
                    onPressed: () {
                      if (_descCtrl.text.trim().isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Please enter a short description'),
                            backgroundColor: AppColors.error,
                          ),
                        );
                        return;
                      }
                      notifier.submitTicket(
                        category: _selectedCategory,
                        description: _descCtrl.text,
                      );
                      _descCtrl.clear();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Support ticket submitted!'),
                          backgroundColor: AppColors.emeraldGreen,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            Text(
              'Recent Support Tickets (${state.tickets.length})',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 8),
            for (final ticket in state.tickets) ...[
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 10),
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
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          ticket.id,
                          style: Theme.of(context)
                              .textTheme
                              .labelLarge
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        StatusBadge(
                          label: ticket.statusLabel,
                          backgroundColor: ticket.statusLabel == 'Open'
                              ? AppColors.amberBg
                              : AppColors.tertiaryFixed,
                          foregroundColor: ticket.statusLabel == 'Open'
                              ? AppColors.amberText
                              : AppColors.tertiary,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      ticket.category,
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    Text(
                      ticket.description,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
