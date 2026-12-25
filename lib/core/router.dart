import '../screens/admin_screen.dart';
import '../providers/admin_provider.dart';

import 'package:provider/provider.dart';

import '../providers/cargo_provider.dart';
import '../screens/cargos_screen.dart';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../providers/auth_provider.dart';
import '../screens/auth_screen.dart';
import '../screens/home_shell.dart';

String? redirectFor(String? role, String path) {
  final home = switch (role) {
    'admin' => '/admin',
    'user' => '/user',
    _ => '/login',
  };
  return path == home ? null : home;
}

GoRouter createRouter(AuthProvider auth) => GoRouter(
  initialLocation: '/login',
  refreshListenable: auth,
  redirect: (context, state) => redirectFor(auth.role, state.uri.path),
  routes: [
    ShellRoute(
      builder: (_, _, child) => HomeShell(child: child),
      routes: [
        GoRoute(path: '/login', builder: (_, _) => const AuthScreen()),
        GoRoute(
          path: '/user',
          builder: (context, _) => ChangeNotifierProvider(
            key: ValueKey(auth.uid),
            create: (context) => CargoProvider(
              context.read(),
              context.read(),
              auth.uid,
              auth.name,
              auth.phone,
            )..load(),
            child: const CargosScreen(),
          ),
        ),
        GoRoute(
          path: '/admin',
          builder: (_, _) => ChangeNotifierProvider(
            create: (context) =>
                AdminProvider(context.read(), context.read())..load(),
            child: const AdminScreen(),
          ),
        ),
      ],
    ),
  ],
);
