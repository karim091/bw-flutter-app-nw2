// ─────────────────────────────────────────────────────────────────
// Unit tests for HomeViewModel
// Per Flutter guide: mock repositories to test ViewModel in isolation
// Uses mocktail for mock generation
// ─────────────────────────────────────────────────────────────────
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:business_world/ui/home/viewmodel/home_viewmodel.dart';
import 'package:business_world/domain/repositories/business_repository.dart';
import 'package:business_world/domain/repositories/inventory_repository.dart';
import 'package:business_world/domain/entities/business.dart';
import 'package:business_world/domain/entities/inventory_item.dart';

// ── Mocks ───────────────────────────────────────────────────────
class MockBusinessRepository extends Mock implements BusinessRepository {}
class MockInventoryRepository extends Mock implements InventoryRepository {}

void main() {
  late MockBusinessRepository bizRepo;
  late MockInventoryRepository invRepo;
  late HomeViewModel vm;

  const baseTime = DateTime(2024, 1, 1);

  setUp(() {
    bizRepo = MockBusinessRepository();
    invRepo = MockInventoryRepository();
  });

  tearDown(() => vm.dispose());

  test('loads business and inventory on init', () async {
    const biz = Business(
      id: 'biz-1', name: 'Test Coffee', type: BusinessType.coffeeShop,
      createdAt: baseTime,
    );
    const inv = [
      InventoryItem(id:'i1', name:'Milk', stock:30, capacity:100,
        dailyUsage:10, colorHex:'#00FF00', supplierId:'s1'),
    ];

    when(() => bizRepo.getBusiness()).thenAnswer((_) async => biz);
    when(() => invRepo.getInventory('biz-1')).thenAnswer((_) async => inv);

    vm = HomeViewModel(businessRepo: bizRepo, inventoryRepo: invRepo);

    // Initially loading
    expect(vm.state.isLoading, true);

    // Wait for async load
    await Future<void>.delayed(Duration.zero);

    expect(vm.state.isLoading, false);
    expect(vm.state.business?.name, 'Test Coffee');
    expect(vm.state.inventory.length, 1);
  });

  test('handles null business gracefully', () async {
    when(() => bizRepo.getBusiness()).thenAnswer((_) async => null);

    vm = HomeViewModel(businessRepo: bizRepo, inventoryRepo: invRepo);
    await Future<void>.delayed(Duration.zero);

    expect(vm.state.isLoading, false);
    expect(vm.state.business, null);
    expect(vm.state.inventory, isEmpty);
  });

  test('advanceTimeBlock updates block and saves', () async {
    const biz = Business(
      id: 'biz-1', name: 'Test', type: BusinessType.coffeeShop,
      currentBlock: TimeBlock.morning, xp: 10, createdAt: baseTime,
    );
    when(() => bizRepo.getBusiness()).thenAnswer((_) async => biz);
    when(() => invRepo.getInventory(any())).thenAnswer((_) async => []);
    when(() => bizRepo.saveBusiness(any())).thenAnswer((_) async {});

    vm = HomeViewModel(businessRepo: bizRepo, inventoryRepo: invRepo);
    await Future<void>.delayed(Duration.zero);

    await vm.advanceTimeBlock();

    // Verify the updated business was saved
    final captured = verify(() => bizRepo.saveBusiness(captureAny())).captured;
    final updated = captured.first as Business;
    expect(updated.currentBlock, TimeBlock.afternoon);
    expect(updated.xp, 12); // +2 for block advance
  });
}