import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() async {
  // Obligatoire pour initialiser les services avant de lancer l'app
  WidgetsFlutterBinding.ensureInitialized();

  // Initialisation de Supabase avec VOS clés
  await Supabase.initialize(
    url: 'https://pkccgbiqoomvjxompfto.supabase.co', // Votre URL
    anonKey: 'sb_publishable_Yt1gx1k3CCxKo6qldJgS1Q_FuYNlAjG', // Votre clé (qui commence par sb_publishable_...)
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Covoiturage',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const TestSupabasePage(),
    );
  }
}

class TestSupabasePage extends StatefulWidget {
  const TestSupabasePage({super.key});

  @override
  State<TestSupabasePage> createState() => _TestSupabasePageState();
}

class _TestSupabasePageState extends State<TestSupabasePage> {
  String _statusMessage = "Cliquez sur le bouton pour tester la connexion...";
  bool _isLoading = false;

  Future<void> testerConnexion() async {
    setState(() {
      _isLoading = true;
      _statusMessage = "Connexion en cours...";
    });

    try {
      // On essaie de récupérer les données de la table 'utilisateurs'
      final data = await Supabase.instance.client
          .from('utilisateurs')
          .select()
          .limit(1);

      setState(() {
        _statusMessage =
            "✅ Connexion réussie ! La table 'utilisateurs' existe. Données : $data";
      });
    } catch (e) {
      setState(() {
        _statusMessage = "❌ Erreur : $e";
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Test Connexion Supabase'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.cloud_sync, size: 80, color: Colors.blue),
              const SizedBox(height: 20),
              Text(
                _statusMessage,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 30),
              if (_isLoading)
                const CircularProgressIndicator()
              else
                ElevatedButton.icon(
                  onPressed: testerConnexion,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Tester la connexion à Supabase'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
