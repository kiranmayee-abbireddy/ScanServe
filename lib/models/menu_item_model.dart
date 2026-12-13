import 'package:cloud_firestore/cloud_firestore.dart';

class AddonOption {
  final String id;
  final String name;
  final double price;

  const AddonOption({
    required this.id,
    required this.name,
    required this.price,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'price': price,
    };
  }

  factory AddonOption.fromMap(Map<String, dynamic> map) {
    return AddonOption(
      id: map['id'] as String? ?? '',
      name: map['name'] as String? ?? '',
      price: (map['price'] as num?)?.toDouble() ?? 0.0,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AddonOption &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          price == other.price;

  @override
  int get hashCode => id.hashCode ^ name.hashCode ^ price.hashCode;
}

class MenuItemModel {
  final String id;
  final String categoryId;
  final String name;
  final String description;
  final double price;
  final String imageUrl;
  final bool isVeg;
  final bool isAvailable;
  final bool isBestseller;
  final int prepTimeMinutes;
  final List<AddonOption> addons;

  const MenuItemModel({
    required this.id,
    required this.categoryId,
    required this.name,
    required this.description,
    required this.price,
    required this.imageUrl,
    this.isVeg = true,
    this.isAvailable = true,
    this.isBestseller = false,
    this.prepTimeMinutes = 10,
    this.addons = const [],
  });

  MenuItemModel copyWith({
    String? categoryId,
    String? name,
    String? description,
    double? price,
    String? imageUrl,
    bool? isVeg,
    bool? isAvailable,
    bool? isBestseller,
    int? prepTimeMinutes,
    List<AddonOption>? addons,
  }) {
    return MenuItemModel(
      id: id,
      categoryId: categoryId ?? this.categoryId,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      imageUrl: imageUrl ?? this.imageUrl,
      isVeg: isVeg ?? this.isVeg,
      isAvailable: isAvailable ?? this.isAvailable,
      isBestseller: isBestseller ?? this.isBestseller,
      prepTimeMinutes: prepTimeMinutes ?? this.prepTimeMinutes,
      addons: addons ?? this.addons,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'categoryId': categoryId,
      'name': name,
      'description': description,
      'price': price,
      'imageUrl': imageUrl,
      'isVeg': isVeg,
      'isAvailable': isAvailable,
      'isBestseller': isBestseller,
      'prepTimeMinutes': prepTimeMinutes,
      'addons': addons.map((a) => a.toMap()).toList(),
    };
  }

  factory MenuItemModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    final rawAddons = data['addons'] as List<dynamic>? ?? [];
    return MenuItemModel(
      id: doc.id,
      categoryId: data['categoryId'] as String? ?? '',
      name: data['name'] as String? ?? '',
      description: data['description'] as String? ?? '',
      price: (data['price'] as num?)?.toDouble() ?? 0.0,
      imageUrl: data['imageUrl'] as String? ?? '',
      isVeg: data['isVeg'] as bool? ?? true,
      isAvailable: data['isAvailable'] as bool? ?? true,
      isBestseller: data['isBestseller'] as bool? ?? false,
      prepTimeMinutes: (data['prepTimeMinutes'] as num?)?.toInt() ?? 10,
      addons: rawAddons
          .whereType<Map<String, dynamic>>()
          .map(AddonOption.fromMap)
          .toList(),
    );
  }
}
