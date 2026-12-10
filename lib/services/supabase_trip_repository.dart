import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:covoiturage_app/models/trip.dart';
import 'package:covoiturage_app/services/trip_repository.dart';

/// REAL data from the `trajets` table (read-only: search + detail).
/// Publishing a trip and reservations stay in Eya's functions.
class SupabaseTripRepository implements TripRepository {
  final SupabaseClient _db = Supabase.instance.client;

  @override
  Future<List<Trip>> searchTrips({
    String? depart,
    String? arrivee,
    DateTime? date,
    int places = 1,
  }) async {
    var query = _db.from('trajets').select().gte('places_restantes', places);

    if (depart != null && depart.trim().isNotEmpty) {
      query = query.ilike('depart', '%${depart.trim()}%');
    }
    if (arrivee != null && arrivee.trim().isNotEmpty) {
      query = query.ilike('arrivee', '%${arrivee.trim()}%');
    }
    if (date != null) {
      final start = DateTime(date.year, date.month, date.day);
      final end = start.add(const Duration(days: 1));
      query = query
          .gte('date_heure', start.toUtc().toIso8601String())
          .lt('date_heure', end.toUtc().toIso8601String());
    }

    final rows = await query.order('date_heure');
    return rows.map((row) => Trip.fromJson(row)).toList();
  }

  @override
  Future<Trip> getTrip(String id) async {
    final row = await _db.from('trajets').select().eq('id', id).single();
    return Trip.fromJson(row);
  }
}
