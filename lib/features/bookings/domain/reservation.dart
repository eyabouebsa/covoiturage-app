class Reservation {
  const Reservation({
    required this.id,
    this.rideId,
    this.status,
    this.seatCount = 1,
  });

  final String id;
  final String? rideId;
  final String? status;
  final int seatCount;
}
