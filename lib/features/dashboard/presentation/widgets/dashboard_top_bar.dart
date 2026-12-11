import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../auth/domain/auth_session.dart';
import '../../../auth/presentation/auth_action_controller.dart';
import '../../../notifications/presentation/notification_providers.dart';
import '../../../profile/presentation/profile_providers.dart';

class DashboardTopBar extends ConsumerWidget {
  const DashboardTopBar({
    super.key,
    required this.session,
    required this.onSignOut,
  });

  final AuthSession? session;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileState = ref.watch(currentUserProfileProvider);
    final notificationsState = ref.watch(currentUserNotificationsProvider);
    final unreadCount =
        notificationsState.asData?.value.where((item) => !item.isRead).length ??
        0;
    final profileName = profileState.asData?.value?.name.trim();
    final identity = profileName != null && profileName.isNotEmpty
        ? profileName
        : session?.user.email ?? session?.user.phone;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_greeting(), style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                identity ?? 'Bienvenue sur Wassalni',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              if (profileState.hasError)
                Text(
                  _profileErrorMessage(profileState.error!),
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: AppColors.destructive),
                ),
            ],
          ),
        ),
        IconButton(
          tooltip: 'Notifications',
          onPressed: () {
            ref.invalidate(currentUserNotificationsProvider);
            context.push('/notifications');
          },
          icon: Badge(
            isLabelVisible: unreadCount > 0,
            label: Text('$unreadCount'),
            child: const Icon(Icons.notifications_none_rounded),
          ),
        ),
        PopupMenuButton<String>(
          tooltip: 'Compte',
          onSelected: (_) => onSignOut(),
          itemBuilder: (context) => const [
            PopupMenuItem(value: 'signOut', child: Text('Se déconnecter')),
          ],
          child: CircleAvatar(
            backgroundColor: AppColors.lilac,
            foregroundColor: AppColors.lilacForeground,
            child: Text(
              identity == null || identity.isEmpty
                  ? 'W'
                  : identity.characters.first.toUpperCase(),
              style: Theme.of(context).textTheme.labelLarge,
            ),
          ),
        ),
      ],
    );
  }

  static String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Sbah el khir 👋';
    if (hour < 18) return 'Aslema 👋';
    return 'Masa el khir 👋';
  }

  static String _profileErrorMessage(Object error) => error is AppException
      ? error.message
      : 'Impossible de charger le nom du profil.';
}

Future<void> signOutFromDashboard(BuildContext context, WidgetRef ref) async {
  final signedOut = await ref
      .read(authActionControllerProvider.notifier)
      .signOut();
  if (!context.mounted) return;
  if (signedOut) {
    context.go('/auth');
    return;
  }

  final message = ref.read(authActionControllerProvider).message;
  if (message case final value?) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(value)));
  } else {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Impossible de fermer la session. Réessayez.'),
      ),
    );
  }
}

String sessionErrorMessage(Object error) => error is AppException
    ? error.message
    : 'La session n’a pas pu être vérifiée.';
