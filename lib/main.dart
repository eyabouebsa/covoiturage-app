import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:covoiturage_app/app/routes.dart';
import 'package:covoiturage_app/providers/session_provider.dart';
import 'package:covoiturage_app/providers/trips_provider.dart';
import 'package:covoiturage_app/services/auth_repository.dart';
import 'package:covoiturage_app/services/fake_auth_repository.dart';
import 'package:covoiturage_app/services/fake_trip_repository.dart';
import 'package:covoiturage_app/services/trip_repository.dart';
import 'package:covoiturage_app/theme/app_theme.dart';

void main() {
  // Eya: Supabase.initialize(...) goes here once the keys are agreed
  // (make main async and call WidgetsFlutterBinding.ensureInitialized()).
  runApp(const CovoiturageApp());
}

class CovoiturageApp extends StatelessWidget {
  const CovoiturageApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // SWAP POINTS: replace each Fake* with the Supabase version
        // when Eya's implementations exist. No screen needs to change.
        Provider<AuthRepository>(create: (_) => FakeAuthRepository()),
        Provider<TripRepository>(create: (_) => FakeTripRepository()),
        ChangeNotifierProvider(
          create: (ctx) => SessionProvider(ctx.read<AuthRepository>()),
        ),
        ChangeNotifierProvider(
          create: (ctx) => TripsProvider(ctx.read<TripRepository>())..load(),
        ),
      ],
      child: MaterialApp(
        title: 'Covoiturage',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        initialRoute: Routes.login,
        onGenerateRoute: onGenerateRoute,
      ),
    );
  }
}