/// Mirrors table `utilisateurs`. No extra fields.
enum UserRole { conducteur, passager }

enum VerificationStatus { nonVerifie, enAttente, verifie }

class AppUser {
  final String id;
  final String nom;
  final String email;
  final String? telephone;
  final UserRole role;
  final VerificationStatus statutVerification;

  const AppUser({
    required this.id,
    required this.nom,
    required this.email,
    this.telephone,
    required this.role,
    required this.statutVerification,
  });

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: json['id'].toString(),
      nom: json['nom'] as String,
      email: json['email'] as String,
      telephone: json['telephone'] as String?,
      role: json['role'] == 'conducteur'
          ? UserRole.conducteur
          : UserRole.passager,
      statutVerification: _parseStatus(json['statut_verification'] as String),
    );
  }

  static VerificationStatus _parseStatus(String value) {
    switch (value) {
      case 'verifie':
        return VerificationStatus.verifie;
      case 'en_attente':
        return VerificationStatus.enAttente;
      default:
        return VerificationStatus.nonVerifie;
    }
  }

  bool get isVerified => statutVerification == VerificationStatus.verifie;
}
