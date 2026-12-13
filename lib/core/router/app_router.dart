import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/delivery_login_screen.dart';
import '../../features/auth/presentation/delivery_register_screen.dart';
import '../../features/shell/presentation/delivery_shell_screen.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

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
        path: '/profile',
        builder: (context, state) => const DeliveryShellScreen(initialIndex: 3),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => const DeliveryShellScreen(initialIndex: 0),
      ),
    ],
  );
});
