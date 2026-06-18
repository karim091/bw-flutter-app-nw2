// ─────────────────────────────────────────────────────────────────
// HomeViewModel — state for the main dashboard
// ─────────────────────────────────────────────────────────────────
import 'package:flutter/foundation.dart';
import '../../../domain/entities/business.dart';
import '../../../domain/entities/inventory_item.dart';
import '../../../domain/repositories/business_repository.dart';
import '../../../domain/repositories/inventory_repository.dart';

class HomeUiState {
  final Business? business;
  final List<InventoryItem> inventory;
  final bool isLoading;
  final String? error;

  const HomeUiState({
    this.business,
    this.inventory = const [],
    this.isLoading = false,
    this.error,
  });

  HomeUiState copyWith({
    Business? business,
    List<InventoryItem>? inventory,
    bool? isLoading,
    String? error,
  }) => HomeUiState(
    business: business ?? this.business,
    inventory: inventory ?? this.inventory,
    isLoading: isLoading ?? this.isLoading,
    error: error,
  );

  // Derived state — computed from raw data, not stored
  int get urgentEventCount => 0; // Events tab handles this
  List<InventoryItem> get lowStockItems =>
      inventory.where((i) => i.isLow).toList();
}

class HomeViewModel extends ChangeNotifier {
  final BusinessRepository _businessRepo;
  final InventoryRepository _inventoryRepo;

  HomeUiState _state = const HomeUiState(isLoading: true);
  HomeUiState get state => _state;

  HomeViewModel({
    required BusinessRepository businessRepo,
    required InventoryRepository inventoryRepo,
  })  : _businessRepo = businessRepo,
        _inventoryRepo = inventoryRepo {
    load();
  }

  Future<void> load() async {
    _state = _state.copyWith(isLoading: true);
    notifyListeners();
    try {
      final biz = await _businessRepo.getBusiness();
      final inv = biz != null
          ? await _inventoryRepo.getInventory(biz.id)
          : <InventoryItem>[];
      _state = HomeUiState(business: biz, inventory: inv, isLoading: false);
    } catch (e) {
      _state = _state.copyWith(isLoading: false, error: e.toString());
    }
    notifyListeners();
  }

  // ── Commands ─────────────────────────────────────────────────

  Future<void> advanceTimeBlock() async {
    final biz = _state.business;
    if (biz == null) return;
    final blocks = TimeBlock.values;
    final nextIdx = (blocks.indexOf(biz.currentBlock) + 1) % blocks.length;
    final updated = biz.copyWith(
      currentBlock: blocks[nextIdx],
      dayNumber: nextIdx == 0 ? biz.dayNumber + 1 : biz.dayNumber,
      xp: biz.xp + 2,
    );
    await _businessRepo.saveBusiness(updated);
    _state = _state.copyWith(business: updated);
    notifyListeners();
  }

  Future<void> refresh() => load();
}