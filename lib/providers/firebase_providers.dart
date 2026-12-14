import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/firebase_service.dart';
import '../services/local_storage_service.dart';
import '../services/seed_service.dart';
import 'cafe_providers.dart';

final firebaseServiceProvider = Provider<FirebaseService>((ref) {
  final cafeId = ref.watch(activeCafeIdProvider);
  return FirebaseService(cafeId: cafeId);
});

final seedServiceProvider = Provider<SeedService>((ref) {
  return SeedService();
});

final localStorageServiceProvider = Provider<LocalStorageService>((ref) {
  throw UnimplementedError('localStorageServiceProvider must be overridden in main()');
});
