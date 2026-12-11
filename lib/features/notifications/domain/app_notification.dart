class AppNotification {
  const AppNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.message,
    required this.payload,
    required this.createdAt,
    this.reservationId,
    this.readAt,
  });

  final String id;
  final String? reservationId;
  final String type;
  final String title;
  final String message;
  final Map<String, dynamic> payload;
  final DateTime createdAt;
  final DateTime? readAt;

  bool get isRead => readAt != null;
}
