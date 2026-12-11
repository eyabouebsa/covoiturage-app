import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_button.dart';
import '../../rides/domain/available_ride.dart';
import 'reservation_providers.dart';

Future<bool?> showRideReservationSheet(
  BuildContext context,
  AvailableRide ride,
) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => RideReservationSheet(ride: ride),
  );
}

class RideReservationSheet extends ConsumerStatefulWidget {
  const RideReservationSheet({super.key, required this.ride});

  final AvailableRide ride;

  @override
  ConsumerState<RideReservationSheet> createState() =>
      _RideReservationSheetState();
}

class _RideReservationSheetState extends ConsumerState<RideReservationSheet> {
  int _seatCount = 1;
  bool _isSubmitting = false;
  String? _errorMessage;

  Future<void> _submit() async {
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      await ref
          .read(reservationRepositoryProvider)
          .createForRide(rideId: widget.ride.id, seatCount: _seatCount);
      if (mounted) Navigator.of(context).pop(true);
    } on AppException catch (error) {
      if (mounted) setState(() => _errorMessage = error.message);
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ride = widget.ride;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Réserver ce trajet',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              '${ride.departure} → ${ride.destination}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              '${_formatDeparture(ride.departureAt)}'
              ' • ${ride.availableSeats} place(s) disponible(s)',
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                const Expanded(child: Text('Nombre de places')),
                IconButton(
                  tooltip: 'Retirer une place',
                  onPressed: _isSubmitting || _seatCount <= 1
                      ? null
                      : () => setState(() => _seatCount--),
                  icon: const Icon(Icons.remove_circle_outline_rounded),
                ),
                Text(
                  '$_seatCount',
                  key: const Key('reservation-seat-count'),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                IconButton(
                  tooltip: 'Ajouter une place',
                  onPressed: _isSubmitting || _seatCount >= ride.availableSeats
                      ? null
                      : () => setState(() => _seatCount++),
                  icon: const Icon(Icons.add_circle_outline_rounded),
                ),
              ],
            ),
            if (_errorMessage case final message?) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                message,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            AppButton(
              label: 'Envoyer la demande',
              icon: Icons.event_seat_outlined,
              expand: true,
              isLoading: _isSubmitting,
              onPressed: _isSubmitting ? null : _submit,
            ),
          ],
        ),
      ),
    );
  }

  static String _formatDeparture(DateTime value) {
    final date = value.toLocal();
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return '$day/$month/${date.year} à $hour:$minute';
  }
}
