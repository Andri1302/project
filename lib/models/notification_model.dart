class NotificationItem {
  final String id;
  final String recipientRole; // 'user' or 'admin'
  final String? recipientId;
  final String title;
  final String message;
  final DateTime timestamp;
  bool isRead;
  final String? route;
  final String? submissionId;
  final String type; // 'submission', 'payment', 'queue', 'medicine', 'general'

  NotificationItem({
    required this.id,
    required this.recipientRole,
    this.recipientId,
    required this.title,
    required this.message,
    required this.timestamp,
    this.isRead = false,
    this.route,
    this.submissionId,
    this.type = 'general',
  });
}
