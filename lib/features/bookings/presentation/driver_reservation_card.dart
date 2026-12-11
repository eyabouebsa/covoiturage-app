import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_text_field.dart';
import '../domain/driver_reservation.dart';

class DriverReservationCard extends StatefulWidget {
  const DriverReservationCard({
    super.key,
    required this.reservation,
    required this.isWorking,
    required this.onDecision,
    required this.onVerifyBoarding,
  });

  final DriverReservation reservation;
  final bool isWorking;
  final Future<void> Function(String reservationId, bool accept) onDecision;
  final Future<void> Function(String reservationId, String code)
  onVerifyBoarding;

  @override
  State<DriverReservationCard> createState() => _DriverReservationCardState();
}

class _DriverReservationCardState extends State<DriverReservationCard> {
  final _codeController = TextEditingController();

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reservation = widget.reservation;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '${reservation.departure} → ${reservation.destination}',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            '${_formatDate(reservation.departureAt)}'
            ' • ${reservation.seatCount} place(s)',
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Passager : ${reservation.passengerName}',
            style: Theme.of(context).textTheme.labelLarge,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text('Statut : ${_statusLabel(reservation.status)}'),
          if (reservation.status == 'en_attente') ...[
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: 'Accepter',
                    icon: Icons.check_rounded,
                    expand: true,
                    isLoading: widget.isWorking,
                    onPressed: widget.isWorking
                        ? null
                        : () => widget.onDecision(reservation.id, true),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: AppButton(
                    label: 'Annuler',
                    icon: Icons.close_rounded,
                    variant: AppButtonVariant.outlined,
                    expand: true,
                    onPressed: widget.isWorking
                        ? null
                        : () => widget.onDecision(reservation.id, false),
                  ),
                ),
              ],
            ),
          ],
          if (reservation.status == 'acceptee') ...[
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              controller: _codeController,
              label: 'Code secret du passager',
              hintText: 'Saisir le code présenté',
              textInputAction: TextInputAction.done,
            ),
            const SizedBox(height: AppSpacing.sm),
            AppButton(
              label: 'Valider l’embarquement',
              icon: Icons.verified_outlined,
              expand: true,
              isLoading: widget.isWorking,
              onPressed: widget.isWorking
                  ? null
                  : () => widget.onVerifyBoarding(
                      reservation.id,
                      _codeController.text.trim(),
                    ),
            ),
          ],
          if (reservation.status == 'embarquee') ...[
            const SizedBox(height: AppSpacing.sm),
            const Text('Embarquement vérifié.'),
          ],
        ],
      ),
    );
  }

  static String _statusLabel(String status) => switch (status) {
    'en_attente' => 'En attente',
    'acceptee' => 'Acceptée',
    'annulee' => 'Annulée',
    'embarquee' => 'Embarquée',
    _ => status,
  };

  static String _formatDate(DateTime value) {
    final date = value.toLocal();
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return '$day/$month/${date.year} à $hour:$minute';
  }
}
