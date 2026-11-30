import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'services/auth_service.dart';
import 'services/trajet_service.dart'; // <-- NOUVEL IMPORT AJOUTÉ

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://pkccgbiqoomvjxompfto.supabase.co',
    anonKey: 'sb_publishable_Yt1gx1k3CCxKo6qldJgS1Q_FuYNlAjG',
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
      // ⚠️ CHANGÉ ICI : on passe à l'écran de test des trajets
      home: const TestTrajetPage(),
    );
  }
}

// ==========================================
// VOTRE ANCIENNE CLASSE DE TEST AUTH (gardée au cas où)
// ==========================================
class TestSupabasePage extends StatefulWidget {
  const TestSupabasePage({super.key});

  @override
  State<TestSupabasePage> createState() => _TestSupabasePageState();
}

class _TestSupabasePageState extends State<TestSupabasePage> {
  String _statusMessage = "Cliquez sur un bouton pour tester...";
  bool _isLoading = false;

  Future<void> testerConnexion() async {
    setState(() {
      _isLoading = true;
      _statusMessage = "Connexion en cours...";
    });

    try {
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

  Future<void> testerInscription() async {
    setState(() {
      _isLoading = true;
      _statusMessage = "Inscription en cours...";
    });

    final emailUnique = 'eyabouebsa@gmail.com';

    final resultat = await AuthService().inscription(
      email: emailUnique,
      motDePasse: 'motdepasse123',
      nom: 'Eya Test',
      telephone: '12345678',
      role: 'passager',
    );

    setState(() {
      _isLoading = false;
      if (resultat == null) {
        _statusMessage = "✅ Inscription réussie pour $emailUnique !";
      } else {
        _statusMessage = "❌ Erreur inscription : $resultat";
      }
    });
  }

  Future<void> testerConnexionAuth() async {
    setState(() {
      _isLoading = true;
      _statusMessage = "Connexion en cours...";
    });

    final resultat = await AuthService().connexion(
      email: 'eyabouebsa@gmail.com',
      motDePasse: 'motdepasse123',
    );

    setState(() {
      _isLoading = false;
      if (resultat == null) {
        _statusMessage = "✅ Connexion réussie ! Bienvenue Eya.";
      } else {
        _statusMessage = "❌ Erreur connexion : $resultat";
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Test Auth Supabase'),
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
              else ...[
                ElevatedButton.icon(
                  onPressed: testerConnexion,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Tester la connexion à la BDD'),
                ),
                const SizedBox(height: 10),
                ElevatedButton.icon(
                  onPressed: testerInscription,
                  icon: const Icon(Icons.person_add),
                  label: const Text("Tester l'inscription"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                ),
                const SizedBox(height: 10),
                ElevatedButton.icon(
                  onPressed: testerConnexionAuth,
                  icon: const Icon(Icons.login),
                  label: const Text("Tester la connexion (Login)"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ==========================================
// NOUVELLE CLASSE POUR TESTER LES TRAJETS
// ==========================================
class TestTrajetPage extends StatefulWidget {
  const TestTrajetPage({super.key});

  @override
  State<TestTrajetPage> createState() => _TestTrajetPageState();
}

class _TestTrajetPageState extends State<TestTrajetPage> {
  final TrajetService _trajetService = TrajetService();
  String _message =
      "Prêt à publier un trajet de test (Connectez-vous d'abord avec Auth)";
  bool _isLoading = false;

  Future<void> publierTest() async {
    setState(() {
      _isLoading = true;
      _message = "Connexion puis publication en cours...";
    });

    // 1. On se connecte d'abord
    final authResultat = await AuthService().connexion(
      email: 'eyabouebsa@gmail.com',
      motDePasse: 'motdepasse123',
    );

    if (authResultat != null) {
      setState(() {
        _isLoading = false;
        _message = "❌ Échec de la connexion : $authResultat";
      });
      return;
    }

    // 2. On publie le trajet
    final resultat = await _trajetService.publierTrajet(
      depart: 'Tunis',
      arrivee: 'Sousse',
      dateHeure: DateTime.now().add(const Duration(days: 1)),
      placesTotales: 4,
      frais: 15.0,
    );

    setState(() {
      _isLoading = false;
      if (resultat == null) {
        _message = "✅ Trajet publié avec succès !";
      } else {
        _message = "❌ Erreur : $resultat";
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Test Trajets'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.directions_car, size: 80, color: Colors.orange),
              const SizedBox(height: 20),
              Text(
                _message,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 30),
              if (_isLoading)
                const CircularProgressIndicator()
              else
                ElevatedButton.icon(
                  onPressed: publierTest,
                  icon: const Icon(Icons.add_road),
                  label: const Text('Publier un trajet Tunis -> Sousse'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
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
