import 'package:flutter/material.dart';
import 'package:covoiturage_app/screens/auth_screen.dart';
import 'package:covoiturage_app/screens/home_screen.dart';
import 'package:covoiturage_app/screens/placeholder_screen.dart';
import 'package:covoiturage_app/screens/profile_screen.dart';
import 'package:covoiturage_app/screens/results_screen.dart';

/// The 12 screens of the CDC (section 5).
class Routes {
  static const home = '/home'; //          1  Accueil
  static const login = '/login'; //        2  Connexion / inscription
  static const results = '/results'; //    3  Résultats
  static const tripDetail = '/trip'; //    4  Détail du trajet
  static const ticket = '/ticket'; //      5  Billet QR
  static const scan = '/scan'; //          6  Scan conducteur
  static const publish = '/publish'; //    7  Publier un trajet
  static const myTrips = '/my-trips'; //   8  Mes trajets
  static const requests = '/requests'; //  9  Demandes reçues
  static const verification = '/verification'; // 10 Vérification conducteur
  static const review = '/review'; //      11 Évaluer / signaler
  static const profile = '/profile'; //    12 Profil
}

Route<dynamic> onGenerateRoute(RouteSettings settings) {
  Widget screen(String title, String owner) =>
      PlaceholderScreen(title: title, owner: owner);

  final Widget page = switch (settings.name) {
    // '/' is what Flutter web asks for at startup.
    Routes.login || '/' => const AuthScreen(),
    Routes.home => const HomeScreen(),
    Routes.results => const ResultsScreen(),
    Routes.profile => const ProfileScreen(),
    Routes.tripDetail => screen('Détail du trajet', 'Emna (UI) + Eya (demande)'),
    Routes.ticket => screen('Bcleaillet QR', 'Rihem'),
    Routes.scan => screen('Scan conducteur', 'Rihem'),
    Routes.publish => screen('Publier un trajet', 'Eya'),
    Routes.myTrips => screen('Mes trajets', 'Eya'),
    Routes.requests => screen('Demandes reçues', 'Eya'),
    Routes.verification =>
      screen('Vérification du conducteur', 'Emna (UI) + Eya (stockage)'),
    Routes.review => screen('Évaluer / signaler', 'Rihem'),
    _ => screen('Introuvable', '-'),
  };

  return MaterialPageRoute(builder: (_) => page, settings: settings);
}
