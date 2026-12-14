import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../models/cart_item_model.dart';

class LocalStorageService {
  static const String _cartKey = 'scanserve_cart_items';
  static const String _cafeIdKey = 'scanserve_active_cafe_id';
  static const String _tableKey = 'scanserve_active_table';
  static const String _activeOrderIdKey = 'scanserve_active_order_id';
  static const String _ownerLoggedInKey = 'scanserve_owner_logged_in';
  static const String _deviceIdKey = 'scanserve_device_id';

  final SharedPreferences _prefs;

  LocalStorageService(this._prefs);

  Future<void> saveCart(List<CartItemModel> items) async {
    final encoded = jsonEncode(items.map((e) => e.toJson()).toList());
    await _prefs.setString(_cartKey, encoded);
  }

  List<CartItemModel> loadCart() {
    final raw = _prefs.getString(_cartKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(CartItemModel.fromJson)
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> clearCart() async {
    await _prefs.remove(_cartKey);
  }

  Future<void> saveActiveCafeId(String cafeId) async {
    await _prefs.setString(_cafeIdKey, cafeId);
  }

  String loadActiveCafeId() {
    return _prefs.getString(_cafeIdKey) ?? 'maison_roast';
  }

  Future<void> saveActiveTable(int tableNumber) async {
    await _prefs.setInt(_tableKey, tableNumber);
  }

  int? loadActiveTable() {
    return _prefs.getInt(_tableKey);
  }

  Future<void> saveActiveOrderId(String? orderId) async {
    if (orderId == null) {
      await _prefs.remove(_activeOrderIdKey);
    } else {
      await _prefs.setString(_activeOrderIdKey, orderId);
    }
  }

  String? loadActiveOrderId() {
    return _prefs.getString(_activeOrderIdKey);
  }

  Future<void> saveOwnerLoggedIn(bool value) async {
    await _prefs.setBool(_ownerLoggedInKey, value);
  }

  bool loadOwnerLoggedIn() {
    return _prefs.getBool(_ownerLoggedInKey) ?? false;
  }

  String getOrCreateDeviceId() {
    final existing = _prefs.getString(_deviceIdKey);
    if (existing != null && existing.isNotEmpty) return existing;
    final created = const Uuid().v4();
    _prefs.setString(_deviceIdKey, created);
    return created;
  }
}
