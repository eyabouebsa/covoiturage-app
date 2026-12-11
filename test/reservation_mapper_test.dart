import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/core/errors/app_exception.dart';
import 'package:mobile_app/features/bookings/data/reservation_mapper.dart';

void main() {
  test('maps the supplied reservations columns', () {
    final reservation = ReservationMapper.fromRow({
      'id': 'reservation-1',
      'trajet_id': 'ride-1',
      'statut': 'en_attente',
      'nombre_places': 2,
    });

    expect(reservation.id, 'reservation-1');
    expect(reservation.rideId, 'ride-1');
    expect(reservation.status, 'en_attente');
    expect(reservation.seatCount, 2);
  });

  test('rejects reservation rows outside the supplied column contract', () {
    expect(
      () => ReservationMapper.fromRow({
        'id': null,
        'trajet_id': 'ride-1',
        'statut': 'en_attente',
        'nombre_places': 1,
      }),
      throwsA(isA<DatabaseAppException>()),
    );
  });
}
