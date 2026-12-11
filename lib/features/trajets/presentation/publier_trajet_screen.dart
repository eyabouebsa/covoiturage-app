import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../dashboard/presentation/dashboard_ride_provider.dart';
import '../../rides/presentation/ride_providers.dart';

class PublierTrajetScreen extends ConsumerStatefulWidget {
  const PublierTrajetScreen({super.key});

  @override
  ConsumerState<PublierTrajetScreen> createState() =>
      _PublierTrajetScreenState();
}

class _PublierTrajetScreenState extends ConsumerState<PublierTrajetScreen> {
  final _formKey = GlobalKey<FormState>();
  final _departureController = TextEditingController();
  final _destinationController = TextEditingController();
  final _seatsController = TextEditingController(text: '1');
  final _feeController = TextEditingController(text: '0');
  DateTime? _departureAt;
  String? _departureError;
  String? _errorMessage;
  String? _successMessage;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _departureController.dispose();
    _destinationController.dispose();
    _seatsController.dispose();
    _feeController.dispose();
    super.dispose();
  }

  Future<void> _selectDepartureDateTime() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: now.add(const Duration(days: 1)),
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: now.add(const Duration(days: 365)),
    );
    if (!mounted || date == null) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(
        _departureAt ?? now.add(const Duration(days: 1)),
      ),
    );
    if (!mounted || time == null) return;

    setState(() {
      _departureAt = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
      _departureError = null;
      _errorMessage = null;
      _successMessage = null;
    });
  }

  Future<void> _publish() async {
    if (!_formKey.currentState!.validate()) return;

    final departureAt = _departureAt;
    if (departureAt == null || !departureAt.isAfter(DateTime.now())) {
      setState(() {
        _departureError = departureAt == null
            ? 'Choisissez la date et l’heure du départ.'
            : 'Le départ doit être dans le futur.';
        _errorMessage = null;
        _successMessage = null;
      });
      return;
    }

    final totalSeats = int.parse(_seatsController.text.trim());
    final fee = double.parse(_feeController.text.trim().replaceAll(',', '.'));

    setState(() {
      _isSubmitting = true;
      _departureError = null;
      _errorMessage = null;
      _successMessage = null;
    });

    try {
      await ref
          .read(rideRepositoryProvider)
          .createRide(
            departure: _departureController.text,
            destination: _destinationController.text,
            departureAt: departureAt,
            totalSeats: totalSeats,
            fee: fee,
          );
      if (!mounted) return;

      ref.invalidate(dashboardAvailableRidesProvider);
      setState(() {
        _successMessage = 'Votre trajet a été publié.';
        _departureController.clear();
        _destinationController.clear();
        _seatsController.text = '1';
        _feeController.text = '0';
        _departureAt = null;
      });
    } on AppException catch (error) {
      if (mounted) setState(() => _errorMessage = error.message);
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Publier un trajet')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: AppCard(
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Votre prochain trajet',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    AppTextField(
                      controller: _departureController,
                      label: 'Ville de départ',
                      hintText: 'Ex. Tunis',
                      prefixIcon: Icons.trip_origin_rounded,
                      textInputAction: TextInputAction.next,
                      validator: _validateDeparture,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppTextField(
                      controller: _destinationController,
                      label: 'Ville d’arrivée',
                      hintText: 'Ex. Sousse',
                      prefixIcon: Icons.place_outlined,
                      textInputAction: TextInputAction.next,
                      validator: _validateDestination,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppButton(
                      label: _departureAt == null
                          ? 'Date/heure'
                          : _formatDeparture(_departureAt!),
                      icon: Icons.schedule_rounded,
                      variant: AppButtonVariant.outlined,
                      expand: true,
                      onPressed: _isSubmitting
                          ? null
                          : _selectDepartureDateTime,
                    ),
                    if (_departureError case final message?) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        message,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.md),
                    AppTextField(
                      controller: _seatsController,
                      label: 'Nombre de places',
                      hintText: '1',
                      prefixIcon: Icons.event_seat_outlined,
                      keyboardType: TextInputType.number,
                      validator: _validateSeats,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppTextField(
                      controller: _feeController,
                      label: 'Frais par passager (TND)',
                      hintText: '0',
                      prefixIcon: Icons.payments_outlined,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      validator: _validateFee,
                    ),
                    if (_errorMessage case final message?) ...[
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        message,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ],
                    if (_successMessage case final message?) ...[
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        message,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.lg),
                    AppButton(
                      label: 'Publier',
                      icon: Icons.add_circle_outline_rounded,
                      expand: true,
                      isLoading: _isSubmitting,
                      onPressed: _isSubmitting ? null : _publish,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  String? _validateDeparture(String? value) =>
      value == null || value.trim().isEmpty
      ? 'Saisissez une ville de départ.'
      : null;

  String? _validateDestination(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Saisissez une ville d’arrivée.';
    }
    if (value.trim().toLowerCase() ==
        _departureController.text.trim().toLowerCase()) {
      return 'Le départ et l’arrivée doivent être différents.';
    }
    return null;
  }

  static String? _validateSeats(String? value) {
    final seats = int.tryParse(value?.trim() ?? '');
    return seats == null || seats < 1
        ? 'Saisissez un nombre de places supérieur à zéro.'
        : null;
  }

  static String? _validateFee(String? value) {
    final fee = double.tryParse((value ?? '').trim().replaceAll(',', '.'));
    return fee == null || !fee.isFinite || fee < 0
        ? 'Saisissez des frais valides ou 0.'
        : null;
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
