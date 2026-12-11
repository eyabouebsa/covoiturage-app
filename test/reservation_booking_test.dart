import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/features/bookings/domain/reservation.dart';
import 'package:mobile_app/features/bookings/domain/driver_reservation.dart';
import 'package:mobile_app/features/bookings/domain/reservation_repository.dart';
import 'package:mobile_app/features/bookings/presentation/reservation_providers.dart';
import 'package:mobile_app/features/dashboard/presentation/dashboard_ride_provider.dart';
import 'package:mobile_app/features/dashboard/presentation/widgets/dashboard_available_rides.dart';
import 'package:mobile_app/features/rides/domain/available_ride.dart';
import 'package:mobile_app/features/rides/domain/ride_repository.dart';
import 'package:mobile_app/features/rides/presentation/ride_providers.dart';
import 'package:mobile_app/features/trajets/presentation/search_screen.dart';

void main() {
  testWidgets('tapping a dashboard trip opens the reservation flow', (
    tester,
  ) async {
    final reservationRepository = _FakeReservationRepository();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          dashboardAvailableRidesProvider.overrideWith((ref) async => [_ride]),
          reservationRepositoryProvider.overrideWithValue(
            reservationRepository,
          ),
        ],
        child: const MaterialApp(
          home: Scaffold(body: DashboardAvailableRides()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.textContaining('Tunis'));
    await tester.pumpAndSettle();
    expect(find.text('Réserver ce trajet'), findsOneWidget);

    await tester.tap(find.text('Envoyer la demande'));
    await tester.pumpAndSettle();

    expect(reservationRepository.createdRideId, 'ride-1');
    expect(reservationRepository.createdSeatCount, 1);
  });

  testWidgets('tapping a ride opens booking and submits the selected seats', (
    tester,
  ) async {
    final reservationRepository = _FakeReservationRepository();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          rideRepositoryProvider.overrideWithValue(_FakeRideRepository()),
          reservationRepositoryProvider.overrideWithValue(
            reservationRepository,
          ),
        ],
        child: const MaterialApp(home: SearchScreen()),
      ),
    );

    await tester.enterText(find.byType(TextFormField).at(0), 'Tunis');
    await tester.enterText(find.byType(TextFormField).at(1), 'Sousse');
    await tester.tap(find.text('Rechercher'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Tunis → Sousse'));
    await tester.pumpAndSettle();
    expect(find.text('Réserver ce trajet'), findsOneWidget);

    await tester.tap(find.byTooltip('Ajouter une place'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.byKey(const Key('reservation-seat-count'))).data,
      '2',
    );

    await tester.tap(find.text('Envoyer la demande'));
    await tester.pumpAndSettle();

    expect(reservationRepository.createdRideId, 'ride-1');
    expect(reservationRepository.createdSeatCount, 2);
    expect(
      find.text('Votre demande de réservation a été envoyée.'),
      findsOneWidget,
    );
  });
}

class _FakeRideRepository implements RideRepository {
  @override
  Future<List<AvailableRide>> searchAvailable({
    required String departure,
    required String destination,
    required DateTime from,
    int limit = 20,
  }) async => [_ride];

  @override
  Future<List<AvailableRide>> findUpcomingAvailable({
    required DateTime from,
    int limit = 5,
  }) async => [_ride];

  @override
  Future<List<AvailableRide>> findByIds(List<String> rideIds) async => [_ride];

  @override
  Future<List<AvailableRide>> findMyTrips(String authUserId) async => [_ride];

  @override
  Future<String> createRide({
    required String departure,
    required String destination,
    required DateTime departureAt,
    required int totalSeats,
    required double fee,
  }) async => 'ride-1';
}

class _FakeReservationRepository implements ReservationRepository {
  String? createdRideId;
  int? createdSeatCount;

  @override
  Future<String> createForRide({
    required String rideId,
    required int seatCount,
  }) async {
    createdRideId = rideId;
    createdSeatCount = seatCount;
    return 'reservation-1';
  }

  @override
  Future<List<Reservation>> findForPassenger(String authUserId) async =>
      const [];

  @override
  Future<List<DriverReservation>> findForDriver() async => const [];

  @override
  Future<void> decide({
    required String reservationId,
    required bool accept,
  }) async {}

  @override
  Future<bool> verifyBoarding({
    required String reservationId,
    required String secretCode,
  }) async => false;
}

final _ride = AvailableRide(
  id: 'ride-1',
  departure: 'Tunis',
  destination: 'Sousse',
  departureAt: DateTime(2026, 12, 12, 8),
  totalSeats: 3,
  availableSeats: 2,
  fee: 12,
);
