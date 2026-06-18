// ─────────────────────────────────────────────────────────────────
// Unit tests for Business domain entity
// Per Flutter guide: "Test each layer independently"
// Domain tests have zero Flutter/package imports
// ─────────────────────────────────────────────────────────────────
import 'package:flutter_test/flutter_test.dart';
import 'package:business_world/domain/entities/business.dart';

void main() {
  group('Business entity', () {
    const baseTime = DateTime(2024, 1, 1);

    test('calculates judgment score correctly', () {
      final biz = Business(
        id: '1', name: 'Test', type: BusinessType.coffeeShop,
        reputation: 60, xp: 100, createdAt: baseTime,
      );
      // reputation(60) * 0.4 = 24 + min(100*0.1,40) = 10 + 20 = 54
      expect(biz.judgmentScore, closeTo(54, 0.1));
    });

    test('calculates level from XP correctly', () {
      final biz = Business(
        id: '1', name: 'Test', type: BusinessType.coffeeShop,
        xp: 175, createdAt: baseTime,
      );
      expect(biz.levelFromXp, 3);   // 175 ~/ 50 = 3
      expect(biz.xpToNextLevel, 25); // 50 - (175 % 50) = 25
    });

    test('judgment grade is correct', () {
      expect(Business(id:'1',name:'',type:BusinessType.coffeeShop,
        reputation:100,xp:200,createdAt:baseTime).judgmentGrade, 'A+');
      expect(Business(id:'1',name:'',type:BusinessType.coffeeShop,
        reputation:40,xp:0,createdAt:baseTime).judgmentGrade, 'C');
    });

    test('copyWith preserves unchanged fields', () {
      final orig = Business(
        id: '1', name: 'Original', type: BusinessType.coffeeShop,
        cash: 1000, reputation: 50, createdAt: baseTime,
      );
      final updated = orig.copyWith(cash: 800);
      expect(updated.cash, 800);
      expect(updated.name, 'Original');
      expect(updated.reputation, 50);
      expect(updated.id, '1');
    });

    test('inventory unlock requirements correct', () {
      final early = Business(id:'1',name:'',type:BusinessType.coffeeShop,
        level:4,createdAt:baseTime);
      final mid   = Business(id:'1',name:'',type:BusinessType.coffeeShop,
        level:5,createdAt:baseTime);
      expect(early.canUnlockDelivery, false);
      expect(mid.canUnlockDelivery,   true);
      expect(mid.canUnlockManagers,   false);
    });
  });
}