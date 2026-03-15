import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../providers/auth_provider.dart';
import '../screens/auth/auth_screen.dart';
import '../screens/calendar/calendar_screen.dart';
import '../screens/dashboard/dashboard_screen.dart';
import '../screens/goals/goals_screen.dart';
import '../screens/import/import_screen.dart';
import '../screens/manual_trade/manual_trade_screen.dart';
import '../screens/onboarding/onboarding_screen.dart';
import '../screens/reports/reports_screen.dart';
import '../screens/risk_calculator/risk_calculator_screen.dart';
import '../screens/settings/settings_screen.dart';
import '../screens/splash/splash_screen.dart';
import '../screens/symbols/symbols_screen.dart';
import '../screens/trade_detail/trade_detail_screen.dart';
import '../screens/trade_history/trade_history_screen.dart';
import '../widgets/app_shell.dart';

part 'router.g.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

@riverpod
GoRouter router(Ref ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/',
    redirect: (context, state) {
      final user = authState.valueOrNull;
      final isAuth = user != null;
      final isSplash = state.matchedLocation == '/';
      final isAuthRoute = state.matchedLocation == '/auth';
      final isOnboarding = state.matchedLocation == '/onboarding';

      if (authState.isLoading) return '/';

      if (!isAuth && !isSplash && !isAuthRoute && !isOnboarding) {
        return '/auth';
      }

      if (isAuth && (isSplash || isAuthRoute || isOnboarding)) {
        return '/dashboard';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/auth',
        builder: (context, state) => const AuthScreen(),
      ),
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) {
          final location = state.matchedLocation;
          int index = 0;
          if (location.startsWith('/trades')) {
            index = 1;
          } else if (location == '/calendar') {
            index = 2;
          } else if (location == '/reports') {
            index = 3;
          } else if (location == '/settings') {
            index = 4;
          }
          
          return AppShell(selectedIndex: index, child: child);
        },
        routes: [
          GoRoute(
            path: '/dashboard',
            builder: (context, state) => const DashboardScreen(),
          ),
          GoRoute(
            path: '/trades',
            builder: (context, state) => const TradeHistoryScreen(),
            routes: [
              GoRoute(
                path: 'new',
                parentNavigatorKey: _rootNavigatorKey,
                builder: (context, state) => const ManualTradeScreen(),
              ),
              GoRoute(
                path: ':id',
                parentNavigatorKey: _rootNavigatorKey,
                builder: (context, state) => TradeDetailScreen(
                  tradeId: state.pathParameters['id']!,
                ),
              ),
            ],
          ),
          GoRoute(
            path: '/calendar',
            builder: (context, state) => const CalendarScreen(),
          ),
          GoRoute(
            path: '/reports',
            builder: (context, state) => const ReportsScreen(),
          ),
          GoRoute(
            path: '/settings',
            builder: (context, state) => const SettingsScreen(),
          ),
        ],
      ),
      GoRoute(
        path: '/import',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const ImportScreen(),
      ),
      GoRoute(
        path: '/symbols',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const SymbolsScreen(),
      ),
      GoRoute(
        path: '/calculator',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const RiskCalculatorScreen(),
      ),
      GoRoute(
        path: '/goals',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const GoalsScreen(),
      ),
    ],
  );
}
