import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_empty_state.dart';
import '../../../core/widgets/app_error_state.dart';
import '../../auth/presentation/auth_providers.dart';
import '../../bookings/domain/driver_reservation.dart';
import '../../bookings/domain/reservation.dart';
import '../../bookings/presentation/driver_reservation_card.dart';
import '../../bookings/presentation/reservation_providers.dart';
import '../../notifications/presentation/notification_providers.dart';
import '../../rides/domain/available_ride.dart';
import '../../rides/presentation/ride_providers.dart';

class MesTrajetsScreen extends ConsumerStatefulWidget {
  const MesTrajetsScreen({super.key, this.initialTab = 0});

  final int initialTab;

  @override
  ConsumerState<MesTrajetsScreen> createState() => _MesTrajetsScreenState();
}

class _MesTrajetsScreenState extends ConsumerState<MesTrajetsScreen> {
  List<AvailableRide> _driverTrips = const [];
  List<DriverReservation> _driverReservations = const [];
  List<Reservation> _passengerReservations = const [];
  Map<String, AvailableRide> _reservationRides = const {};
  bool _isLoading = true;
  String? _errorMessage;
  String? _processingReservationId;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final session = await ref.read(authSessionProvider.future);
      if (session == null) {
        throw const AuthenticationAppException(
          'Une session authentifiée est nécessaire.',
        );
      }

      final rideRepository = ref.read(rideRepositoryProvider);
      final reservationRepository = ref.read(reservationRepositoryProvider);
      final reservations = await reservationRepository.findForPassenger(
        session.user.id,
      );
      final driverReservations = await reservationRepository.findForDriver();
      final rides = await rideRepository.findMyTrips(session.user.id);
      final reservationRideIds = reservations
          .map((reservation) => reservation.rideId)
          .whereType<String>()
          .toSet()
          .toList(growable: false);
      final reservationRides = await rideRepository.findByIds(
        reservationRideIds,
      );

      if (!mounted) return;
      setState(() {
        _driverTrips = rides;
        _driverReservations = driverReservations;
        _passengerReservations = reservations;
        _reservationRides = {
          for (final ride in reservationRides) ride.id: ride,
        };
      });
    } on AppException catch (error) {
      if (mounted) setState(() => _errorMessage = error.message);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _decideReservation(String reservationId, bool accept) async {
    setState(() {
      _processingReservationId = reservationId;
      _errorMessage = null;
    });

    try {
      await ref
          .read(reservationRepositoryProvider)
          .decide(reservationId: reservationId, accept: accept);
      ref.invalidate(currentUserNotificationsProvider);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            accept
                ? 'Réservation acceptée. Le passager recevra son code secret.'
                : 'Demande annulée; les places ont été libérées.',
          ),
        ),
      );
      await _load();
    } on AppException catch (error) {
      if (mounted) setState(() => _errorMessage = error.message);
    } finally {
      if (mounted) setState(() => _processingReservationId = null);
    }
  }

  Future<void> _verifyBoarding(String reservationId, String code) async {
    if (code.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Saisissez le code montré par le passager.'),
        ),
      );
      return;
    }

    setState(() {
      _processingReservationId = reservationId;
      _errorMessage = null;
    });

    try {
      final verified = await ref
          .read(reservationRepositoryProvider)
          .verifyBoarding(reservationId: reservationId, secretCode: code);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            verified
                ? 'Identité vérifiée; embarquement validé.'
                : 'Code incorrect ou nombre maximal d’essais atteint.',
          ),
        ),
      );
      if (verified) await _load();
      if (verified) ref.invalidate(currentUserNotificationsProvider);
    } on AppException catch (error) {
      if (mounted) setState(() => _errorMessage = error.message);
    } finally {
      if (mounted) setState(() => _processingReservationId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      initialIndex: widget.initialTab.clamp(0, 1),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Mes trajets'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Conducteur'),
              Tab(text: 'Passager'),
            ],
          ),
        ),
        body: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_errorMessage case final message?) {
      return AppErrorState(
        title: 'Impossible de charger vos trajets',
        message: message,
        onRetry: _load,
      );
    }

    return TabBarView(
      children: [_buildDriverTrips(), _buildPassengerReservations()],
    );
  }

  Widget _buildDriverTrips() {
    if (_driverTrips.isEmpty && _driverReservations.isEmpty) {
      return const AppEmptyState(
        title: 'Aucun trajet publié',
        message: 'Vos trajets et demandes de réservation apparaîtront ici.',
        icon: Icons.directions_car_outlined,
      );
    }

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        if (_driverReservations.isNotEmpty) ...[
          Text(
            'Demandes de réservation',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpacing.sm),
          for (final reservation in _driverReservations) ...[
            DriverReservationCard(
              reservation: reservation,
              isWorking: _processingReservationId == reservation.id,
              onDecision: _decideReservation,
              onVerifyBoarding: _verifyBoarding,
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
        ],
        if (_driverTrips.isNotEmpty) ...[
          Text(
            'Mes trajets publiés',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpacing.sm),
          for (final ride in _driverTrips) ...[
            AppCard(
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('${ride.departure} → ${ride.destination}'),
                subtitle: Text(
                  '${_formatDate(ride.departureAt)}'
                  ' • ${ride.availableSeats}/${ride.totalSeats} places',
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
        ],
      ],
    );
  }

  Widget _buildPassengerReservations() {
    if (_passengerReservations.isEmpty) {
      return const AppEmptyState(
        title: 'Aucune réservation',
        message: 'Vos demandes de réservation apparaîtront ici.',
        icon: Icons.event_seat_outlined,
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.md),
      itemCount: _passengerReservations.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (context, index) {
        final reservation = _passengerReservations[index];
        final ride = reservation.rideId == null
            ? null
            : _reservationRides[reservation.rideId];
        return AppCard(
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              ride == null
                  ? 'Trajet indisponible'
                  : '${ride.departure} → ${ride.destination}',
            ),
            subtitle: Text(
              'Statut : ${_reservationStatusLabel(reservation.status)}'
              ' • ${reservation.seatCount} place(s)'
              '${ride == null ? '' : ' • ${_formatDate(ride.departureAt)}'}',
            ),
          ),
        );
      },
    );
  }

  static String _formatDate(DateTime value) {
    final date = value.toLocal();
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return '$day/$month/${date.year} à $hour:$minute';
  }

  static String _reservationStatusLabel(String? status) => switch (status) {
    'en_attente' => 'En attente',
    'acceptee' => 'Acceptée',
    'annulee' => 'Annulée',
    'embarquee' => 'Embarquée',
    _ => status ?? 'inconnu',
  };
}
