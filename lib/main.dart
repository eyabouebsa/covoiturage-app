import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'services/auth_service.dart';
import 'services/trajet_service.dart';
import 'services/reservation_service.dart';
import 'login_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialisation de Supabase avec VOS clés
  await Supabase.initialize(
    url: 'https://pkccgbiqoomvjxompfto.supabase.co',
    anonKey: 'sb_publishable_Yt1gx1k3CCxKo6qldJgS1Q_FuYNlAjG',
  );

  // On utilise le ProviderScope (pour Emna)
  runApp(const ProviderScope(child: MyApp()));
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
      home: const LoginPage(),
      routes: {'/home': (context) => const TestTrajetPage()},
    );
  }
}

// ==========================================
// ÉCRAN DE TEST (Votre travail Eya)
// ==========================================
class TestTrajetPage extends StatefulWidget {
  const TestTrajetPage({super.key});

  @override
  State<TestTrajetPage> createState() => _TestTrajetPageState();
}

class _TestTrajetPageState extends State<TestTrajetPage> {
  final TrajetService _trajetService = TrajetService();
  final AuthService _authService = AuthService();
  final ReservationService _reservationService = ReservationService();

  List<Map<String, dynamic>> _mesReservations = [];
  List<Map<String, dynamic>> _trajets = [];
  String _message = "Chargement des trajets...";
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _chargerTrajets();
  }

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

  Future<void> publierTest() async {
    setState(() {
      _isLoading = true;
      _message = "Publication en cours...";
    });

    final resultat = await _trajetService.publierTrajet(
      depart: 'Tunis',
      arrivee: 'Sousse',
      dateHeure: DateTime.now().add(const Duration(days: 1)),
      placesTotales: 4,
      frais: 15.0,
    );

    if (resultat == null) {
      await _chargerTrajets();
    } else {
      setState(() {
        _isLoading = false;
        _message = "❌ Erreur publication : $resultat";
      });
    }
  }

  Future<void> demanderPlace(String trajetId) async {
    final resultat = await _reservationService.demanderReservation(
      trajetId: trajetId,
    );

    if (resultat == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Demande envoyée avec succès !'),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('❌ $resultat'), backgroundColor: Colors.red),
      );
    }
  }

  Future<void> voirDemandes() async {
    if (_trajets.isEmpty) return;
    final trajetId = _trajets[0]['id'];

    final demandes = await _reservationService.getDemandesRecues(trajetId);

    if (demandes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Aucune demande en attente pour ce trajet.'),
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Demandes reçues'),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: demandes.length,
              itemBuilder: (context, index) {
                final demande = demandes[index];
                final passager = demande['utilisateurs'];
                return ListTile(
                  title: Text(passager?['nom'] ?? 'Inconnu'),
                  subtitle: Text(passager?['telephone'] ?? ''),
                  trailing: ElevatedButton(
                    child: const Text('Accepter'),
                    onPressed: () async {
                      final resultat = await _reservationService
                          .accepterDemande(
                            reservationId: demande['id'],
                            trajetId: trajetId,
                          );
                      Navigator.pop(context);
                      if (resultat == null) {
                        _chargerTrajets();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('✅ Demande acceptée !'),
                            backgroundColor: Colors.green,
                          ),
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('❌ $resultat'),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    },
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  Future<void> chargerMesReservations() async {
    final reservations = await _reservationService.getMesReservations();
    setState(() {
      _mesReservations = reservations;
    });

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Mes réservations'),
          content: SizedBox(
            width: double.maxFinite,
            child: _mesReservations.isEmpty
                ? const Text("Aucune réservation pour le moment.")
                : ListView.builder(
                    shrinkWrap: true,
                    itemCount: _mesReservations.length,
                    itemBuilder: (context, index) {
                      final res = _mesReservations[index];
                      final trajet = res['trajets'];
                      return ListTile(
                        title: Text(
                          "${trajet['depart']} ➔ ${trajet['arrivee']}",
                        ),
                        subtitle: Text("Statut : ${res['statut']}"),
                        leading: Icon(
                          res['statut'] == 'acceptee'
                              ? Icons.check_circle
                              : res['statut'] == 'en_attente'
                              ? Icons.access_time
                              : Icons.cancel,
                          color: res['statut'] == 'acceptee'
                              ? Colors.green
                              : res['statut'] == 'en_attente'
                              ? Colors.orange
                              : Colors.red,
                        ),
                        trailing:
                            (res['statut'] == 'en_attente' ||
                                res['statut'] == 'acceptee')
                            ? TextButton(
                                onPressed: () async {
                                  final resultat = await _reservationService
                                      .annulerDemande(res['id']);
                                  Navigator.pop(context);
                                  if (resultat == null) {
                                    _chargerTrajets();
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('✅ Réservation annulée.'),
                                        backgroundColor: Colors.green,
                                      ),
                                    );
                                  } else {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text('❌ $resultat'),
                                        backgroundColor: Colors.red,
                                      ),
                                    );
                                  }
                                },
                                child: const Text(
                                  'Annuler',
                                  style: TextStyle(color: Colors.red),
                                ),
                              )
                            : null,
                      );
                    },
                  ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Fermer'),
            ),
          ],
        );
      },
    );
  }

  Future<void> afficherProfil() async {
    final userData = await _authService.getUtilisateurActuel();

    if (userData == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Aucun utilisateur connecté.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Mon Profil'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Nom : ${userData['nom']}"),
              Text("Email : ${userData['email']}"),
              Text("Téléphone : ${userData['telephone'] ?? 'Non renseigné'}"),
              Text("Rôle : ${userData['role']}"),
              Text("Statut : ${userData['statut_verification']}"),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Fermer'),
            ),
            TextButton(
              onPressed: () async {
                await _authService.deconnexion();
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('✅ Déconnecté.'),
                    backgroundColor: Colors.green,
                  ),
                );
              },
              child: const Text(
                'Se déconnecter',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Covoiturage'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _chargerTrajets,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Text(_message, style: const TextStyle(fontSize: 16)),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  alignment: WrapAlignment.center,
                  children: [
                    ElevatedButton.icon(
                      onPressed: _isLoading ? null : publierTest,
                      icon: const Icon(Icons.add),
                      label: const Text('Publier un trajet'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        foregroundColor: Colors.white,
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: _isLoading ? null : voirDemandes,
                      icon: const Icon(Icons.list),
                      label: const Text('Voir les demandes'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.purple,
                        foregroundColor: Colors.white,
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: _isLoading ? null : chargerMesReservations,
                      icon: const Icon(Icons.confirmation_number),
                      label: const Text('Mes réservations'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.teal,
                        foregroundColor: Colors.white,
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: _isLoading ? null : afficherProfil,
                      icon: const Icon(Icons.person),
                      label: const Text('Mon Profil'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.indigo,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Divider(),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _trajets.isEmpty
                ? const Center(child: Text("Aucun trajet pour le moment."))
                : ListView.builder(
                    itemCount: _trajets.length,
                    itemBuilder: (context, index) {
                      final trajet = _trajets[index];
                      final conducteur = trajet['utilisateurs'];
                      final nomConducteur = conducteur != null
                          ? conducteur['nom']
                          : 'Inconnu';
                      final estVerifie =
                          conducteur != null &&
                          conducteur['statut_verification'] == 'verifie';

                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Column(
                            children: [
                              ListTile(
                                leading: const Icon(
                                  Icons.directions_car,
                                  color: Colors.blue,
                                  size: 40,
                                ),
                                title: Text(
                                  "${trajet['depart']} ➔ ${trajet['arrivee']}",
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "Date : ${trajet['date_heure'].toString().substring(0, 10)}",
                                    ),
                                    Text(
                                      "Conducteur : $nomConducteur ${estVerifie ? '✅' : ''}",
                                    ),
                                  ],
                                ),
                                trailing: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      "${trajet['places_restantes']} places",
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.green,
                                      ),
                                    ),
                                    Text("${trajet['frais']} DT"),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 8),
                              ElevatedButton.icon(
                                onPressed: () => demanderPlace(trajet['id']),
                                icon: const Icon(Icons.check),
                                label: const Text('Demander une place'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.blue,
                                  foregroundColor: Colors.white,
                                ),
                              ),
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