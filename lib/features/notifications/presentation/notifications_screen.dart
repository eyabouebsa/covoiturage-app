import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_empty_state.dart';
import '../../../core/widgets/app_error_state.dart';
import '../../auth/presentation/auth_providers.dart';
import '../domain/app_notification.dart';
import 'notification_providers.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifications = ref.watch(currentUserNotificationsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: notifications.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => AppErrorState(
          title: 'Impossible de charger les notifications',
          message: error is AppException
              ? error.message
              : 'Une erreur inattendue est survenue.',
          onRetry: () => ref.invalidate(currentUserNotificationsProvider),
        ),
        data: (items) => items.isEmpty
            ? const AppEmptyState(
                title: 'Aucune notification',
                message: 'Les demandes et mises à jour apparaîtront ici.',
                icon: Icons.notifications_none_rounded,
              )
            : ListView.separated(
                padding: const EdgeInsets.all(AppSpacing.md),
                itemCount: items.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppSpacing.sm),
                itemBuilder: (context, index) => _NotificationCard(
                  notification: items[index],
                  onOpen: () => _open(context, ref, items[index]),
                ),
              ),
      ),
    );
  }

  Future<void> _open(
    BuildContext context,
    WidgetRef ref,
    AppNotification notification,
  ) async {
    if (!notification.isRead) {
      try {
        final session = await ref.read(authSessionProvider.future);
        if (session != null) {
          await ref
              .read(notificationRepositoryProvider)
              .markAsRead(
                authUserId: session.user.id,
                notificationId: notification.id,
              );
          ref.invalidate(currentUserNotificationsProvider);
        }
      } on AppException catch (error) {
        if (context.mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(error.message)));
        }
      }
    }

    if (context.mounted && notification.type == 'reservation_request') {
      context.go('/mes-trajets?tab=conducteur');
    }
  }
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({required this.notification, required this.onOpen});

  final AppNotification notification;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final secretCode = notification.payload['code_secret'];
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            onTap: onOpen,
            leading: Icon(
              notification.type == 'reservation_request'
                  ? Icons.event_seat_outlined
                  : Icons.notifications_active_outlined,
              color: notification.isRead
                  ? AppColors.mutedForeground
                  : AppColors.primary,
            ),
            title: Text(notification.title),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xs),
              child: Text(notification.message),
            ),
            trailing: notification.isRead
                ? null
                : const Icon(Icons.circle, size: 10, color: AppColors.primary),
          ),
          if (secretCode is String && secretCode.isNotEmpty) ...[
            const Divider(height: AppSpacing.lg),
            Text(
              'Code secret à présenter au conducteur',
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: AppSpacing.xs),
            SelectableText(
              secretCode,
              style: Theme.of(context).textTheme.headlineSmall
                  ?.copyWith(letterSpacing: 2, fontFeatures: const []),
            ),
          ],
          if (notification.type == 'reservation_request')
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: onOpen,
                child: const Text('Voir les demandes'),
              ),
            ),
        ],
      ),
    );
  }
}
