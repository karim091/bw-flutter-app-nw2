// ─────────────────────────────────────────────────────────────────
// Widget test for HomeScreen
// Per Flutter guide: test widgets in isolation using pump + find
// ─────────────────────────────────────────────────────────────────
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:mocktail/mocktail.dart';
import 'package:go_router/go_router.dart';

import 'package:business_world/ui/home/view/home_screen.dart';
import 'package:business_world/ui/home/viewmodel/home_viewmodel.dart';
import 'package:business_world/ui/events/viewmodel/events_viewmodel.dart';
import 'package:business_world/domain/repositories/business_repository.dart';
import 'package:business_world/domain/repositories/inventory_repository.dart';
import 'package:business_world/domain/entities/business.dart';
import 'package:business_world/core/theme/app_theme.dart';

class MockBusinessRepository extends Mock implements BusinessRepository {}
class MockInventoryRepository extends Mock implements InventoryRepository {}
class MockHomeViewModel extends Mock implements HomeViewModel {}

void main() {
  testWidgets('HomeScreen shows business name in HUD', (tester) async {
    const biz = Business(
      id: '1', name: "Karim's Coffee", type: BusinessType.coffeeShop,
      cash: 9420, reputation: 64, revenueToday: 284,
      createdAt: DateTime(2024, 1, 1),
    );

    final bizRepo = MockBusinessRepository();
    final invRepo = MockInventoryRepository();
    when(() => bizRepo.getBusiness()).thenAnswer((_) async => biz);
    when(() => invRepo.getInventory(any())).thenAnswer((_) async => []);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create: (_) => HomeViewModel(businessRepo: bizRepo, inventoryRepo: invRepo),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.night,
          home: const HomeScreen(),
        ),
      ),
    );

    await tester.pumpAndSettle();
    expect(find.textContaining("Karim"), findsAtLeast(1));
  });
}