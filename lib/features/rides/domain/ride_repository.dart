import 'available_ride.dart';

abstract interface class RideRepository {
  Future<List<AvailableRide>> findUpcomingAvailable({
    required DateTime from,
    int limit = 5,
  });

  Future<List<AvailableRide>> searchAvailable({
    required String departure,
    required String destination,
    required DateTime from,
    int limit = 20,
  });

  Future<List<AvailableRide>> findByIds(List<String> rideIds);

  Future<List<AvailableRide>> findMyTrips(String authUserId);

  Future<String> createRide({
    required String departure,
    required String destination,
    required DateTime departureAt,
    required int totalSeats,
    required double fee,
  });
}
