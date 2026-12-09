import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'services/auth_service.dart';
import 'services/trajet_service.dart'; 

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
      home: const TestTrajetPage(), // L'écran de test
    );
  }
}

// ==========================================
// ÉCRAN DE TEST : RECHERCHE ET PUBLICATION
// ==========================================
class TestTrajetPage extends StatefulWidget {
  const TestTrajetPage({super.key});

  @override
  State<TestTrajetPage> createState() => _TestTrajetPageState();
}

class _TestTrajetPageState extends State<TestTrajetPage> {
  final TrajetService _trajetService = TrajetService();
  final AuthService _authService = AuthService();
  
  List<Map<String, dynamic>> _trajets = [];
  String _message = "Chargement des trajets...";
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _chargerTrajets();
  }

  // 1. Charger la liste des trajets depuis Supabase
  Future<void> _chargerTrajets() async {
    setState(() {
      _isLoading = true;
    });

    final trajets = await _trajetService.rechercherTrajets();
    
    setState(() {
      _trajets = trajets;
      _isLoading = false;
      _message = _trajets.isEmpty 
          ? "Aucun trajet trouvé. Publiez-en un !" 
          : "${_trajets.length} trajet(s) disponible(s)";
    });
  }

  // 2. Fonction pour publier et rafraîchir la liste
  Future<void> publierTest() async {
    setState(() {
      _isLoading = true;
      _message = "Connexion puis publication...";
    });

    // Se connecter
    await _authService.connexion(
      email: 'eyabouebsa@gmail.com',
      motDePasse: 'motdepasse123',
    );

    // Publier un trajet
    final resultat = await _trajetService.publierTrajet(
      depart: 'Tunis',
      arrivee: 'Sousse',
      dateHeure: DateTime.now().add(const Duration(days: 1)),
      placesTotales: 4,
      frais: 15.0,
    );

    if (resultat == null) {
      // Si réussi, on recharge la liste
      await _chargerTrajets();
    } else {
      setState(() {
        _isLoading = false;
        _message = "❌ Erreur publication : $resultat";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Covoiturage - Recherche'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _chargerTrajets,
          )
        ],
      ),
      body: Column(
        children: [
          // Zone de message et bouton publier
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Text(_message, style: const TextStyle(fontSize: 16)),
                const SizedBox(height: 10),
                ElevatedButton.icon(
                  onPressed: _isLoading ? null : publierTest,
                  icon: const Icon(Icons.add),
                  label: const Text('Publier un trajet (Tunis -> Sousse)'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          const Divider(),
          
          // Liste des trajets
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _trajets.isEmpty
                    ? const Center(child: Text("Aucun trajet pour le moment."))
                    : ListView.builder(
                        itemCount: _trajets.length,
                        itemBuilder: (context, index) {
                          final trajet = _trajets[index];
                          // On récupère le nom du conducteur grâce à la jointure dans trajet_service
                          final conducteur = trajet['utilisateurs'];
                          final nomConducteur = conducteur != null ? conducteur['nom'] : 'Inconnu';
                          final estVerifie = conducteur != null && conducteur['statut_verification'] == 'verifie';

                          return Card(
                            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            child: ListTile(
                              leading: const Icon(Icons.directions_car, color: Colors.blue, size: 40),
                              title: Text("${trajet['depart']} ➔ ${trajet['arrivee']}"),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text("Date : ${trajet['date_heure'].toString().substring(0, 10)}"),
                                  Text("Conducteur : $nomConducteur ${estVerifie ? '✅' : ''}"),
                                ],
                              ),
                              trailing: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text("${trajet['places_restantes']} places", style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
                                  Text("${trajet['frais']} DT"),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}