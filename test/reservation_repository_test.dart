import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/core/network/database_client.dart';
import 'package:mobile_app/features/bookings/data/reservation_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  test('creates a reservation through the atomic RPC contract', () async {
    final database = _FakeDatabaseClient()..result = 'reservation-1';
    final repository = SupabaseReservationRepository(database);

    final reservationId = await repository.createForRide(
      rideId: 'ride-1',
      seatCount: 2,
    );

    expect(reservationId, 'reservation-1');
    expect(database.function, 'wassalni_reserver_trajet');
    expect(database.params, {'p_trajet_id': 'ride-1', 'p_nombre_places': 2});
  });

  test('driver decision calls the authenticated decision RPC', () async {
    final database = _FakeDatabaseClient();
    final repository = SupabaseReservationRepository(database);

    await repository.decide(reservationId: 'reservation-1', accept: true);

    expect(database.function, 'wassalni_decider_reservation');
    expect(database.params, {
      'p_reservation_id': 'reservation-1',
      'p_decision': 'accepter',
    });
  });

  test('boarding verification returns the RPC result', () async {
    final database = _FakeDatabaseClient()..result = true;
    final repository = SupabaseReservationRepository(database);

    final verified = await repository.verifyBoarding(
      reservationId: 'reservation-1',
      secretCode: 'A1B2C3D4E5F6',
    );

    expect(verified, isTrue);
    expect(database.function, 'wassalni_verifier_embarquement');
    expect(database.params, {
      'p_reservation_id': 'reservation-1',
      'p_code_secret': 'A1B2C3D4E5F6',
    });
  });
}

class _FakeDatabaseClient implements DatabaseClient {
  Object? result;
  String? function;
  Map<String, dynamic>? params;

  @override
  SupabaseQueryBuilder from(String table) => throw UnimplementedError();

  @override
  Future<Object?> rpc(String function, {Map<String, dynamic>? params}) async {
    this.function = function;
    this.params = params;
    return result;
  }
}
