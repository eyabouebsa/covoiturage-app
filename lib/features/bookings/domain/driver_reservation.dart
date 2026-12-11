class DriverReservation {
  const DriverReservation({
    required this.id,
    required this.rideId,
    required this.departure,
    required this.destination,
    required this.departureAt,
    required this.seatCount,
    required this.status,
    required this.passengerName,
    required this.createdAt,
  });

  final String id;
  final String rideId;
  final String departure;
  final String destination;
  final DateTime departureAt;
  final int seatCount;
  final String status;
  final String passengerName;
  final DateTime createdAt;
}
