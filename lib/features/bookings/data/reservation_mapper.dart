import '../../../core/errors/app_exception.dart';
import '../domain/reservation.dart';

abstract final class ReservationMapper {
  static Reservation fromRow(Map<String, dynamic> row) {
    final id = row['id'];
    final rideId = row['trajet_id'];
    final status = row['statut'];
    final seatCount = row['nombre_places'];

    if (id is! String ||
        id.isEmpty ||
        (rideId != null && rideId is! String) ||
        (status != null && status is! String) ||
        (seatCount != null && seatCount is! int)) {
      throw const DatabaseAppException(
        'The reservation row does not match the reservations contract.',
        code: 'RESERVATION_ROW_INVALID',
      );
    }

    return Reservation(
      id: id,
      rideId: rideId is String ? rideId : null,
      status: status is String ? status : null,
      seatCount: seatCount is int ? seatCount : 1,
    );
  }
}
