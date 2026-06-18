import 'package:equatable/equatable.dart';

class InventoryItem extends Equatable {
  final String id;
  final String name;
  final int stock;
  final int capacity;
  final int dailyUsage;
  final String colorHex;
  final String supplierId;

  const InventoryItem({
    required this.id,
    required this.name,
    required this.stock,
    required this.capacity,
    required this.dailyUsage,
    required this.colorHex,
    required this.supplierId,
  });

  double get percent => capacity > 0 ? (stock / capacity * 100).clamp(0, 100) : 0;
  double get daysRemaining => dailyUsage > 0 ? stock / dailyUsage : 99;
  bool get isLow => percent < 35;
  bool get isCritical => percent < 15;

  InventoryItem copyWith({int? stock}) => InventoryItem(
    id: id, name: name, stock: stock ?? this.stock, capacity: capacity,
    dailyUsage: dailyUsage, colorHex: colorHex, supplierId: supplierId,
  );

  @override
  List<Object?> get props => [id, stock, capacity];
}