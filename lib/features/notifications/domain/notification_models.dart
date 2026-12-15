// Domain models for Partner Notifications & Help/Support Tickets.

enum NotificationCategory {
  order('Order'),
  payment('Payment'),
  verification('Verification'),
  incentive('Incentive'),
  announcement('Announcement');

  const NotificationCategory(this.label);
  final String label;
}

class RiderNotification {
  const RiderNotification({
    required this.id,
    required this.category,
    required this.title,
    required this.body,
    required this.timeLabel,
    this.isRead = false,
  });

  final String id;
  final NotificationCategory category;
  final String title;
  final String body;
  final String timeLabel;
  final bool isRead;

  RiderNotification copyWith({bool? isRead}) {
    return RiderNotification(
      id: id,
      category: category,
      title: title,
      body: body,
      timeLabel: timeLabel,
      isRead: isRead ?? this.isRead,
    );
  }
}

class SupportTicket {
  const SupportTicket({
    required this.id,
    required this.category,
    required this.description,
    required this.statusLabel,
    required this.createdLabel,
  });

  final String id;
  final String category;
  final String description;
  final String statusLabel;
  final String createdLabel;
}
