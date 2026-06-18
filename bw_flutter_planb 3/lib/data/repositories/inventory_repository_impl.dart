import '../../domain/entities/inventory_item.dart';
import '../../domain/entities/supplier.dart';
import '../../domain/repositories/inventory_repository.dart';
import '../services/local/database_service.dart';

class InventoryRepositoryImpl implements InventoryRepository {
  final DatabaseService _db;
  InventoryRepositoryImpl(this._db);

  @override
  Future<List<InventoryItem>> getInventory(String businessId) async {
    final rows = await _db.query('inventory_items',
      where: 'business_id = ?', whereArgs: [businessId]);
    return rows.map(_fromRow).toList();
  }

  @override
  Future<void> updateItem(String businessId, InventoryItem item) async {
    await _db.update(
      'inventory_items',
      _toRow(businessId, item),
      'id = ?',
      [item.id],
    );
  }

  @override
  Future<List<Supplier>> getSuppliers(String businessType) async {
    // Phase 2: fetch from API, parse with Supplier.fromJson, cache locally.
    // The fromJson factory handles the backend field name differences:
    //   API 'delivery' → Flutter 'deliveryTime'
    //   API 'installment_fee' → Flutter 'installmentFeePct'
    //
    // Example (when ApiService is injected here):
    //   final result = await _api.getSuppliers(businessType);
    //   if (result.isSuccess) {
    //     return (result.data ?? [])
    //         .map((e) => Supplier.fromJson(e as Map<String, dynamic>))
    //         .toList();
    //   }
    // Phase 1: use static catalogue
    return _coffeeShopSuppliers;
  }

  InventoryItem _fromRow(Map<String, dynamic> row) => InventoryItem(
    id: row['id'] as String,
    name: row['name'] as String,
    stock: row['stock'] as int,
    capacity: row['capacity'] as int,
    dailyUsage: row['daily_usage'] as int,
    colorHex: row['color_hex'] as String,
    supplierId: row['supplier_id'] as String,
  );

  Map<String, dynamic> _toRow(String bizId, InventoryItem item) => {
    'id': item.id, 'business_id': bizId, 'name': item.name,
    'stock': item.stock, 'capacity': item.capacity,
    'daily_usage': item.dailyUsage, 'color_hex': item.colorHex,
    'supplier_id': item.supplierId,
  };

  // Seed data — Coffee shop suppliers
  static const _coffeeShopSuppliers = [
    Supplier(
      id: 'atlas-beans',
      name: 'Atlas Beans Co.',
      category: 'Coffee Beans',
      rating: 4.7,
      deliveryTime: '2–3 days',
      colorHex: '#00FFFF',
      initial: 'AB',
      paymentMethods: ['Cash', 'Installments'],
      installmentFeePct: 8,
      item: SupplierItem(name: 'Arabica blend · 10kg', price: 140, unit: 'bag'),
    ),
    Supplier(
      id: 'farmfresh',
      name: 'FarmFresh Dairy',
      category: 'Dairy',
      rating: 4.4,
      deliveryTime: '1–2 days',
      colorHex: '#00E676',
      initial: 'FF',
      paymentMethods: ['Cash'],
      installmentFeePct: 0,
      item: SupplierItem(name: 'Fresh milk · 24L crate', price: 26, unit: 'crate'),
    ),
    Supplier(
      id: 'packright',
      name: 'PackRight Solutions',
      category: 'Packaging',
      rating: 4.2,
      deliveryTime: '3–4 days',
      colorHex: '#9B6DFF',
      initial: 'PK',
      paymentMethods: ['Cash', 'Installments'],
      installmentFeePct: 12,
      item: SupplierItem(name: 'Paper cups · 500 pcs', price: 18, unit: 'box'),
    ),
  ];
}