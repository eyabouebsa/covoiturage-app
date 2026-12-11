import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/auth_providers.dart';
import '../../features/auth/presentation/auth_screen.dart';
import '../../features/dashboard/presentation/dashboard_screen.dart';
import '../../features/notifications/presentation/notifications_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/trajets/presentation/mes_trajets_screen.dart';
import '../../features/trajets/presentation/publier_trajet_screen.dart';
import '../../features/trajets/presentation/search_screen.dart';
import '../widgets/app_error_state.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final authRefresh = _AuthRouterRefresh();
  ref.listen(authSessionProvider, (_, _) => authRefresh.refresh());

  final router = GoRouter(
    initialLocation: '/auth',
    refreshListenable: authRefresh,
    redirect: (context, state) {
      final location = state.uri.path;
      final isAuthLocation = location == '/auth';
      final sessionState = ref.read(authSessionProvider);

      if (sessionState.isLoading) {
        return isAuthLocation ? null : '/auth';
      }

      if (sessionState.hasError) {
        return isAuthLocation ? null : '/auth';
      }

      final isAuthenticated = sessionState.asData?.value != null;
      if (!isAuthenticated) return isAuthLocation ? null : '/auth';

      return isAuthLocation ? '/' : null;
    },
    routes: [
      GoRoute(path: '/', builder: (context, state) => const DashboardScreen()),
      GoRoute(path: '/auth', builder: (context, state) => const AuthScreen()),
      GoRoute(
        path: '/publier',
        builder: (context, state) => const PublierTrajetScreen(),
      ),
      GoRoute(
        path: '/search',
        builder: (context, state) => const SearchScreen(),
      ),
      GoRoute(
        path: '/mes-trajets',
        builder: (context, state) => MesTrajetsScreen(
          initialTab: state.uri.queryParameters['tab'] == 'passager' ? 1 : 0,
        ),
      ),
      GoRoute(
        path: '/profil',
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: '/notifications',
        builder: (context, state) => const NotificationsScreen(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: AppErrorState(
        title: 'Page unavailable',
        message:
            state.error?.toString() ??
            'The requested page could not be opened.',
        onRetry: () => context.go('/'),
      ),
    ),
  );

  ref.onDispose(() {
    router.dispose();
    authRefresh.dispose();
  });
  return router;
});

class _AuthRouterRefresh extends ChangeNotifier {
  void refresh() => notifyListeners();
}
