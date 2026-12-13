import 'menu_item_model.dart';

class CartItemModel {
  final String cartItemId;
  final MenuItemModel menuItem;
  final List<AddonOption> selectedAddons;
  final int quantity;
  final String specialInstructions;

  const CartItemModel({
    required this.cartItemId,
    required this.menuItem,
    this.selectedAddons = const [],
    this.quantity = 1,
    this.specialInstructions = '',
  });

  double get addonsTotal =>
      selectedAddons.fold(0.0, (sum, addon) => sum + addon.price);

  double get unitPrice => menuItem.price + addonsTotal;

  double get totalPrice => unitPrice * quantity;

  CartItemModel copyWith({
    int? quantity,
    List<AddonOption>? selectedAddons,
    String? specialInstructions,
  }) {
    return CartItemModel(
      cartItemId: cartItemId,
      menuItem: menuItem,
      selectedAddons: selectedAddons ?? this.selectedAddons,
      quantity: quantity ?? this.quantity,
      specialInstructions: specialInstructions ?? this.specialInstructions,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'cartItemId': cartItemId,
      'menuItemId': menuItem.id,
      'menuItem': {
        'id': menuItem.id,
        'categoryId': menuItem.categoryId,
        'name': menuItem.name,
        'description': menuItem.description,
        'price': menuItem.price,
        'imageUrl': menuItem.imageUrl,
        'isVeg': menuItem.isVeg,
        'isAvailable': menuItem.isAvailable,
        'isBestseller': menuItem.isBestseller,
        'prepTimeMinutes': menuItem.prepTimeMinutes,
        'addons': menuItem.addons.map((a) => a.toMap()).toList(),
      },
      'selectedAddons': selectedAddons.map((a) => a.toMap()).toList(),
      'quantity': quantity,
      'specialInstructions': specialInstructions,
    };
  }

  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    final itemMap = json['menuItem'] as Map<String, dynamic>? ?? {};
    final rawItemAddons = itemMap['addons'] as List<dynamic>? ?? [];
    final rawSelectedAddons = json['selectedAddons'] as List<dynamic>? ?? [];
    return CartItemModel(
      cartItemId: json['cartItemId'] as String? ?? '',
      menuItem: MenuItemModel(
        id: itemMap['id'] as String? ?? '',
        categoryId: itemMap['categoryId'] as String? ?? '',
        name: itemMap['name'] as String? ?? '',
        description: itemMap['description'] as String? ?? '',
        price: (itemMap['price'] as num?)?.toDouble() ?? 0.0,
        imageUrl: itemMap['imageUrl'] as String? ?? '',
        isVeg: itemMap['isVeg'] as bool? ?? true,
        isAvailable: itemMap['isAvailable'] as bool? ?? true,
        isBestseller: itemMap['isBestseller'] as bool? ?? false,
        prepTimeMinutes: (itemMap['prepTimeMinutes'] as num?)?.toInt() ?? 10,
        addons: rawItemAddons
            .whereType<Map<String, dynamic>>()
            .map(AddonOption.fromMap)
            .toList(),
      ),
      selectedAddons: rawSelectedAddons
          .whereType<Map<String, dynamic>>()
          .map(AddonOption.fromMap)
          .toList(),
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      specialInstructions: json['specialInstructions'] as String? ?? '',
    );
  }
}
