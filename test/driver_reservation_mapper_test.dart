import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/core/errors/app_exception.dart';
import 'package:mobile_app/features/bookings/data/driver_reservation_mapper.dart';

void main() {
  test('maps driver reservation and passenger details', () {
    final reservation = DriverReservationMapper.fromRow({
      'reservation_id': 'reservation-1',
      'trajet_id': 'ride-1',
      'depart': 'Paris',
      'arrivee': 'Lyon',
      'date_heure': '2026-06-01T10:00:00Z',
      'nombre_places': 2,
      'statut': 'en_attente',
      'passager_nom': 'Camille Martin',
      'created_at': '2026-05-01T09:00:00Z',
    });

    expect(reservation.id, 'reservation-1');
    expect(reservation.rideId, 'ride-1');
    expect(reservation.departure, 'Paris');
    expect(reservation.destination, 'Lyon');
    expect(reservation.seatCount, 2);
    expect(reservation.passengerName, 'Camille Martin');
  });

  test('rejects invalid reservation seat count', () {
    expect(
      () => DriverReservationMapper.fromRow({
        'reservation_id': 'reservation-1',
        'trajet_id': 'ride-1',
        'depart': 'Paris',
        'arrivee': 'Lyon',
        'date_heure': '2026-06-01T10:00:00Z',
        'nombre_places': 0,
        'statut': 'en_attente',
        'passager_nom': 'Camille Martin',
        'created_at': '2026-05-01T09:00:00Z',
      }),
      throwsA(isA<DatabaseAppException>()),
    );
  });
}
