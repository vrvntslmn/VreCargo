import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuth;
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'data/firebase/auth_repository.dart';
import 'data/local/app_database.dart';
import 'firebase_options.dart';
import 'providers/auth_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  final prefs = await SharedPreferences.getInstance();
  await openAppDatabase();
  final repository = AuthRepository(
    FirebaseAuth.instance,
    FirebaseFirestore.instance,
  );
  final auth = AuthProvider(repository);
  await auth.restore();
  runApp(CargoApp(prefs: prefs, auth: auth));
}
