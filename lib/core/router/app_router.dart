import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/delivery_login_screen.dart';
import '../../features/auth/presentation/delivery_register_screen.dart';
import '../../features/auth/presentation/verification_status_screen.dart';
import '../../features/earnings/presentation/rider_earnings_screen.dart';
import '../../features/home/presentation/rider_home_screen.dart';
import '../../features/notifications/presentation/rider_notifications_screen.dart';
import '../../features/orders/presentation/active_delivery_screen.dart';
import '../../features/orders/presentation/rider_orders_screen.dart';
import '../../features/profile/presentation/delivery_profile_screen.dart';
import '../../features/shell/presentation/delivery_shell_screen.dart';
import '../../features/support/presentation/rider_support_screen.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');
final _homeNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'home');
final _ordersNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'orders');
final _earningsNavigatorKey =
    GlobalKey<NavigatorState>(debugLabel: 'earnings');
final _profileNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'profile');

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/login',
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const DeliveryLoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const DeliveryRegisterScreen(),
      ),
      GoRoute(
        path: '/verification-status',
        builder: (context, state) => const VerificationStatusScreen(),
      ),
      GoRoute(
        path: '/active-delivery',
        builder: (context, state) => ActiveDeliveryScreen(
          orderId: (state.extra as String?) ?? 'rd-300',
        ),
      ),
      GoRoute(
        path: '/notifications',
        builder: (context, state) => const RiderNotificationsScreen(),
      ),
      GoRoute(
        path: '/support',
        builder: (context, state) => const RiderSupportScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return DeliveryShellScreen(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            navigatorKey: _homeNavigatorKey,
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => const RiderHomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _ordersNavigatorKey,
            routes: [
              GoRoute(
                path: '/orders',
                builder: (context, state) => const RiderOrdersScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _earningsNavigatorKey,
            routes: [
              GoRoute(
                path: '/earnings',
                builder: (context, state) => const RiderEarningsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _profileNavigatorKey,
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, state) => const DeliveryProfileScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
