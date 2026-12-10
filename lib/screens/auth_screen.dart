import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:covoiturage_app/app/routes.dart';
import 'package:covoiturage_app/models/app_user.dart';
import 'package:covoiturage_app/providers/session_provider.dart';
import 'package:covoiturage_app/theme/app_theme.dart';

/// CDC screen 2: connexion / inscription (email + password).
/// Backend calls go through SessionProvider -> AuthRepository.
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nom = TextEditingController();
  final _email = TextEditingController();
  final _telephone = TextEditingController();
  final _password = TextEditingController();

  bool _isLogin = true;
  bool _hidePassword = true;
  UserRole _role = UserRole.passager;

  @override
  void dispose() {
    _nom.dispose();
    _email.dispose();
    _telephone.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final session = context.read<SessionProvider>();
    final ok = _isLogin
        ? await session.signIn(_email.text.trim(), _password.text)
        : await session.signUp(
            nom: _nom.text.trim(),
            email: _email.text.trim(),
            telephone: _telephone.text.trim(),
            password: _password.text,
            role: _role,
          );

    if (!mounted) return;
    if (ok) {
      Navigator.pushReplacementNamed(context, Routes.home);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(session.errorMessage ?? 'Erreur inconnue')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final loading = context.select<SessionProvider, bool>((s) => s.isLoading);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(Gap.l),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Icon(Icons.directions_car_filled_rounded,
                        size: 48, color: AppColors.blue),
                    const SizedBox(height: Gap.m),
                    Text('Covoiturage', style: text.headlineMedium),
                    const SizedBox(height: Gap.s),
                    Text(
                      'Partagez vos trajets entre gouvernorats.',
                      style: text.bodySmall,
                    ),
                    const SizedBox(height: Gap.xl),
                    SegmentedButton<bool>(
                      segments: const [
                        ButtonSegment(value: true, label: Text('Connexion')),
                        ButtonSegment(value: false, label: Text('Inscription')),
                      ],
                      selected: {_isLogin},
                      onSelectionChanged: (s) =>
                          setState(() => _isLogin = s.first),
                    ),
                    const SizedBox(height: Gap.l),
                    if (!_isLogin) ...[
                      TextFormField(
                        controller: _nom,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(
                          labelText: 'Nom complet',
                          prefixIcon: Icon(Icons.person_outline),
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Le nom est obligatoire'
                            : null,
                      ),
                      const SizedBox(height: Gap.m),
                    ],
                    TextFormField(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        prefixIcon: Icon(Icons.mail_outline),
                      ),
                      validator: (v) {
                        final value = v?.trim() ?? '';
                        if (value.isEmpty) return "L'email est obligatoire";
                        if (!value.contains('@') || !value.contains('.')) {
                          return 'Email invalide';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: Gap.m),
                    if (!_isLogin) ...[
                      TextFormField(
                        controller: _telephone,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                          labelText: 'Téléphone (8 chiffres)',
                          prefixIcon: Icon(Icons.phone_outlined),
                        ),
                        validator: (v) {
                          final value = v?.trim() ?? '';
                          return RegExp(r'^\d{8}$').hasMatch(value)
                              ? null
                              : 'Entrez 8 chiffres';
                        },
                      ),
                      const SizedBox(height: Gap.m),
                    ],
                    TextFormField(
                      controller: _password,
                      obscureText: _hidePassword,
                      decoration: InputDecoration(
                        labelText: 'Mot de passe',
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          icon: Icon(_hidePassword
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined),
                          onPressed: () =>
                              setState(() => _hidePassword = !_hidePassword),
                        ),
                      ),
                      validator: (v) => (v == null || v.length < 6)
                          ? '6 caractères minimum'
                          : null,
                    ),
                    if (!_isLogin) ...[
                      const SizedBox(height: Gap.l),
                      Text('Je suis', style: text.bodySmall),
                      const SizedBox(height: Gap.s),
                      SegmentedButton<UserRole>(
                        segments: const [
                          ButtonSegment(
                            value: UserRole.passager,
                            label: Text('Passager'),
                            icon: Icon(Icons.airline_seat_recline_normal),
                          ),
                          ButtonSegment(
                            value: UserRole.conducteur,
                            label: Text('Conducteur'),
                            icon: Icon(Icons.directions_car_outlined),
                          ),
                        ],
                        selected: {_role},
                        onSelectionChanged: (s) =>
                            setState(() => _role = s.first),
                      ),
                    ],
                    const SizedBox(height: Gap.xl),
                    ElevatedButton(
                      onPressed: loading ? null : _submit,
                      child: loading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(_isLogin ? 'Se connecter' : 'Créer mon compte'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
