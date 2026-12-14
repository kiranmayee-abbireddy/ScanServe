import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/firebase_service.dart';
import 'cafe_providers.dart';
import 'firebase_providers.dart';

final ownerAuthProvider = NotifierProvider<OwnerAuthNotifier, bool>(
  OwnerAuthNotifier.new,
);

class OwnerAuthNotifier extends Notifier<bool> {
  @override
  bool build() => ref.read(localStorageServiceProvider).loadOwnerLoggedIn();

  Future<bool> verifyPin(String cafeId, String enteredPin) async {
    final normalizedId = cafeId.trim().toLowerCase();
    await ref.read(activeCafeIdProvider.notifier).setCafeId(normalizedId);
    String expectedPin = '1234';
    try {
      final config = await FirebaseService(cafeId: normalizedId)
          .getCafeConfig()
          .timeout(const Duration(seconds: 5));
      expectedPin = config.ownerPin;
    } catch (_) {
      // Fallback to default demo PIN if Firestore is unreachable/permission-denied
    }
    if (enteredPin.trim() == expectedPin) {
      await setLoggedIn(true);
      return true;
    }
    return false;
  }

  Future<void> setLoggedIn(bool value) async {
    state = value;
    await ref.read(localStorageServiceProvider).saveOwnerLoggedIn(value);
  }

  Future<void> logout() async {
    await setLoggedIn(false);
  }
}
