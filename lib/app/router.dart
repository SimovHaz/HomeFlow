import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/accounts/presentation/account_detail_screen.dart';
import '../features/accounts/presentation/accounts_screen.dart';
import '../features/auth/data/auth_repository.dart';
import '../features/auth/presentation/sign_in_screen.dart';
import '../features/household/data/household_repository.dart';
import '../features/household/presentation/onboarding_screen.dart';
import '../features/needs/presentation/needs_screen.dart';
import '../features/profiles/presentation/edit_profile_screen.dart';
import '../features/recurring/presentation/recurring_editor_screen.dart';
import '../features/recurring/presentation/recurring_screen.dart';
import '../features/reports/presentation/reports_screen.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../features/timeline/presentation/timeline_screen.dart';
import 'shell.dart';

abstract final class Routes {
  static const splash = '/splash';
  static const signIn = '/sign-in';
  static const onboarding = '/onboarding';
  static const timeline = '/';
  static const accounts = '/accounts';
  static const needs = '/needs';
  static const reports = '/reports';
  static const settings = '/settings';
  static String editProfile(String id) => '/settings/profiles/$id';
  static String account(String id) => '/accounts/$id';
  static const recurring = '/recurring';
  static const recurringNew = '/recurring/new';
  static String recurringEdit(String id) => '/recurring/$id';
}

/// Re-runs go_router's redirect whenever auth or household state changes.
class _RouterRefresh extends ChangeNotifier {
  _RouterRefresh(Ref ref) {
    ref.listen(authStateProvider, (_, _) => notifyListeners());
    ref.listen(currentHouseholdProvider, (_, _) => notifyListeners());
  }
}

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = _RouterRefresh(ref);
  ref.onDispose(refresh.dispose);

  return GoRouter(
    initialLocation: Routes.timeline,
    refreshListenable: refresh,
    redirect: (context, state) {
      final auth = ref.read(authStateProvider);
      final household = ref.read(currentHouseholdProvider);
      final loc = state.matchedLocation;

      String? go(String target) => loc == target ? null : target;

      if (auth.isLoading) return go(Routes.splash);
      if (auth.value == null) return go(Routes.signIn);
      if (household.isLoading && !household.hasValue) return go(Routes.splash);
      if (household.value == null) return go(Routes.onboarding);
      if (loc == Routes.splash ||
          loc == Routes.signIn ||
          loc == Routes.onboarding) {
        return Routes.timeline;
      }
      return null;
    },
    routes: [
      GoRoute(
        path: Routes.splash,
        builder: (_, _) =>
            const Scaffold(body: Center(child: CircularProgressIndicator())),
      ),
      GoRoute(path: Routes.signIn, builder: (_, _) => const SignInScreen()),
      GoRoute(
        path: Routes.onboarding,
        builder: (_, _) => const OnboardingScreen(),
      ),
      GoRoute(
        path: Routes.settings,
        builder: (_, _) => const SettingsScreen(),
        routes: [
          GoRoute(
            path: 'profiles/:id',
            builder: (_, state) =>
                EditProfileScreen(profileId: state.pathParameters['id']!),
          ),
        ],
      ),
      GoRoute(
        path: Routes.recurring,
        builder: (_, _) => const RecurringScreen(),
        routes: [
          GoRoute(
            path: 'new',
            builder: (_, _) => const RecurringEditorScreen(),
          ),
          GoRoute(
            path: ':id',
            builder: (_, state) =>
                RecurringEditorScreen(paymentId: state.pathParameters['id']),
          ),
        ],
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.timeline,
                builder: (_, _) => const TimelineScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.accounts,
                builder: (_, _) => const AccountsScreen(),
                routes: [
                  GoRoute(
                    path: ':id',
                    builder: (_, state) => AccountDetailScreen(
                      accountId: state.pathParameters['id']!,
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.needs,
                builder: (_, _) => const NeedsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.reports,
                builder: (_, _) => const ReportsScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
