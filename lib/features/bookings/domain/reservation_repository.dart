import 'reservation.dart';
import 'driver_reservation.dart';

abstract interface class ReservationRepository {
  Future<List<Reservation>> findForPassenger(String authUserId);

  Future<List<DriverReservation>> findForDriver();

  Future<String> createForRide({
    required String rideId,
    required int seatCount,
  });

  Future<void> decide({
    required String reservationId,
    required bool accept,
  });

  Future<bool> verifyBoarding({
    required String reservationId,
    required String secretCode,
  });
}
