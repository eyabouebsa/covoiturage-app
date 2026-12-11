import '../../../core/errors/app_exception.dart';
import '../../../core/errors/supabase_error_mapper.dart';
import '../../../core/network/database_client.dart';
import '../domain/app_notification.dart';
import '../domain/notification_repository.dart';
import 'notification_mapper.dart';

final class SupabaseNotificationRepository
    implements NotificationRepository {
  const SupabaseNotificationRepository(this._database);

  final DatabaseClient _database;

  @override
  Future<List<AppNotification>> findForUser(String authUserId) async {
    try {
      final result = await _database
          .from('notifications')
          .select(
            'id, reservation_id, type, title, message, payload, created_at, '
            'read_at',
          )
          .eq('recipient_id', authUserId)
          .order('created_at', ascending: false);

      return result
          .map(NotificationMapper.fromRow)
          .toList(growable: false);
    } on AppException {
      rethrow;
    } catch (error) {
      throw SupabaseErrorMapper.map(error);
    }
  }

  @override
  Future<void> markAsRead({
    required String authUserId,
    required String notificationId,
  }) async {
    try {
      await _database
          .from('notifications')
          .update({'read_at': DateTime.now().toUtc().toIso8601String()})
          .eq('id', notificationId)
          .eq('recipient_id', authUserId);
    } on AppException {
      rethrow;
    } catch (error) {
      throw SupabaseErrorMapper.map(error);
    }
  }
}
