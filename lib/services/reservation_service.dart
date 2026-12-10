import 'package:supabase_flutter/supabase_flutter.dart';

class ReservationService {
  final SupabaseClient supabase = Supabase.instance.client;

  // ==========================================
  // 1. FAIRE UNE DEMANDE DE RÉSERVATION (Passager)
  // ==========================================
  Future<String?> demanderReservation({required String trajetId}) async {
    try {
      final user = supabase.auth.currentUser;
      if (user == null) return "Vous devez être connecté pour réserver.";

      // Vérifier si le passager n'a pas déjà une demande en cours pour ce trajet
      final existante = await supabase
          .from('reservations')
          .select()
          .eq('trajet_id', trajetId)
          .eq('passager_id', user.id)
          .inFilter('statut', ['en_attente', 'acceptee'])
          .maybeSingle();

      if (existante != null) {
        return "Vous avez déjà une demande en cours pour ce trajet.";
      }

      // Insérer la nouvelle demande
      await supabase.from('reservations').insert({
        'trajet_id': trajetId,
        'passager_id': user.id,
        'statut': 'en_attente', // Statut initial
      });

      return null; // Succès
    } catch (e) {
      return e.toString();
    }
  }

  // 2. ANNULER UNE DEMANDE (Passager) - Version complète
  Future<String?> annulerDemande(String reservationId) async {
    try {
      // A. On récupère la réservation pour savoir son statut et son trajet
      final reservation = await supabase
          .from('reservations')
          .select('statut, trajet_id')
          .eq('id', reservationId)
          .single();

      final statutActuel = reservation['statut'];
      final trajetId = reservation['trajet_id'];

      // B. On met à jour le statut de la réservation
      await supabase
          .from('reservations')
          .update({'statut': 'annulee'})
          .eq('id', reservationId);

      // C. Si la demande était déjà acceptée, on recrédite la place (E6)
      if (statutActuel == 'acceptee') {
        final trajet = await supabase
            .from('trajets')
            .select('places_restantes')
            .eq('id', trajetId)
            .single();

        final placesActuelles = trajet['places_restantes'] as int;

        await supabase
            .from('trajets')
            .update({'places_restantes': placesActuelles + 1})
            .eq('id', trajetId);
      }

      return null; // Succès
    } catch (e) {
      return e.toString();
    }
  }

  // ==========================================
  // 3. RÉCUPÉRER LES DEMANDES REÇUES (Conducteur)
  // ==========================================
  Future<List<Map<String, dynamic>>> getDemandesRecues(String trajetId) async {
    try {
      final data = await supabase
          .from('reservations')
          .select('*, utilisateurs(nom, telephone)')
          .eq('trajet_id', trajetId)
          .eq('statut', 'en_attente');
      return data;
    } catch (e) {
      print("Erreur demandes reçues : $e");
      return [];
    }
  }

  // ==========================================
  // 4. ACCEPTER UNE DEMANDE (Le décompte des places)
  // ==========================================
  Future<String?> accepterDemande({
    required String reservationId,
    required String trajetId,
  }) async {
    try {
      // A. On récupère d'abord le trajet pour voir combien il reste de places
      final trajet = await supabase
          .from('trajets')
          .select('places_restantes')
          .eq('id', trajetId)
          .single();

      final placesRestantes = trajet['places_restantes'] as int;

      // B. On vérifie qu'il reste bien des places
      if (placesRestantes <= 0) {
        return "Désolé, il n'y a plus de places disponibles pour ce trajet.";
      }

      // C. On accepte la demande (on change son statut)
      await supabase
          .from('reservations')
          .update({'statut': 'acceptee'})
          .eq('id', reservationId);

      // D. On décrémente le nombre de places restantes du trajet
      await supabase
          .from('trajets')
          .update({'places_restantes': placesRestantes - 1})
          .eq('id', trajetId);

      return null; // Succès
    } catch (e) {
      return e.toString();
    }
  }

  // ==========================================
  // 5. REFUSER UNE DEMANDE (Conducteur)
  // ==========================================
  Future<String?> refuserDemande(String reservationId) async {
    try {
      await supabase
          .from('reservations')
          .update({'statut': 'refusee'})
          .eq('id', reservationId);
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  // ==========================================
  // 6. RÉCUPÉRER MES RÉSERVATIONS (Passager)
  // ==========================================
  Future<List<Map<String, dynamic>>> getMesReservations() async {
    try {
      final user = supabase.auth.currentUser;
      if (user == null) return [];

      // On récupère les réservations du passager connecté, avec les infos du trajet
      final data = await supabase
          .from('reservations')
          .select('*, trajets(depart, arrivee, date_heure, conducteur_id)')
          .eq('passager_id', user.id)
          .order('created_at', ascending: false);

      return data;
    } catch (e) {
      print("Erreur mes réservations : $e");
      return [];
    }
  }

  // ==========================================
  // 7. MARQUER UN PASSAGER COMME EMBARQUÉ (Pour Rihem - Scan QR)
  // ==========================================
  Future<String?> marquerEmbarque(String reservationId) async {
    try {
      // On vérifie que la réservation existe et qu'elle est acceptée
      final reservation = await supabase
          .from('reservations')
          .select('statut')
          .eq('id', reservationId)
          .single();

      if (reservation['statut'] != 'acceptee') {
        return "Cette réservation n'est pas acceptée, impossible de scanner.";
      }

      // On passe le statut à "embarque"
      await supabase
          .from('reservations')
          .update({'statut': 'embarque'})
          .eq('id', reservationId);

      return null; // Succès
    } catch (e) {
      return e.toString();
    }
  }
}
