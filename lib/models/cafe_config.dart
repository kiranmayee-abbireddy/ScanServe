import 'package:cloud_firestore/cloud_firestore.dart';

enum RevenuePolicy {
  completedOnly,
  paidAndCompleted,
}

class CafeConfig {
  final String id;
  final String name;
  final String tagline;
  final String address;
  final String upiId;
  final String ownerPin;
  final double gstPercentage;
  final bool isAcceptingOrders;
  final RevenuePolicy revenuePolicy;

  const CafeConfig({
    required this.id,
    required this.name,
    required this.tagline,
    required this.address,
    required this.upiId,
    required this.ownerPin,
    this.gstPercentage = 5.0,
    this.isAcceptingOrders = true,
    this.revenuePolicy = RevenuePolicy.completedOnly,
  });

  factory CafeConfig.defaultDemo() {
    return const CafeConfig(
      id: 'maison_roast',
      name: 'Maison Roast',
      tagline: 'Artisanal Coffee, Tiffins & All-Day Kitchen',
      address: '14th Cross, Indiranagar, Bengaluru',
      upiId: 'maisonroast@okaxis',
      ownerPin: '1234',
      gstPercentage: 5.0,
      isAcceptingOrders: true,
      revenuePolicy: RevenuePolicy.completedOnly,
    );
  }

  CafeConfig copyWith({
    String? name,
    String? tagline,
    String? address,
    String? upiId,
    String? ownerPin,
    double? gstPercentage,
    bool? isAcceptingOrders,
    RevenuePolicy? revenuePolicy,
  }) {
    return CafeConfig(
      id: id,
      name: name ?? this.name,
      tagline: tagline ?? this.tagline,
      address: address ?? this.address,
      upiId: upiId ?? this.upiId,
      ownerPin: ownerPin ?? this.ownerPin,
      gstPercentage: gstPercentage ?? this.gstPercentage,
      isAcceptingOrders: isAcceptingOrders ?? this.isAcceptingOrders,
      revenuePolicy: revenuePolicy ?? this.revenuePolicy,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'tagline': tagline,
      'address': address,
      'upiId': upiId,
      'ownerPin': ownerPin,
      'gstPercentage': gstPercentage,
      'isAcceptingOrders': isAcceptingOrders,
      'revenuePolicy': revenuePolicy.name,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  factory CafeConfig.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return CafeConfig(
      id: doc.id,
      name: data['name'] as String? ?? 'Maison Roast',
      tagline: data['tagline'] as String? ?? '',
      address: data['address'] as String? ?? '',
      upiId: data['upiId'] as String? ?? 'maisonroast@okaxis',
      ownerPin: data['ownerPin'] as String? ?? '1234',
      gstPercentage: (data['gstPercentage'] as num?)?.toDouble() ?? 5.0,
      isAcceptingOrders: data['isAcceptingOrders'] as bool? ?? true,
      revenuePolicy: RevenuePolicy.values.firstWhere(
        (e) => e.name == data['revenuePolicy'],
        orElse: () => RevenuePolicy.completedOnly,
      ),
    );
  }
}
