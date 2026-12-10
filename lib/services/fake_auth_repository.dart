import 'package:covoiturage_app/models/app_user.dart';
import 'package:covoiturage_app/services/auth_repository.dart';

/// MOCK ONLY. Accounts live in memory and disappear on restart.
/// Nothing here touches Supabase Auth.
///
/// Demo accounts (password 123456):
///   demo@covoiturage.tn        (passager)
///   conducteur@covoiturage.tn  (conducteur, non vérifié)
class FakeAuthRepository implements AuthRepository {
  final Map<String, _Account> _accounts = {
    'demo@covoiturage.tn': _Account(
      const AppUser(
        id: 'mock-1',
        nom: 'Passager Démo',
        email: 'demo@covoiturage.tn',
        telephone: '20123456',
        role: UserRole.passager,
        statutVerification: VerificationStatus.nonVerifie,
      ),
      '123456',
    ),
    'conducteur@covoiturage.tn': _Account(
      const AppUser(
        id: 'mock-2',
        nom: 'Conducteur Démo',
        email: 'conducteur@covoiturage.tn',
        telephone: '98765432',
        role: UserRole.conducteur,
        statutVerification: VerificationStatus.nonVerifie,
      ),
      '123456',
    ),
  };

  @override
  Future<AppUser> signIn(
      {required String email, required String password}) async {
    await Future.delayed(const Duration(milliseconds: 600));
    final account = _accounts[email.trim().toLowerCase()];
    if (account == null || account.password != password) {
      throw Exception('Email ou mot de passe incorrect');
    }
    return account.user;
  }

  @override
  Future<AppUser> signUp({
    required String nom,
    required String email,
    required String telephone,
    required String password,
    required UserRole role,
  }) async {
    await Future.delayed(const Duration(milliseconds: 600));
    final key = email.trim().toLowerCase();
    if (_accounts.containsKey(key)) {
      throw Exception('Un compte existe déjà avec cet email');
    }
    final user = AppUser(
      id: 'mock-${_accounts.length + 1}',
      nom: nom,
      email: key,
      telephone: telephone,
      role: role,
      statutVerification: VerificationStatus.nonVerifie,
    );
    _accounts[key] = _Account(user, password);
    return user;
  }

  @override
  Future<void> signOut() async {
    await Future.delayed(const Duration(milliseconds: 200));
  }
}

class _Account {
  final AppUser user;
  final String password;
  _Account(this.user, this.password);
}
