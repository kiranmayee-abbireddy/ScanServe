import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/cafe_config.dart';
import '../models/category_model.dart';
import '../models/menu_item_model.dart';
import '../models/table_model.dart';
import 'cart_provider.dart';
import 'firebase_providers.dart';

final cafeConfigProvider = StreamProvider<CafeConfig>((ref) {
  return ref.watch(firebaseServiceProvider).watchCafeConfig();
});

final categoriesProvider = StreamProvider<List<CategoryModel>>((ref) {
  return ref.watch(firebaseServiceProvider).watchCategories();
});

final menuItemsProvider = StreamProvider<List<MenuItemModel>>((ref) {
  return ref.watch(firebaseServiceProvider).watchMenuItems();
});

final tablesProvider = StreamProvider<List<TableModel>>((ref) {
  return ref.watch(firebaseServiceProvider).watchTables();
});

final activeCafeIdProvider = NotifierProvider<ActiveCafeIdNotifier, String>(
  ActiveCafeIdNotifier.new,
);

class ActiveCafeIdNotifier extends Notifier<String> {
  @override
  String build() {
    return ref.read(localStorageServiceProvider).loadActiveCafeId();
  }

  Future<void> setCafeId(String cafeId) async {
    final cleaned = cafeId.trim().isEmpty ? 'maison_roast' : cafeId.trim();
    if (cleaned != state) {
      await ref.read(cartProvider.notifier).clearCart();
    }
    state = cleaned;
    await ref.read(localStorageServiceProvider).saveActiveCafeId(cleaned);
  }
}

final activeTableProvider = NotifierProvider<ActiveTableNotifier, int?>(
  ActiveTableNotifier.new,
);

class ActiveTableNotifier extends Notifier<int?> {
  @override
  int? build() {
    return ref.read(localStorageServiceProvider).loadActiveTable();
  }

  Future<void> setTable(int tableNumber) async {
    state = tableNumber;
    await ref.read(localStorageServiceProvider).saveActiveTable(tableNumber);
  }
}
