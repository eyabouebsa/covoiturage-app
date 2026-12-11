import '../../../core/errors/app_exception.dart';
import '../domain/app_notification.dart';

abstract final class NotificationMapper {
  static AppNotification fromRow(Map<String, dynamic> row) {
    final id = _requiredString(row, 'id');
    final type = _requiredString(row, 'type');
    final title = _requiredString(row, 'title');
    final message = _requiredString(row, 'message');
    final reservationId = row['reservation_id'];
    final payloadValue = row['payload'];
    final createdAt = _parseDate(row, 'created_at');
    final readAt = row['read_at'];
    final parsedReadAt = readAt == null
        ? null
        : readAt is String
        ? DateTime.tryParse(readAt)
        : null;

    if ((reservationId != null && reservationId is! String) ||
        (readAt != null && (readAt is! String || parsedReadAt == null)) ||
        (payloadValue != null && payloadValue is! Map<String, dynamic>)) {
      throw const DatabaseAppException(
        'The notification row does not match its contract.',
        code: 'NOTIFICATION_ROW_INVALID',
      );
    }

    return AppNotification(
      id: id,
      reservationId: reservationId is String ? reservationId : null,
      type: type,
      title: title,
      message: message,
      payload: payloadValue is Map<String, dynamic> ? payloadValue : const {},
      createdAt: createdAt,
      readAt: parsedReadAt,
    );
  }

  static String _requiredString(Map<String, dynamic> row, String key) {
    final value = row[key];
    if (value is String && value.trim().isNotEmpty) return value;
    throw DatabaseAppException(
      'The notification field "$key" is missing or invalid.',
      code: 'NOTIFICATION_ROW_INVALID',
    );
  }

  static DateTime _parseDate(Map<String, dynamic> row, String key) {
    final value = _requiredString(row, key);
    try {
      return DateTime.parse(value);
    } on FormatException catch (error) {
      throw DatabaseAppException(
        'The notification date "$key" is invalid.',
        code: 'NOTIFICATION_ROW_INVALID',
        cause: error,
      );
    }
  }
}
