import 'package:covoiturage_app/models/trip.dart';

/// Contract between the UI and the data source.
/// Eya implements this with Supabase; until then FakeTripRepository is used.
/// Screens and providers only know this interface, never Supabase.
abstract class TripRepository {
  Future<List<Trip>> searchTrips({
    String? depart,
    String? arrivee,
    DateTime? date,
    int places = 1,
  });

  Future<Trip> getTrip(String id);
}
