import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'cafe_providers.dart';

final ownerAuthProvider = NotifierProvider<OwnerAuthNotifier, bool>(
  OwnerAuthNotifier.new,
);

class OwnerAuthNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  Future<bool> verifyPin(String enteredPin) async {
    final config = await ref.read(cafeConfigProvider.future);
    if (enteredPin.trim() == config.ownerPin) {
      state = true;
      return true;
    }
    return false;
  }

  void logout() {
    state = false;
  }
}
