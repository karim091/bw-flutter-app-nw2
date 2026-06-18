import '../entities/inventory_item.dart';
import '../entities/supplier.dart';

abstract class InventoryRepository {
  Future<List<InventoryItem>> getInventory(String businessId);
  Future<void> updateItem(String businessId, InventoryItem item);
  Future<List<Supplier>> getSuppliers(String businessType);
}