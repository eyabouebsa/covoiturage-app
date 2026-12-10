import 'package:covoiturage_app/models/app_user.dart';

/// Contract between the login/signup screens and the auth backend.
/// Eya implements this with Supabase Auth; until then FakeAuthRepository
/// is used. Screens never call Supabase directly.
abstract class AuthRepository {
  Future<AppUser> signIn({required String email, required String password});

  Future<AppUser> signUp({
    required String nom,
    required String email,
    required String telephone,
    required String password,
    required UserRole role,
  });

  Future<void> signOut();
}
