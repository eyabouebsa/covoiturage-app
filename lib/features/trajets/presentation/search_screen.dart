import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_empty_state.dart';
import '../../../core/widgets/app_error_state.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../bookings/presentation/ride_reservation_sheet.dart';
import '../../rides/domain/available_ride.dart';
import '../../rides/presentation/ride_providers.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _formKey = GlobalKey<FormState>();
  final _departureController = TextEditingController();
  final _destinationController = TextEditingController();
  List<AvailableRide> _rides = const [];
  bool _isLoading = false;
  bool _hasSearched = false;
  String? _errorMessage;

  @override
  void dispose() {
    _departureController.dispose();
    _destinationController.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _hasSearched = true;
      _errorMessage = null;
    });

    try {
      final rides = await ref
          .read(rideRepositoryProvider)
          .searchAvailable(
            departure: _departureController.text,
            destination: _destinationController.text,
            from: DateTime.now(),
          );
      if (!mounted) return;
      setState(() => _rides = rides);
    } on AppException catch (error) {
      if (mounted) setState(() => _errorMessage = error.message);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _reserve(AvailableRide ride) async {
    final reserved = await showRideReservationSheet(context, ride);
    if (!mounted || reserved != true) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Votre demande de réservation a été envoyée.'),
      ),
    );
    await _search();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Rechercher un trajet')),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          children: [
            Form(
              key: _formKey,
              child: Column(
                children: [
                  AppTextField(
                    controller: _departureController,
                    label: 'Ville de départ',
                    hintText: 'Ex. Tunis',
                    prefixIcon: Icons.trip_origin_rounded,
                    textInputAction: TextInputAction.next,
                    validator: _requiredLocation,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppTextField(
                    controller: _destinationController,
                    label: 'Ville d’arrivée',
                    hintText: 'Ex. Sousse',
                    prefixIcon: Icons.place_outlined,
                    textInputAction: TextInputAction.search,
                    validator: _requiredLocation,
                    onSubmitted: (_) => _search(),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppButton(
                    label: 'Rechercher',
                    icon: Icons.search_rounded,
                    expand: true,
                    isLoading: _isLoading,
                    onPressed: _isLoading ? null : _search,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Expanded(child: _buildResults()),
          ],
        ),
      ),
    );
  }

  Widget _buildResults() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_errorMessage case final message?) {
      return AppErrorState(
        title: 'Recherche impossible',
        message: message,
        onRetry: _search,
      );
    }
    if (!_hasSearched) {
      return const AppEmptyState(
        title: 'Trouvez votre trajet',
        message: 'Saisissez un départ et une arrivée pour rechercher.',
        icon: Icons.search_rounded,
      );
    }
    if (_rides.isEmpty) {
      return const AppEmptyState(
        title: 'Aucun trajet disponible',
        message: 'Essayez d’autres villes ou relancez votre recherche.',
        icon: Icons.route_outlined,
      );
    }

    return ListView.separated(
      itemCount: _rides.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (context, index) {
        final ride = _rides[index];
        return AppCard(
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            onTap: () => _reserve(ride),
            trailing: const Icon(Icons.chevron_right_rounded),
            title: Text(
              '${ride.departure} → ${ride.destination}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xs),
              child: Text(
                '${_formatDeparture(ride.departureAt)}'
                ' • ${ride.availableSeats} place(s) restante(s)',
              ),
            ),
          ),
        );
      },
    );
  }

  static String? _requiredLocation(String? value) =>
      value == null || value.trim().isEmpty ? 'Saisissez une ville.' : null;

  static String _formatDeparture(DateTime value) {
    final date = value.toLocal();
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return '$day/$month/${date.year} à $hour:$minute';
  }
}
