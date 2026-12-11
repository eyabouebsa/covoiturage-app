import '../../../core/errors/app_exception.dart';
import '../../../core/errors/supabase_error_mapper.dart';
import '../../../core/network/database_client.dart';
import '../domain/available_ride.dart';
import '../domain/ride_repository.dart';
import 'available_ride_mapper.dart';

final class SupabaseRideRepository implements RideRepository {
  const SupabaseRideRepository(this._database);

  final DatabaseClient _database;

  @override
  Future<List<AvailableRide>> findUpcomingAvailable({
    required DateTime from,
    int limit = 5,
  }) async {
    try {
      final result = await _database
          .from('trajets')
          .select(
            'id, depart, arrivee, date_heure, places_totales, '
            'places_restantes, frais',
          )
          .eq('statut', 'actif')
          .gt('places_restantes', 0)
          .gte('date_heure', from.toIso8601String())
          .order('date_heure')
          .limit(limit);

      return result.map(AvailableRideMapper.fromRow).toList(growable: false);
    } on AppException {
      rethrow;
    } catch (error) {
      throw SupabaseErrorMapper.map(error);
    }
  }

  @override
  Future<List<AvailableRide>> searchAvailable({
    required String departure,
    required String destination,
    required DateTime from,
    int limit = 20,
  }) async {
    try {
      final result = await _database
          .from('trajets')
          .select(
            'id, depart, arrivee, date_heure, places_totales, '
            'places_restantes, frais',
          )
          .eq('statut', 'actif')
          .gt('places_restantes', 0)
          .ilike('depart', '%${departure.trim()}%')
          .ilike('arrivee', '%${destination.trim()}%')
          .gte('date_heure', from.toIso8601String())
          .order('date_heure')
          .limit(limit);

      return result.map(AvailableRideMapper.fromRow).toList(growable: false);
    } on AppException {
      rethrow;
    } catch (error) {
      throw SupabaseErrorMapper.map(error);
    }
  }

  @override
  Future<List<AvailableRide>> findByIds(List<String> rideIds) async {
    if (rideIds.isEmpty) return const [];

    try {
      final result = await _database
          .from('trajets')
          .select(
            'id, depart, arrivee, date_heure, places_totales, '
            'places_restantes, frais',
          )
          .inFilter('id', rideIds)
          .order('date_heure');

      return result.map(AvailableRideMapper.fromRow).toList(growable: false);
    } on AppException {
      rethrow;
    } catch (error) {
      throw SupabaseErrorMapper.map(error);
    }
  }

  @override
  Future<List<AvailableRide>> findMyTrips(String authUserId) async {
    try {
      final result = await _database
          .from('trajets')
          .select(
            'id, depart, arrivee, date_heure, places_totales, '
            'places_restantes, frais',
          )
          .eq('conducteur_id', authUserId)
          .order('date_heure', ascending: false);

      return result.map(AvailableRideMapper.fromRow).toList(growable: false);
    } on AppException {
      rethrow;
    } catch (error) {
      throw SupabaseErrorMapper.map(error);
    }
  }

  @override
  Future<String> createRide({
    required String departure,
    required String destination,
    required DateTime departureAt,
    required int totalSeats,
    required double fee,
  }) async {
    try {
      final result = await _database.rpc(
        'wassalni_publier_trajet',
        params: {
          'p_depart': departure.trim(),
          'p_arrivee': destination.trim(),
          'p_date_heure': departureAt.toUtc().toIso8601String(),
          'p_places_totales': totalSeats,
          'p_frais': fee,
        },
      );

      if (result is String && result.trim().isNotEmpty) return result;
      throw const DatabaseAppException(
        'La fonction de publication n’a pas retourné son identifiant.',
        code: 'RIDE_PUBLISH_RESPONSE_INVALID',
      );
    } on AppException {
      rethrow;
    } catch (error) {
      throw SupabaseErrorMapper.map(error);
    }
  }
}
