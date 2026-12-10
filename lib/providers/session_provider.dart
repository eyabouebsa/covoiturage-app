import 'package:flutter/foundation.dart';
import 'package:covoiturage_app/models/app_user.dart';
import 'package:covoiturage_app/services/auth_repository.dart';

/// Holds the current user and the loading/error state of login/signup.
/// Screens read it with context.watch / context.read.
class SessionProvider extends ChangeNotifier {
  SessionProvider(this._repository);

  final AuthRepository _repository;

  AppUser? user;
  bool isLoading = false;
  String? errorMessage;

  bool get isLoggedIn => user != null;

  Future<bool> signIn(String email, String password) =>
      _run(() => _repository.signIn(email: email, password: password));

  Future<bool> signUp({
    required String nom,
    required String email,
    required String telephone,
    required String password,
    required UserRole role,
  }) =>
      _run(() => _repository.signUp(
            nom: nom,
            email: email,
            telephone: telephone,
            password: password,
            role: role,
          ));

  Future<void> signOut() async {
    await _repository.signOut();
    user = null;
    notifyListeners();
  }

  /// Returns true on success; the error text is kept in errorMessage.
  Future<bool> _run(Future<AppUser> Function() action) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      user = await action();
      isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      errorMessage = e.toString().replaceFirst('Exception: ', '');
      isLoading = false;
      notifyListeners();
      return false;
    }
  }
}
