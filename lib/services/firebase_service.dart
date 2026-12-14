import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../models/cafe_config.dart';
import '../models/cart_item_model.dart';
import '../models/category_model.dart';
import '../models/menu_item_model.dart';
import '../models/order_model.dart';
import '../models/table_model.dart';

class FirebaseService {
  final FirebaseFirestore _firestore;
  final String cafeId;
  static const _uuid = Uuid();

  FirebaseService({
    FirebaseFirestore? firestore,
    this.cafeId = 'maison_roast',
  }) : _firestore = firestore ?? FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> get _cafeDoc =>
      _firestore.collection('cafes').doc(cafeId);

  CollectionReference<Map<String, dynamic>> get _categoriesCol =>
      _cafeDoc.collection('categories');

  CollectionReference<Map<String, dynamic>> get _menuCol =>
      _cafeDoc.collection('menu_items');

  CollectionReference<Map<String, dynamic>> get _ordersCol =>
      _cafeDoc.collection('orders');

  CollectionReference<Map<String, dynamic>> get _tablesCol =>
      _cafeDoc.collection('tables');

  // --- Cafe Config ---

  Stream<CafeConfig> watchCafeConfig() {
    return _cafeDoc.snapshots().map((doc) {
      if (!doc.exists) return CafeConfig.defaultDemo();
      return CafeConfig.fromDoc(doc);
    });
  }

  Future<CafeConfig> getCafeConfig() async {
    final doc = await _cafeDoc.get();
    if (!doc.exists) return CafeConfig.defaultDemo();
    return CafeConfig.fromDoc(doc);
  }

  Future<void> updateCafeConfig(CafeConfig config) async {
    await _cafeDoc.set(config.toMap(), SetOptions(merge: true));
  }

  // --- Categories ---

  Stream<List<CategoryModel>> watchCategories() {
    return _categoriesCol
        .orderBy('sortOrder')
        .snapshots()
        .map((snap) => snap.docs.map(CategoryModel.fromDoc).toList());
  }

  Future<void> saveCategory(CategoryModel category) async {
    final id = category.id.isEmpty ? _uuid.v4() : category.id;
    await _categoriesCol.doc(id).set(category.toMap());
  }

  Future<void> deleteCategory(String categoryId) async {
    await _categoriesCol.doc(categoryId).delete();
  }

  // --- Menu Items ---

  Stream<List<MenuItemModel>> watchMenuItems() {
    return _menuCol
        .orderBy('name')
        .snapshots()
        .map((snap) => snap.docs.map(MenuItemModel.fromDoc).toList());
  }

  Future<void> saveMenuItem(MenuItemModel item) async {
    final id = item.id.isEmpty ? _uuid.v4() : item.id;
    await _menuCol.doc(id).set(item.toMap());
  }

  Future<void> toggleMenuItemAvailability(String itemId, bool isAvailable) async {
    await _menuCol.doc(itemId).update({'isAvailable': isAvailable});
  }

  Future<void> deleteMenuItem(String itemId) async {
    await _menuCol.doc(itemId).delete();
  }

  // --- Tables ---

  Stream<List<TableModel>> watchTables() {
    return _tablesCol
        .orderBy('tableNumber')
        .snapshots()
        .map((snap) => snap.docs.map(TableModel.fromDoc).toList());
  }

  Future<void> saveTable(TableModel table) async {
    final id = table.id.isEmpty ? 'table_${table.tableNumber}' : table.id;
    await _tablesCol.doc(id).set(table.toMap());
  }

  Future<void> deleteTable(String tableId) async {
    await _tablesCol.doc(tableId).delete();
  }

  // --- Orders ---

  Stream<List<OrderModel>> watchOrders() {
    return _ordersCol
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(OrderModel.fromDoc).toList());
  }

  Stream<OrderModel?> watchOrder(String orderId) {
    return _ordersCol.doc(orderId).snapshots().map((doc) {
      if (!doc.exists) return null;
      return OrderModel.fromDoc(doc);
    });
  }

  Stream<List<OrderModel>> watchTableOrders(int tableNumber, String deviceId) {
    return _ordersCol
        .where('tableNumber', isEqualTo: tableNumber)
        .snapshots()
        .map((snap) {
      final list = snap.docs
          .map(OrderModel.fromDoc)
          .where((o) => deviceId.isEmpty || o.deviceId == deviceId)
          .toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }

  /// Creates an order by validating item prices against Firestore's current
  /// menu items and GST configuration so totals are trusted and accurate.
  Future<OrderModel> createOrder({
    required int tableNumber,
    required String deviceId,
    required String customerName,
    required List<CartItemModel> cartItems,
    required PaymentMethod paymentMethod,
    String? transactionId,
  }) async {
    if (cartItems.isEmpty) {
      throw Exception('Cannot place an empty order.');
    }

    final config = await getCafeConfig();
    if (!config.isAcceptingOrders) {
      throw Exception('Cafe is currently not accepting new orders.');
    }

    final menuSnapshot = await _menuCol.get();
    final menuMap = {
      for (final doc in menuSnapshot.docs) doc.id: MenuItemModel.fromDoc(doc),
    };

    final snapshots = <OrderItemSnapshot>[];
    double subtotal = 0.0;

    for (final cartItem in cartItems) {
      final liveItem = menuMap[cartItem.menuItem.id];
      if (liveItem == null) {
        throw Exception('${cartItem.menuItem.name} is no longer on the menu.');
      }
      if (!liveItem.isAvailable) {
        throw Exception('${liveItem.name} is currently out of stock.');
      }

      // Validate addons against live item addons
      final liveAddonMap = {for (final a in liveItem.addons) a.id: a};
      final validatedAddons = cartItem.selectedAddons
          .map((a) => liveAddonMap[a.id] ?? a)
          .toList();

      final orderItem = OrderItemSnapshot(
        menuItemId: liveItem.id,
        name: liveItem.name,
        basePrice: liveItem.price,
        addons: validatedAddons,
        quantity: cartItem.quantity,
        specialInstructions: cartItem.specialInstructions.trim(),
        isVeg: liveItem.isVeg,
      );
      snapshots.add(orderItem);
      subtotal += orderItem.totalPrice;
    }

    final gstAmount = double.parse(
      (subtotal * (config.gstPercentage / 100.0)).toStringAsFixed(2),
    );
    final totalAmount = double.parse((subtotal + gstAmount).toStringAsFixed(2));

    final now = DateTime.now();
    final orderDocRef = _ordersCol.doc();
    final shortCode = orderDocRef.id.substring(0, 4).toUpperCase();
    final orderNumber = 'SS-$shortCode';

    final order = OrderModel(
      id: orderDocRef.id,
      orderNumber: orderNumber,
      tableNumber: tableNumber,
      deviceId: deviceId,
      customerName: customerName.trim().isEmpty ? 'Guest' : customerName.trim(),
      items: snapshots,
      subtotal: subtotal,
      gstAmount: gstAmount,
      totalAmount: totalAmount,
      status: OrderStatus.pending,
      paymentMethod: paymentMethod,
      paymentStatus: paymentMethod == PaymentMethod.upi
          ? PaymentStatus.paid
          : PaymentStatus.unpaid,
      transactionId: transactionId?.trim().isEmpty == true
          ? null
          : transactionId?.trim(),
      createdAt: now,
      updatedAt: now,
    );

    await orderDocRef.set(order.toMap());
    return order;
  }

  Future<void> updateOrderStatus({
    required String orderId,
    required OrderStatus status,
    String? cancellationReason,
  }) async {
    final updates = <String, dynamic>{
      'status': status.name,
      'updatedAt': FieldValue.serverTimestamp(),
    };
    if (status == OrderStatus.completed) {
      updates['paymentStatus'] = PaymentStatus.paid.name;
    }
    if (cancellationReason != null && cancellationReason.trim().isNotEmpty) {
      updates['cancellationReason'] = cancellationReason.trim();
    }
    await _ordersCol.doc(orderId).update(updates);
  }

  Future<void> markCashPaid(String orderId) async {
    await _ordersCol.doc(orderId).update({
      'paymentStatus': PaymentStatus.paid.name,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}
