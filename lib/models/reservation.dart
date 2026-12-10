/// Mirrors table `reservations`. No extra fields.
enum ReservationStatus { enAttente, acceptee, refusee, annulee, embarque }

class Reservation {
  final String id;
  final String trajetId;
  final String passagerId;
  final ReservationStatus statut;
  final String? codeQr;

  const Reservation({
    required this.id,
    required this.trajetId,
    required this.passagerId,
    required this.statut,
    this.codeQr,
  });

  factory Reservation.fromJson(Map<String, dynamic> json) {
    return Reservation(
      id: json['id'].toString(),
      trajetId: json['trajet_id'].toString(),
      passagerId: json['passager_id'].toString(),
      statut: _parseStatus(json['statut'] as String),
      codeQr: json['code_qr'] as String?,
    );
  }

  static ReservationStatus _parseStatus(String value) {
    switch (value) {
      case 'acceptee':
        return ReservationStatus.acceptee;
      case 'refusee':
        return ReservationStatus.refusee;
      case 'annulee':
        return ReservationStatus.annulee;
      case 'embarque':
        return ReservationStatus.embarque;
      default:
        return ReservationStatus.enAttente;
    }
  }
}
