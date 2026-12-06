import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/auth/data/auth_repository.dart';
import '../features/auth/presentation/sign_in_screen.dart';
import '../features/expenses/presentation/add_expense_screen.dart';
import '../features/household/presentation/home_screen.dart';

abstract final class Routes {
  static const signIn = '/sign-in';
  static const home = '/';
  static const addExpense = '/expenses/new';
}

final routerProvider = Provider<GoRouter>((ref) {
  final auth = ref.watch(authRepositoryProvider);
  final refresh = _StreamListenable(auth.authStateChanges());
  ref.onDispose(refresh.dispose);

  return GoRouter(
    initialLocation: Routes.home,
    refreshListenable: refresh,
    redirect: (context, state) {
      final signedIn = auth.currentUser != null;
      final onSignIn = state.matchedLocation == Routes.signIn;
      if (!signedIn) return onSignIn ? null : Routes.signIn;
      if (onSignIn) return Routes.home;
      return null;
    },
    routes: [
      GoRoute(
        path: Routes.signIn,
        builder: (context, state) => const SignInScreen(),
      ),
      GoRoute(
        path: Routes.home,
        builder: (context, state) => const HomeScreen(),
        routes: [
          GoRoute(
            path: 'expenses/new',
            builder: (context, state) => const AddExpenseScreen(),
          ),
        ],
      ),
    ],
  );
});

/// Bridges a stream to a [Listenable] so go_router re-runs `redirect`.
class _StreamListenable extends ChangeNotifier {
  _StreamListenable(Stream<Object?> stream) {
    _sub = stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<Object?> _sub;

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}
