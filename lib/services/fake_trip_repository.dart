import 'package:covoiturage_app/lib/models/trip.dart';
import 'package:covoiturage_app/lib/services/trip_repository.dart';

/// MOCK DATA ONLY. Nothing here touches Supabase.
/// Remove from main.dart once Eya's SupabaseTripRepository is ready.
class FakeTripRepository implements TripRepository {
  /// Set to true to test the error + Retry state.
  static bool simulateError = false;

  final DateTime _now = DateTime.now();

  late final List<Trip> _trips = [
    _trip('t1', 'Tunis', 'Sousse', 1, 8, 4, 3, 12),
    _trip('t2', 'Sousse', 'Sfax', 1, 14, 3, 0, 10),
    _trip('t3', 'Tunis', 'Djerba', 2, 6, 4, 2, 35),
    _trip('t4', 'Monastir', 'Tunis', 2, 17, 3, 1, 14),
    _trip('t5', 'Sfax', 'Gabès', 3, 9, 4, 4, 15),
  ];

  Trip _trip(String id, String from, String to, int inDays, int hour,
      int total, int left, double fee) {
    final day = _now.add(Duration(days: inDays));
    return Trip(
      id: id,
      conducteurId: 'mock-driver',
      depart: from,
      arrivee: to,
      dateHeure: DateTime(day.year, day.month, day.day, hour),
      placesTotales: total,
      placesRestantes: left,
      frais: fee,
      statut: 'publie',
    );
  }

  @override
  Future<List<Trip>> searchTrips({
    String? depart,
    String? arrivee,
    DateTime? date,
    int places = 1,
  }) async {
    await Future.delayed(const Duration(milliseconds: 700));
    if (simulateError) throw Exception('Connexion impossible (simulation)');

    bool match(String value, String? query) =>
        query == null ||
        query.trim().isEmpty ||
        value.toLowerCase().contains(query.trim().toLowerCase());

    return _trips.where((t) {
      final sameDay = date == null ||
          (t.dateHeure.year == date.year &&
              t.dateHeure.month == date.month &&
              t.dateHeure.day == date.day);
      return match(t.depart, depart) &&
          match(t.arrivee, arrivee) &&
          sameDay &&
          t.placesRestantes >= places;
    }).toList();
  }

  @override
  Future<Trip> getTrip(String id) async {
    await Future.delayed(const Duration(milliseconds: 400));
    return _trips.firstWhere((t) => t.id == id);
  }
}
