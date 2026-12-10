import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:covoiturage_app/app/routes.dart';
import 'package:covoiturage_app/models/app_user.dart';
import 'package:covoiturage_app/providers/session_provider.dart';
import 'package:covoiturage_app/theme/app_theme.dart';

/// CDC screen 12: account info and logout.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  String _statusLabel(VerificationStatus s) => switch (s) {
        VerificationStatus.verifie => 'Vérifié',
        VerificationStatus.enAttente => 'En attente de validation',
        VerificationStatus.nonVerifie => 'Non vérifié',
      };

  Color _statusColor(VerificationStatus s) => switch (s) {
        VerificationStatus.verifie => AppColors.success,
        VerificationStatus.enAttente => AppColors.warning,
        VerificationStatus.nonVerifie => AppColors.muted,
      };

  Future<void> _logout(BuildContext context) async {
    final session = context.read<SessionProvider>();
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Se déconnecter ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Déconnexion'),
          ),
        ],
      ),
    );
    if (confirm != true) return;

    await session.signOut();
    if (!context.mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, Routes.login, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<SessionProvider>().user;
    final text = Theme.of(context).textTheme;

    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Profil')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(Gap.l),
            child: ElevatedButton(
              onPressed: () => Navigator.pushNamedAndRemoveUntil(
                  context, Routes.login, (_) => false),
              child: const Text('Se connecter'),
            ),
          ),
        ),
      );
    }

    final needsVerification = user.role == UserRole.conducteur &&
        user.statutVerification != VerificationStatus.verifie;

    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: ListView(
        padding: const EdgeInsets.all(Gap.m),
        children: [
          Column(
            children: [
              CircleAvatar(
                radius: 40,
                backgroundColor: AppColors.blue,
                child: Text(
                  user.nom.isEmpty ? '?' : user.nom[0].toUpperCase(),
                  style: const TextStyle(fontSize: 28, color: Colors.white),
                ),
              ),
              const SizedBox(height: Gap.m),
              Text(user.nom, style: text.titleMedium),
              const SizedBox(height: Gap.xs),
              Text(user.email, style: text.bodySmall),
            ],
          ),
          const SizedBox(height: Gap.xl),
          Container(
            padding: const EdgeInsets.all(Gap.l),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: AppColors.blue.withValues(alpha: 0.08),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              children: [
                _InfoRow(label: 'Téléphone', value: user.telephone ?? '-'),
                const Divider(height: Gap.l),
                _InfoRow(
                  label: 'Rôle',
                  value: user.role == UserRole.conducteur
                      ? 'Conducteur'
                      : 'Passager',
                ),
                if (user.role == UserRole.conducteur) ...[
                  const Divider(height: Gap.l),
                  _InfoRow(
                    label: 'Vérification',
                    value: _statusLabel(user.statutVerification),
                    valueColor: _statusColor(user.statutVerification),
                  ),
                ],
              ],
            ),
          ),
          if (needsVerification) ...[
            const SizedBox(height: Gap.l),
            ElevatedButton(
              onPressed: () =>
                  Navigator.pushNamed(context, Routes.verification),
              child: const Text('Vérifier mon profil'),
            ),
          ],
          const SizedBox(height: Gap.l),
          OutlinedButton(
            onPressed: () => _logout(context),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
              foregroundColor: AppColors.terracotta,
            ),
            child: const Text('Déconnexion'),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value, this.valueColor});

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Row(
      children: [
        Text(label, style: text.bodySmall),
        const Spacer(),
        Text(
          value,
          style: text.bodyMedium?.copyWith(
            color: valueColor ?? AppColors.ink,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
