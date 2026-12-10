import 'package:flutter/material.dart';
import 'package:covoiturage_app/models/trip.dart';
import 'package:covoiturage_app/theme/app_theme.dart';

class TripCard extends StatelessWidget {
  const TripCard({super.key, required this.trip, required this.onTap});

  final Trip trip;
  final VoidCallback onTap;

  String _two(int n) => n.toString().padLeft(2, '0');

  String get _when {
    final d = trip.dateHeure;
    return '${_two(d.day)}/${_two(d.month)} · ${_two(d.hour)}:${_two(d.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Container(
      margin: const EdgeInsets.only(bottom: Gap.m),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        // Shadow tinted with the base colour, never pure black.
        boxShadow: [
          BoxShadow(
            color: AppColors.blue.withValues(alpha: 0.08),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(Gap.l),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(trip.depart, style: text.titleMedium),
                  const Expanded(child: _RouteThread()),
                  Text(trip.arrivee, style: text.titleMedium),
                ],
              ),
              const SizedBox(height: Gap.s),
              Text(_when, style: text.bodySmall),
              const SizedBox(height: Gap.m),
              Row(
                children: [
                  _SeatDots(
                      total: trip.placesTotales, left: trip.placesRestantes),
                  const Spacer(),
                  Text('${trip.frais.toStringAsFixed(0)} TND',
                      style: text.titleMedium),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Dotted line between the two cities.
class _RouteThread extends StatelessWidget {
  const _RouteThread();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Gap.s),
      child: Row(
        children: [
          const Icon(Icons.circle, size: 8, color: AppColors.blue),
          Expanded(
            child: LayoutBuilder(
              builder: (context, c) {
                final dots = (c.maxWidth / 8).floor();
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: List.generate(
                    dots,
                    (_) => Container(
                        width: 3,
                        height: 3,
                        decoration: const BoxDecoration(
                            color: AppColors.muted, shape: BoxShape.circle)),
                  ),
                );
              },
            ),
          ),
          const Icon(Icons.circle, size: 8, color: AppColors.terracotta),
        ],
      ),
    );
  }
}

/// One seat icon per seat: filled = still free.
class _SeatDots extends StatelessWidget {
  const _SeatDots({required this.total, required this.left});

  final int total;
  final int left;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        ...List.generate(
          total,
          (i) => Padding(
            padding: const EdgeInsets.only(right: Gap.xs),
            child: Icon(Icons.event_seat,
                size: 16,
                color: i < left
                    ? AppColors.blue
                    : AppColors.muted.withValues(alpha: 0.3)),
          ),
        ),
        const SizedBox(width: Gap.xs),
        Text(left == 0 ? 'Complet' : '$left place${left > 1 ? 's' : ''}',
            style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
