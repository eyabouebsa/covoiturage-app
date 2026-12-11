import 'app_notification.dart';

abstract interface class NotificationRepository {
  Future<List<AppNotification>> findForUser(String authUserId);

  Future<void> markAsRead({
    required String authUserId,
    required String notificationId,
  });
}
