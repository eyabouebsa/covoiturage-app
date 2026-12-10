import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() async {
  // Obligatoire pour initialiser les services avant de lancer l'app
  WidgetsFlutterBinding.ensureInitialized();

void main() {
  // Eya: Supabase.initialize(...) goes here once the keys are agreed.
  runApp(const CovoiturageApp());
}

class CovoiturageApp extends StatelessWidget {
  const CovoiturageApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // SINGLE SWAP POINT: replace FakeTripRepository with
        // SupabaseTripRepository() when Eya's version exists.
        Provider<TripRepository>(create: (_) => FakeTripRepository()),
        ChangeNotifierProvider(
          create: (ctx) => TripsProvider(ctx.read<TripRepository>())..load(),
        ),
      ],
      child: MaterialApp(
        title: 'Covoiturage',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        // Temporary start page until login (Eya) and home exist.
        initialRoute: Routes.results,
        onGenerateRoute: onGenerateRoute,
      ),
    );
  }
}
