import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/router.dart';
import 'core/theme.dart';
import 'data/auth_repository.dart';
import 'data/database.dart';
import 'firebase_options.dart';
import 'providers/auth_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await openCargoDatabase();
  final prefs = await SharedPreferences.getInstance();
  final auth = AuthProvider(AuthRepository());
  await auth.restore();
  runApp(
    ChangeNotifierProvider.value(
      value: auth,
      child: CargoApp(prefs: prefs),
    ),
  );
}

class CargoApp extends StatefulWidget {
  const CargoApp({super.key, required this.prefs});
  final SharedPreferences prefs;
  @override
  State<CargoApp> createState() => _CargoAppState();
}

class _CargoAppState extends State<CargoApp> {
  late bool dark = widget.prefs.getBool('dark') ?? false;
  late final router = createRouter(context.read<AuthProvider>());
  @override
  void dispose() {
    router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'VreCargo',
      routerConfig: router,
      theme: appTheme(Brightness.light),
      darkTheme: appTheme(Brightness.dark),
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      builder: (context, child) => Scaffold(
        appBar: AppBar(
          title: const Text('VreCargo'),
          actions: [
            IconButton(
              tooltip: 'Горим солих',
              icon: Icon(dark ? Icons.light_mode : Icons.dark_mode),
              onPressed: () {
                setState(() => dark = !dark);
                widget.prefs.setBool('dark', dark);
              },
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
      ),
    );
  }
}
