import 'package:supabase_flutter/supabase_flutter.dart';

class TrajetService {
  final SupabaseClient supabase = Supabase.instance.client;

  // ==========================================
  // 1. PUBLIER UN TRAJET (Conducteur)
  // ==========================================
  Future<String?> publierTrajet({
    required String depart,
    required String arrivee,
    required DateTime dateHeure,
    required int placesTotales,
    required double frais,
  }) async {
    try {
      final user = supabase.auth.currentUser;
      if (user == null)
        return "Vous devez être connecté pour publier un trajet.";

      await supabase.from('trajets').insert({
        'conducteur_id': user.id,
        'depart': depart,
        'arrivee': arrivee,
        'date_heure': dateHeure.toIso8601String(),
        'places_totales': placesTotales,
        'places_restantes':
            placesTotales, // Au début, toutes les places sont libres
        'frais': frais,
        'statut': 'actif',
      });

      return null; // null = succès
    } catch (e) {
      return e.toString();
    }
  }

  // ==========================================
  // 2. RECHERCHER DES TRAJETS (Passager)
  // ==========================================
  Future<List<Map<String, dynamic>>> rechercherTrajets({
    String? depart,
    String? arrivee,
  }) async {
    try {
      // ⚠️ LA JOINTURE EST ICI : on récupère aussi le nom et le statut du conducteur
      var query = supabase
          .from('trajets')
          .select('*, utilisateurs(nom, statut_verification)');

      // On ajoute les filtres si l'utilisateur a tapé un départ ou une arrivée
      if (depart != null && depart.isNotEmpty) {
        query = query.ilike('depart', '%$depart%');
      }
      if (arrivee != null && arrivee.isNotEmpty) {
        query = query.ilike('arrivee', '%$arrivee%');
      }

      // On récupère seulement les trajets actifs et futurs
      final data = await query
          .eq('statut', 'actif')
          .gte('date_heure', DateTime.now().toIso8601String())
          .order('date_heure', ascending: true);

      return data;
    } catch (e) {
      print("Erreur recherche trajets : $e");
      return [];
    }
  }

  // ==========================================
  // 3. RÉCUPÉRER LES DÉTAILS D'UN TRAJET
  // ==========================================
  Future<Map<String, dynamic>?> getDetailsTrajet(String trajetId) async {
    try {
      final data = await supabase
          .from('trajets')
          .select('*, utilisateurs(nom, email, telephone, statut_verification)')
          .eq('id', trajetId)
          .single();
      return data;
    } catch (e) {
      print("Erreur détails trajet : $e");
      return null;
    }
  }

  // ==========================================
  // 4. RÉCUPÉRER MES TRAJETS PUBLIÉS (Conducteur)
  // ==========================================
  Future<List<Map<String, dynamic>>> getMesTrajetsPublies() async {
    try {
      final user = supabase.auth.currentUser;
      if (user == null) return [];

      final data = await supabase
          .from('trajets')
          .select()
          .eq('conducteur_id', user.id)
          .order('date_heure', ascending: false);
      return data;
    } catch (e) {
      print("Erreur mes trajets : $e");
      return [];
    }
  }
}
