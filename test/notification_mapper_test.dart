import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/core/errors/app_exception.dart';
import 'package:mobile_app/features/notifications/data/notification_mapper.dart';

void main() {
  test('maps accepted booking notification and boarding code', () {
    final notification = NotificationMapper.fromRow({
      'id': 'notification-1',
      'reservation_id': 'reservation-1',
      'type': 'reservation_accepted',
      'title': 'Réservation acceptée',
      'message': 'Présentez votre code au conducteur.',
      'payload': {'code_secret': 'A1B2C3D4E5F6'},
      'created_at': '2026-05-01T09:00:00Z',
      'read_at': null,
    });

    expect(notification.payload['code_secret'], 'A1B2C3D4E5F6');
    expect(notification.isRead, isFalse);
  });

  test('rejects an invalid read timestamp', () {
    expect(
      () => NotificationMapper.fromRow({
        'id': 'notification-1',
        'type': 'reservation_request',
        'title': 'Nouvelle demande',
        'message': 'Une demande est en attente.',
        'payload': <String, dynamic>{},
        'created_at': '2026-05-01T09:00:00Z',
        'read_at': 'invalid-date',
      }),
      throwsA(isA<DatabaseAppException>()),
    );
  });
}
