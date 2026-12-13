import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../models/cart_item_model.dart';
import '../models/menu_item_model.dart';
import 'firebase_providers.dart';

final cartProvider = NotifierProvider<CartNotifier, List<CartItemModel>>(
  CartNotifier.new,
);

class CartNotifier extends Notifier<List<CartItemModel>> {
  static const _uuid = Uuid();

  @override
  List<CartItemModel> build() {
    return ref.read(localStorageServiceProvider).loadCart();
  }

  Future<void> _persist() async {
    await ref.read(localStorageServiceProvider).saveCart(state);
  }

  Future<void> addItem({
    required MenuItemModel menuItem,
    List<AddonOption> selectedAddons = const [],
    int quantity = 1,
    String specialInstructions = '',
  }) async {
    final sortedNewAddonIds = selectedAddons.map((e) => e.id).toList()..sort();

    final existingIndex = state.indexWhere((c) {
      if (c.menuItem.id != menuItem.id) return false;
      if (c.specialInstructions.trim() != specialInstructions.trim()) return false;
      final existingIds = c.selectedAddons.map((e) => e.id).toList()..sort();
      if (existingIds.length != sortedNewAddonIds.length) return false;
      for (int i = 0; i < existingIds.length; i++) {
        if (existingIds[i] != sortedNewAddonIds[i]) return false;
      }
      return true;
    });

    if (existingIndex != -1) {
      final updated = [...state];
      final existing = updated[existingIndex];
      updated[existingIndex] = existing.copyWith(
        quantity: existing.quantity + quantity,
      );
      state = updated;
    } else {
      state = [
        ...state,
        CartItemModel(
          cartItemId: _uuid.v4(),
          menuItem: menuItem,
          selectedAddons: selectedAddons,
          quantity: quantity,
          specialInstructions: specialInstructions,
        ),
      ];
    }
    await _persist();
  }

  Future<void> updateQuantity(String cartItemId, int newQuantity) async {
    if (newQuantity <= 0) {
      await removeItem(cartItemId);
      return;
    }
    state = [
      for (final item in state)
        if (item.cartItemId == cartItemId)
          item.copyWith(quantity: newQuantity)
        else
          item,
    ];
    await _persist();
  }

  Future<void> removeItem(String cartItemId) async {
    state = state.where((item) => item.cartItemId != cartItemId).toList();
    await _persist();
  }

  Future<void> clearCart() async {
    state = [];
    await ref.read(localStorageServiceProvider).clearCart();
  }
}

final cartItemCountProvider = Provider<int>((ref) {
  final cart = ref.watch(cartProvider);
  return cart.fold(0, (sum, item) => sum + item.quantity);
});

final cartSubtotalProvider = Provider<double>((ref) {
  final cart = ref.watch(cartProvider);
  return cart.fold(0.0, (sum, item) => sum + item.totalPrice);
});
