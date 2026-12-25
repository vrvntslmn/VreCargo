import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/settings_provider.dart';

class HomeShell extends StatelessWidget {
  const HomeShell({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final auth = context.watch<AuthProvider>();
    if (auth.role == "user") return child;
    return Scaffold(
      appBar: AppBar(
        title: const Text('VreCargo'),
        actions: [
          IconButton(
            tooltip: 'Горим солих',
            icon: Icon(settings.isDark ? Icons.light_mode : Icons.dark_mode),
            onPressed: () => settings.setDarkMode(!settings.isDark),
          ),
          if (auth.role != null)
            IconButton(
              tooltip: 'Гарах',
              onPressed: auth.logout,
              icon: const Icon(Icons.logout),
            ),
        ],
      ),
      body: child,
    );
  }
}
