import '../../../core/errors/app_exception.dart';
import '../domain/driver_reservation.dart';

abstract final class DriverReservationMapper {
  static DriverReservation fromRow(Map<String, dynamic> row) {
    final reservationId = _string(row, 'reservation_id');
    final rideId = _string(row, 'trajet_id');
    final departure = _string(row, 'depart');
    final destination = _string(row, 'arrivee');
    final departureAt = _date(row, 'date_heure');
    final createdAt = _date(row, 'created_at');
    final seatCount = row['nombre_places'];
    final status = _string(row, 'statut');
    final passengerName = _string(row, 'passager_nom');

    if (seatCount is! int || seatCount < 1) {
      throw const DatabaseAppException(
        'The driver reservation has an invalid seat count.',
        code: 'DRIVER_RESERVATION_INVALID',
      );
    }

    return DriverReservation(
      id: reservationId,
      rideId: rideId,
      departure: departure,
      destination: destination,
      departureAt: departureAt,
      seatCount: seatCount,
      status: status,
      passengerName: passengerName,
      createdAt: createdAt,
    );
  }

  static String _string(Map<String, dynamic> row, String key) {
    final value = row[key];
    if (value is String && value.trim().isNotEmpty) return value;
    throw DatabaseAppException(
      'The driver reservation field "$key" is missing or invalid.',
      code: 'DRIVER_RESERVATION_INVALID',
    );
  }

  static DateTime _date(Map<String, dynamic> row, String key) {
    final value = _string(row, key);
    try {
      return DateTime.parse(value);
    } on FormatException catch (error) {
      throw DatabaseAppException(
        'The driver reservation date "$key" is invalid.',
        code: 'DRIVER_RESERVATION_INVALID',
        cause: error,
      );
    }
  }
}
