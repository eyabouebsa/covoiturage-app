/// Mirrors table `trajets`. No extra fields.
/// `statut` stays a String until Eya confirms the allowed values.
class Trip {
  final String id;
  final String conducteurId;
  final String depart;
  final String arrivee;
  final DateTime dateHeure;
  final int placesTotales;
  final int placesRestantes;
  final double frais;
  final String statut;

  const Trip({
    required this.id,
    required this.conducteurId,
    required this.depart,
    required this.arrivee,
    required this.dateHeure,
    required this.placesTotales,
    required this.placesRestantes,
    required this.frais,
    required this.statut,
  });

  factory Trip.fromJson(Map<String, dynamic> json) {
    return Trip(
      id: json['id'].toString(),
      conducteurId: json['conducteur_id'].toString(),
      depart: json['depart'] as String,
      arrivee: json['arrivee'] as String,
      dateHeure: DateTime.parse(json['date_heure'] as String).toLocal(),
      placesTotales: json['places_totales'] as int,
      placesRestantes: json['places_restantes'] as int,
      frais: (json['frais'] as num).toDouble(),
      statut: json['statut'] as String,
    );
  }

  bool get isFull => placesRestantes <= 0;
}
