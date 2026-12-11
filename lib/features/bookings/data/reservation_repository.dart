import '../../../core/errors/app_exception.dart';
import '../../../core/errors/supabase_error_mapper.dart';
import '../../../core/network/database_client.dart';
import '../domain/reservation.dart';
import '../domain/driver_reservation.dart';
import '../domain/reservation_repository.dart';
import 'driver_reservation_mapper.dart';
import 'reservation_mapper.dart';

final class SupabaseReservationRepository implements ReservationRepository {
  const SupabaseReservationRepository(this._database);

  final DatabaseClient _database;

  @override
  Future<List<Reservation>> findForPassenger(String authUserId) async {
    try {
      final result = await _database
          .from('reservations')
          .select('id, trajet_id, statut, nombre_places')
          .eq('passager_id', authUserId)
          .order('created_at', ascending: false);

      return result.map(ReservationMapper.fromRow).toList(growable: false);
    } on AppException {
      rethrow;
    } catch (error) {
      throw SupabaseErrorMapper.map(error);
    }
  }

  @override
  Future<List<DriverReservation>> findForDriver() async {
    try {
      final result = await _database.rpc('wassalni_lister_demandes_conducteur');
      if (result is! List) {
        throw const DatabaseAppException(
          'La liste des demandes conducteur est invalide.',
          code: 'DRIVER_RESERVATIONS_RESPONSE_INVALID',
        );
      }

      return result
          .map((row) {
            if (row is! Map<String, dynamic>) {
              throw const DatabaseAppException(
                'Une demande conducteur est invalide.',
                code: 'DRIVER_RESERVATION_INVALID',
              );
            }
            return DriverReservationMapper.fromRow(row);
          })
          .toList(growable: false);
    } on AppException {
      rethrow;
    } catch (error) {
      throw SupabaseErrorMapper.map(error);
    }
  }

  @override
  Future<String> createForRide({
    required String rideId,
    required int seatCount,
  }) async {
    try {
      final result = await _database.rpc(
        'wassalni_reserver_trajet',
        params: {'p_trajet_id': rideId, 'p_nombre_places': seatCount},
      );

      if (result is String && result.trim().isNotEmpty) return result;
      throw const DatabaseAppException(
        'La fonction de réservation n’a pas retourné son identifiant.',
        code: 'RESERVATION_RESPONSE_INVALID',
      );
    } on AppException {
      rethrow;
    } catch (error) {
      throw SupabaseErrorMapper.map(error);
    }
  }

  @override
  Future<void> decide({
    required String reservationId,
    required bool accept,
  }) async {
    try {
      await _database.rpc(
        'wassalni_decider_reservation',
        params: {
          'p_reservation_id': reservationId,
          'p_decision': accept ? 'accepter' : 'annuler',
        },
      );
    } on AppException {
      rethrow;
    } catch (error) {
      throw SupabaseErrorMapper.map(error);
    }
  }

  @override
  Future<bool> verifyBoarding({
    required String reservationId,
    required String secretCode,
  }) async {
    try {
      final result = await _database.rpc(
        'wassalni_verifier_embarquement',
        params: {
          'p_reservation_id': reservationId,
          'p_code_secret': secretCode,
        },
      );
      if (result is bool) return result;
      throw const DatabaseAppException(
        'La réponse de vérification de l’embarquement est invalide.',
        code: 'BOARDING_VERIFICATION_RESPONSE_INVALID',
      );
    } on AppException {
      rethrow;
    } catch (error) {
      throw SupabaseErrorMapper.map(error);
    }
  }
}
