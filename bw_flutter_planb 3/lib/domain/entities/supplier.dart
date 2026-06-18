import 'package:equatable/equatable.dart';

class SupplierItem extends Equatable {
  final String name;
  final double price;
  final String unit;
  const SupplierItem({required this.name, required this.price, required this.unit});
  @override List<Object?> get props => [name, price];
}

class Supplier extends Equatable {
  final String id;
  final String name;
  final String category;
  final double rating;
  final String deliveryTime;
  final String colorHex;
  final String initial;
  final List<String> paymentMethods;
  final double installmentFeePct;
  final SupplierItem item;

  const Supplier({
    required this.id,
    required this.name,
    required this.category,
    required this.rating,
    required this.deliveryTime,
    required this.colorHex,
    required this.initial,
    required this.paymentMethods,
    required this.installmentFeePct,
    required this.item,
  });

  bool get supportsInstallments => paymentMethods.contains('Installments');

  /// Deserialise from GET /v1/suppliers API response.
  /// Maps backend field names → Flutter entity field names.
  factory Supplier.fromJson(Map<String, dynamic> json) {
    final itemJson = json['item'] as Map<String, dynamic>? ?? {};
    return Supplier(
      id: json['id'] as String,
      name: json['name'] as String,
      category: json['category'] as String,
      rating: (json['rating'] as num).toDouble(),
      // Backend returns 'delivery', Flutter field is 'deliveryTime'
      deliveryTime: json['delivery'] as String? ?? json['delivery_time'] as String? ?? '2–3 days',
      colorHex: json['color_hex'] as String,
      initial: json['initial'] as String,
      paymentMethods: List<String>.from(json['payment_methods'] as List? ?? []),
      installmentFeePct: (json['installment_fee'] as num?)?.toDouble() ?? 0,
      item: SupplierItem(
        name: itemJson['name'] as String? ?? '',
        price: (itemJson['price'] as num?)?.toDouble() ?? 0,
        unit: itemJson['unit'] as String? ?? '',
      ),
    );
  }

  @override List<Object?> get props => [id];
}