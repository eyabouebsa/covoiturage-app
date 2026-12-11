import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/core/network/database_client.dart';
import 'package:mobile_app/features/rides/data/supabase_ride_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  test('publishes a ride through the authenticated RPC contract', () async {
    final database = _FakeDatabaseClient()..result = 'ride-1';
    final repository = SupabaseRideRepository(database);
    final departureAt = DateTime(2026, 12, 12, 8);

    final rideId = await repository.createRide(
      departure: ' Tunis ',
      destination: 'Sousse ',
      departureAt: departureAt,
      totalSeats: 3,
      fee: 12.5,
    );

    expect(rideId, 'ride-1');
    expect(database.function, 'wassalni_publier_trajet');
    expect(database.params, {
      'p_depart': 'Tunis',
      'p_arrivee': 'Sousse',
      'p_date_heure': departureAt.toUtc().toIso8601String(),
      'p_places_totales': 3,
      'p_frais': 12.5,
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
