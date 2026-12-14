import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app.dart';
import 'providers/firebase_providers.dart';
import 'services/local_storage_service.dart';
import 'services/notification_service.dart';
import 'services/seed_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp();
    if (FirebaseAuth.instance.currentUser == null) {
      await FirebaseAuth.instance.signInAnonymously();
    }
    // Seed demo cafe data if Firestore is empty
    await SeedService().seedDemoDataIfEmpty();
  } catch (e) {
    debugPrint('Firebase initialization warning: $e');
  }

  final prefs = await SharedPreferences.getInstance();
  final localStorage = LocalStorageService(prefs);
  await NotificationService.init();

  runApp(
    ProviderScope(
      overrides: [
        localStorageServiceProvider.overrideWithValue(localStorage),
      ],
      child: const ScanServeApp(),
    ),
  );
}
