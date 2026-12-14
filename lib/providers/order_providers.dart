import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/order_model.dart';
import 'cafe_providers.dart';
import 'firebase_providers.dart';

final ordersProvider = StreamProvider<List<OrderModel>>((ref) {
  return ref.watch(firebaseServiceProvider).watchOrders();
});

final activeOrderIdProvider =
    NotifierProvider<ActiveOrderIdNotifier, String?>(ActiveOrderIdNotifier.new);

class ActiveOrderIdNotifier extends Notifier<String?> {
  @override
  String? build() {
    return ref.read(localStorageServiceProvider).loadActiveOrderId();
  }

  Future<void> setOrderId(String? orderId) async {
    state = orderId;
    await ref.read(localStorageServiceProvider).saveActiveOrderId(orderId);
  }
}

final activeOrderProvider = StreamProvider<OrderModel?>((ref) {
  final orderId = ref.watch(activeOrderIdProvider);
  if (orderId == null || orderId.isEmpty) {
    return Stream.value(null);
  }
  return ref.watch(firebaseServiceProvider).watchOrder(orderId);
});

final tableOrdersProvider = StreamProvider<List<OrderModel>>((ref) {
  final tableNumber = ref.watch(activeTableProvider) ?? 5;
  final deviceId = ref.read(localStorageServiceProvider).getOrCreateDeviceId();
  return ref
      .watch(firebaseServiceProvider)
      .watchTableOrders(tableNumber, deviceId);
});
