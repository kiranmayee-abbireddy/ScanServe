import 'package:cloud_firestore/cloud_firestore.dart';
import 'menu_item_model.dart';

enum OrderStatus {
  pending,
  accepted,
  preparing,
  ready,
  completed,
  cancelled,
}

enum PaymentMethod {
  upi,
  cash,
}

enum PaymentStatus {
  unpaid,
  paid,
}

class OrderItemSnapshot {
  final String menuItemId;
  final String name;
  final double basePrice;
  final List<AddonOption> addons;
  final int quantity;
  final String specialInstructions;
  final bool isVeg;

  const OrderItemSnapshot({
    required this.menuItemId,
    required this.name,
    required this.basePrice,
    this.addons = const [],
    required this.quantity,
    this.specialInstructions = '',
    this.isVeg = true,
  });

  double get addonsTotal => addons.fold(0.0, (acc, a) => acc + a.price);
  double get unitPrice => basePrice + addonsTotal;
  double get totalPrice => unitPrice * quantity;

  Map<String, dynamic> toMap() {
    return {
      'menuItemId': menuItemId,
      'name': name,
      'basePrice': basePrice,
      'addons': addons.map((a) => a.toMap()).toList(),
      'quantity': quantity,
      'specialInstructions': specialInstructions,
      'isVeg': isVeg,
      'unitPrice': unitPrice,
      'totalPrice': totalPrice,
    };
  }

  factory OrderItemSnapshot.fromMap(Map<String, dynamic> map) {
    final rawAddons = map['addons'] as List<dynamic>? ?? [];
    return OrderItemSnapshot(
      menuItemId: map['menuItemId'] as String? ?? '',
      name: map['name'] as String? ?? '',
      basePrice: (map['basePrice'] as num?)?.toDouble() ?? 0.0,
      addons: rawAddons
          .whereType<Map<String, dynamic>>()
          .map(AddonOption.fromMap)
          .toList(),
      quantity: (map['quantity'] as num?)?.toInt() ?? 1,
      specialInstructions: map['specialInstructions'] as String? ?? '',
      isVeg: map['isVeg'] as bool? ?? true,
    );
  }
}

class OrderModel {
  final String id;
  final String orderNumber;
  final int tableNumber;
  final String deviceId;
  final String customerName;
  final List<OrderItemSnapshot> items;
  final double subtotal;
  final double gstAmount;
  final double totalAmount;
  final OrderStatus status;
  final PaymentMethod paymentMethod;
  final PaymentStatus paymentStatus;
  final String? transactionId;
  final String? cancellationReason;
  final DateTime createdAt;
  final DateTime updatedAt;

  const OrderModel({
    required this.id,
    required this.orderNumber,
    required this.tableNumber,
    this.deviceId = '',
    this.customerName = 'Guest',
    required this.items,
    required this.subtotal,
    required this.gstAmount,
    required this.totalAmount,
    required this.status,
    required this.paymentMethod,
    this.paymentStatus = PaymentStatus.unpaid,
    this.transactionId,
    this.cancellationReason,
    required this.createdAt,
    required this.updatedAt,
  });

  int get totalItemCount => items.fold(0, (acc, item) => acc + item.quantity);

  OrderModel copyWith({
    OrderStatus? status,
    PaymentStatus? paymentStatus,
    String? cancellationReason,
    DateTime? updatedAt,
  }) {
    return OrderModel(
      id: id,
      orderNumber: orderNumber,
      tableNumber: tableNumber,
      deviceId: deviceId,
      customerName: customerName,
      items: items,
      subtotal: subtotal,
      gstAmount: gstAmount,
      totalAmount: totalAmount,
      status: status ?? this.status,
      paymentMethod: paymentMethod,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      transactionId: transactionId,
      cancellationReason: cancellationReason ?? this.cancellationReason,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'orderNumber': orderNumber,
      'tableNumber': tableNumber,
      'deviceId': deviceId,
      'customerName': customerName,
      'items': items.map((i) => i.toMap()).toList(),
      'subtotal': subtotal,
      'gstAmount': gstAmount,
      'totalAmount': totalAmount,
      'status': status.name,
      'paymentMethod': paymentMethod.name,
      'paymentStatus': paymentStatus.name,
      'transactionId': transactionId,
      'cancellationReason': cancellationReason,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  factory OrderModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    final rawItems = data['items'] as List<dynamic>? ?? [];
    final createdTs = data['createdAt'] as Timestamp?;
    final updatedTs = data['updatedAt'] as Timestamp?;

    return OrderModel(
      id: doc.id,
      orderNumber: data['orderNumber'] as String? ?? '#000',
      tableNumber: (data['tableNumber'] as num?)?.toInt() ?? 1,
      deviceId: data['deviceId'] as String? ?? '',
      customerName: data['customerName'] as String? ?? 'Guest',
      items: rawItems
          .whereType<Map<String, dynamic>>()
          .map(OrderItemSnapshot.fromMap)
          .toList(),
      subtotal: (data['subtotal'] as num?)?.toDouble() ?? 0.0,
      gstAmount: (data['gstAmount'] as num?)?.toDouble() ?? 0.0,
      totalAmount: (data['totalAmount'] as num?)?.toDouble() ?? 0.0,
      status: OrderStatus.values.firstWhere(
        (e) => e.name == data['status'],
        orElse: () => OrderStatus.pending,
      ),
      paymentMethod: PaymentMethod.values.firstWhere(
        (e) => e.name == data['paymentMethod'],
        orElse: () => PaymentMethod.upi,
      ),
      paymentStatus: PaymentStatus.values.firstWhere(
        (e) => e.name == data['paymentStatus'],
        orElse: () => PaymentStatus.unpaid,
      ),
      transactionId: data['transactionId'] as String?,
      cancellationReason: data['cancellationReason'] as String?,
      createdAt: createdTs?.toDate() ?? DateTime.now(),
      updatedAt: updatedTs?.toDate() ?? DateTime.now(),
    );
  }
}
