import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  // On récupère l'instance de Supabase
  final SupabaseClient supabase = Supabase.instance.client;

  // 1. INSCRIPTION
  Future<String?> inscription({
    required String email,
    required String motDePasse,
    required String nom,
    required String telephone,
    required String role, // 'conducteur' ou 'passager'
  }) async {
    try {
      // Étape A : Créer le compte dans Supabase Auth
      final AuthResponse res = await supabase.auth.signUp(
        email: email,
        password: motDePasse,
      );

      // Si l'utilisateur a bien été créé
      if (res.user != null) {
        // Étape B : Ajouter ses infos dans notre table 'utilisateurs'
        await supabase.from('utilisateurs').insert({
          'id': res.user!.id, // On lie l'ID de Auth à notre table
          'nom': nom,
          'email': email,
          'telephone': telephone,
          'role': role,
          'statut_verification': 'non_verifie', // Par défaut
        });
      }
      return null; // null = pas d'erreur
    } catch (e) {
      return e.toString(); // Retourne l'erreur s'il y en a une
    }
  }

  // 2. CONNEXION
  Future<String?> connexion({
    required String email,
    required String motDePasse,
  }) async {
    try {
      await supabase.auth.signInWithPassword(
        email: email,
        password: motDePasse,
      );
      return null; // Connexion réussie
    } catch (e) {
      return e.toString();
    }
  }


  // 4. VÉRIFIER SI L'UTILISATEUR EST CONNECTÉ
  bool get estConnecte => supabase.auth.currentUser != null;

  // 5. RÉCUPÉRER L'UTILISATEUR ACTUEL (pour savoir son rôle)
  Future<Map<String, dynamic>?> getUserActuel() async {
    final user = supabase.auth.currentUser;
    if (user == null) return null;

    final data = await supabase
        .from('utilisateurs')
        .select()
        .eq('id', user.id)
        .single();
    return data;
  }

  // 6. RÉCUPÉRER LES INFOS DE L'UTILISATEUR CONNECTÉ (Pour l'écran Profil)
  Future<Map<String, dynamic>?> getUtilisateurActuel() async {
    try {
      final user = supabase.auth.currentUser;
      if (user == null) return null;

      final data = await supabase
          .from('utilisateurs')
          .select()
          .eq('id', user.id)
          .single();
      return data;
    } catch (e) {
      print("Erreur getUtilisateurActuel : $e");
      return null;
    }
  }

  // 7. DÉCONNEXION
  Future<String?> deconnexion() async {
    try {
      await supabase.auth.signOut();
      return null; // Succès
    } catch (e) {
      return e.toString();
    }
  }
}
