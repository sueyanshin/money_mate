import 'package:go_router/go_router.dart';
import 'package:money_mate/app.dart';
import 'package:money_mate/features/auth/pages/login_page.dart';
import 'package:money_mate/features/auth/pages/signup_page.dart';
import 'package:money_mate/features/category/pages/manage_categories_page.dart';
import 'package:money_mate/features/home/pages/home_page.dart';
import 'package:money_mate/features/profile/pages/profile_page.dart';
import 'package:money_mate/features/reports/pages/report_page.dart';
import 'package:money_mate/features/transactions/pages/add_transaction_page.dart';
import 'package:money_mate/features/transactions/pages/transactions_page.dart';
import 'package:money_mate/core/router/go_router_refresh_stream.dart';
import 'package:money_mate/main.dart';
import 'package:money_mate/models/transaction_model.dart';
import 'package:money_mate/services/auth_service.dart';

class AppRouter {
  static final AuthService _authService = sl<AuthService>();
  static final GoRouter router = GoRouter(
    initialLocation: "/home",
    refreshListenable: GoRouterRefreshStream(_authService.authStateChanges),
    redirect: (context, state) {
      final isLoggedIn = _authService.currentUser != null;
      final isAuthRoute =
          state.matchedLocation == "/login" ||
          state.matchedLocation == "/signup";

      // not logged in
      if (!isLoggedIn && !isAuthRoute) {
        return "/login";
      }

      // already logged in
      if (isLoggedIn && isAuthRoute) {
        return '/home';
      }

      return null;
    },
    routes: [
      GoRoute(path: '/login', builder: (context, state) => const LoginPage()),
      GoRoute(path: '/signup', builder: (context, state) => const SignupPage()),
      GoRoute(
        path: '/add-transaction',
        builder: (context, state) {
          final transaction = state.extra as TransactionModel?;
          return AddTransactionPage(transaction: transaction);
        },
      ),
      GoRoute(
        path: '/categories',
        builder: (context, state) => const ManageCategoriesPage(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return App(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/home', builder: (context, state) => HomePage()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/transactions',
                builder: (context, state) => TransactionsPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/reports',
                builder: (context, state) => ReportPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, state) => ProfilePage(),
              ),
            ],
          ),
          // StatefulShellBranch(
          //   routes: [
          //     GoRoute(
          //       path: '/categories',
          //       builder: (context, state) => const ManageCategoriesPage(),
          //     ),
          //   ],
          // ),
        ],
      ),
    ],
  );
}
