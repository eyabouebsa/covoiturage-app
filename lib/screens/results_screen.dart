import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:covoiturage_app/app/routes.dart';
import 'package:covoiturage_app/providers/trips_provider.dart';
import 'package:covoiturage_app/widgets/state_views.dart';
import 'package:covoiturage_app/widgets/trip_card.dart';
import 'package:covoiturage_app/theme/app_theme.dart';

/// CDC screen 3: list of trips found.
/// Data flow: FakeTripRepository -> TripsProvider -> this screen.
class ResultsScreen extends StatelessWidget {
  const ResultsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TripsProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Trajets disponibles')),
      body: switch (provider.status) {
        LoadStatus.loading => const LoadingView(),
        LoadStatus.error => ErrorView(
            message: provider.errorMessage ?? 'Erreur inconnue',
            onRetry: () => context.read<TripsProvider>().load(),
          ),
        LoadStatus.success => provider.trips.isEmpty
            ? const EmptyView(
                message: 'Aucun trajet trouvé',
                hint: 'Essayez une autre date ou un autre gouvernorat.',
              )
            : ListView.builder(
                padding: const EdgeInsets.all(Gap.m),
                itemCount: provider.trips.length,
                itemBuilder: (context, i) {
                  final trip = provider.trips[i];
                  return TripCard(
                    trip: trip,
                    onTap: () => Navigator.pushNamed(
                        context, Routes.tripDetail,
                        arguments: trip),
                  );
                },
              ),
      },
    );
  }
}
