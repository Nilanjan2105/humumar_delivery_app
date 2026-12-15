import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/notification_models.dart';

class NotificationsAndSupportState {
  const NotificationsAndSupportState({
    required this.notifications,
    required this.tickets,
  });

  final List<RiderNotification> notifications;
  final List<SupportTicket> tickets;

  int get unreadCount => notifications.where((n) => !n.isRead).length;

  NotificationsAndSupportState copyWith({
    List<RiderNotification>? notifications,
    List<SupportTicket>? tickets,
  }) {
    return NotificationsAndSupportState(
      notifications: notifications ?? this.notifications,
      tickets: tickets ?? this.tickets,
    );
  }
}

class NotificationsAndSupportNotifier
    extends StateNotifier<NotificationsAndSupportState> {
  NotificationsAndSupportNotifier()
      : super(
          const NotificationsAndSupportState(
            notifications: [
              RiderNotification(
                id: 'n-1',
                category: NotificationCategory.order,
                title: 'New High-Priority Order Near Park Street',
                body:
                    'Fresh Mart → Lake Market (2.8 km) with ₹10 peak surge bonus.',
                timeLabel: '2m ago',
                isRead: false,
              ),
              RiderNotification(
                id: 'n-2',
                category: NotificationCategory.incentive,
                title: '3 Deliveries Away From ₹150 Daily Bonus',
                body:
                    'Complete 10 deliveries before 11:00 PM today to unlock your milestone.',
                timeLabel: '24m ago',
                isRead: false,
              ),
              RiderNotification(
                id: 'n-3',
                category: NotificationCategory.payment,
                title: 'Weekly Payout Settled (₹1,840)',
                body:
                    'Transferred to State Bank of India •••• 4821 (UTR482910442).',
                timeLabel: 'Yesterday',
                isRead: true,
              ),
              RiderNotification(
                id: 'n-4',
                category: NotificationCategory.verification,
                title: 'Vehicle RC Under Review',
                body:
                    'Your updated RC document is queued for operations approval.',
                timeLabel: '2 days ago',
                isRead: true,
              ),
              RiderNotification(
                id: 'n-5',
                category: NotificationCategory.announcement,
                title: 'Monsoon Rain Surge Active',
                body:
                    'Extra ₹15 per order in Park Street & Ballygunge zones from 6–10 PM.',
                timeLabel: '3 days ago',
                isRead: true,
              ),
            ],
            tickets: [
              SupportTicket(
                id: 'TKT-4812',
                category: 'Vehicle / Document Problems',
                description:
                    'Uploaded clear RC front and back scan for renewal.',
                statusLabel: 'In Progress',
                createdLabel: 'Yesterday',
              ),
            ],
          ),
        );

  void markRead(String id) {
    state = state.copyWith(
      notifications: state.notifications
          .map((n) => n.id == id ? n.copyWith(isRead: true) : n)
          .toList(),
    );
  }

  void markAllRead() {
    state = state.copyWith(
      notifications:
          state.notifications.map((n) => n.copyWith(isRead: true)).toList(),
    );
  }

  void submitTicket({
    required String category,
    required String description,
  }) {
    final id = 'TKT-${DateTime.now().millisecondsSinceEpoch % 10000}';
    final ticket = SupportTicket(
      id: id,
      category: category,
      description: description.trim(),
      statusLabel: 'Open',
      createdLabel: 'Just now',
    );
    state = state.copyWith(tickets: [ticket, ...state.tickets]);
  }
}

final notificationsAndSupportProvider = StateNotifierProvider<
    NotificationsAndSupportNotifier, NotificationsAndSupportState>((ref) {
  return NotificationsAndSupportNotifier();
});
