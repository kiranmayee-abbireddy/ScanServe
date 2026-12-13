import 'package:cloud_firestore/cloud_firestore.dart';

class TableModel {
  final String id;
  final int tableNumber;
  final String label;
  final int capacity;
  final bool isActive;

  const TableModel({
    required this.id,
    required this.tableNumber,
    required this.label,
    this.capacity = 4,
    this.isActive = true,
  });

  String get qrData => 'scanserve://table/$tableNumber';

  TableModel copyWith({
    int? tableNumber,
    String? label,
    int? capacity,
    bool? isActive,
  }) {
    return TableModel(
      id: id,
      tableNumber: tableNumber ?? this.tableNumber,
      label: label ?? this.label,
      capacity: capacity ?? this.capacity,
      isActive: isActive ?? this.isActive,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'tableNumber': tableNumber,
      'label': label,
      'capacity': capacity,
      'isActive': isActive,
    };
  }

  factory TableModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    final numVal = (data['tableNumber'] as num?)?.toInt() ?? 1;
    return TableModel(
      id: doc.id,
      tableNumber: numVal,
      label: data['label'] as String? ?? 'Table $numVal',
      capacity: (data['capacity'] as num?)?.toInt() ?? 4,
      isActive: data['isActive'] as bool? ?? true,
    );
  }
}
