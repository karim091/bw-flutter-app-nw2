// ─────────────────────────────────────────────────────────────────
// Business — core domain entity.
// Pure Dart. Zero Flutter or package imports.
// ─────────────────────────────────────────────────────────────────
import 'package:equatable/equatable.dart';

enum BusinessType {
  coffeeShop,
  foodTruck,
  restaurant,
  bubbleTea,
  sneakerStore,
  candyShop;

  String get displayName => switch (this) {
    coffeeShop   => 'Coffee Shop',
    foodTruck    => 'Food Truck',
    restaurant   => 'Restaurant',
    bubbleTea    => 'Bubble Tea Shop',
    sneakerStore => 'Sneaker Store',
    candyShop    => 'Candy Shop',
  };

  String get emoji => switch (this) {
    coffeeShop   => '☕',
    foodTruck    => '🚚',
    restaurant   => '🍽️',
    bubbleTea    => '🧋',
    sneakerStore => '👟',
    candyShop    => '🍭',
  };

  double get startingCapital => switch (this) {
    coffeeShop   => 10000,
    foodTruck    => 5000,
    restaurant   => 25000,
    bubbleTea    => 6000,
    sneakerStore => 8000,
    candyShop    => 4000,
  };

  /// Key sent to the FastAPI backend. Must match backend BusinessType enum values.
  String get toApiKey => switch (this) {
    coffeeShop   => 'coffee',
    foodTruck    => 'truck',
    restaurant   => 'rest',
    bubbleTea    => 'bubble',
    sneakerStore => 'sneaker',
    candyShop    => 'candy',
  };

  /// Derive icon emoji — used in CreateBusinessRequest to backend
  String get icon => emoji;

  /// Derive brand color hex — sent to backend for leaderboard avatars
  String get colorHex => switch (this) {
    coffeeShop   => '#FFAA00',
    foodTruck    => '#FF2D78',
    restaurant   => '#00E676',
    bubbleTea    => '#D946EF',
    sneakerStore => '#F97316',
    candyShop    => '#EC4899',
  };

  String get tagline => switch (this) {
    coffeeShop   => 'Metro City runs on caffeine. Build your regulars from day one.',
    foodTruck    => 'Low start-up, high mobility. Park where customers already are.',
    restaurant   => 'The full experience. Food, service, ambiance — every night is a show.',
    bubbleTea    => 'The most Instagrammed drink in Metro City. Teens line up for it.',
    sneakerStore => 'Limited drops, hype culture, loyal fans. Every restock is an event.',
    candyShop    => 'Everybody is a kid inside. High foot traffic, fast turnover.',
  };
}

enum TimeBlock {
  open,
  morning,
  afternoon,
  evening,
  close;

  String get label => switch (this) {
    open      => 'OPEN',
    morning   => 'MORN',
    afternoon => 'AFTN',
    evening   => 'EVE',
    close     => 'CLOSE',
  };
}

class Business extends Equatable {
  final String id;
  final String name;
  final BusinessType type;
  final int level;
  final double cash;
  final int reputation;
  final int customersToday;
  final double revenueToday;
  final double earnedTotal;
  final List<double> weekRevenue;  // 7 values Mon-Sun
  final int xp;
  final int dayNumber;
  final TimeBlock currentBlock;
  final DateTime createdAt;

  const Business({
    required this.id,
    required this.name,
    required this.type,
    this.level = 1,
    this.cash = 0,
    this.reputation = 40,
    this.customersToday = 0,
    this.revenueToday = 0,
    this.earnedTotal = 0,
    List<double>? weekRevenue,
    this.xp = 0,
    this.dayNumber = 1,
    this.currentBlock = TimeBlock.morning,
    required this.createdAt,
  }) : weekRevenue = weekRevenue ?? const [0, 0, 0, 0, 0, 0, 0];

  // ── Business logic lives in the entity ──────────────────────────
  int get levelFromXp => xp ~/ 50;

  double get judgmentScore =>
      (reputation * 0.4 + (xp * 0.1).clamp(0, 40) + 20).clamp(0, 100);

  String get judgmentGrade {
    final s = judgmentScore;
    if (s >= 90) return 'A+';
    if (s >= 80) return 'A';
    if (s >= 70) return 'B+';
    if (s >= 60) return 'B';
    if (s >= 50) return 'C';
    return 'D';
  }

  int get xpToNextLevel => 50 - (xp % 50);
  double get xpProgress => (xp % 50) / 50.0;

  bool get canUnlockDelivery => level >= 5;
  bool get canUnlockManagers => level >= 10;
  bool get canUnlockPortfolio => level >= 15;

  Business copyWith({
    String? name,
    int? level,
    double? cash,
    int? reputation,
    int? customersToday,
    double? revenueToday,
    double? earnedTotal,
    List<double>? weekRevenue,
    int? xp,
    int? dayNumber,
    TimeBlock? currentBlock,
  }) => Business(
    id: id,
    name: name ?? this.name,
    type: type,
    level: level ?? this.level,
    cash: cash ?? this.cash,
    reputation: reputation ?? this.reputation,
    customersToday: customersToday ?? this.customersToday,
    revenueToday: revenueToday ?? this.revenueToday,
    earnedTotal: earnedTotal ?? this.earnedTotal,
    weekRevenue: weekRevenue ?? this.weekRevenue,
    xp: xp ?? this.xp,
    dayNumber: dayNumber ?? this.dayNumber,
    currentBlock: currentBlock ?? this.currentBlock,
    createdAt: createdAt,
  );

  @override
  List<Object?> get props => [id, name, type, level, cash, reputation,
    customersToday, revenueToday, earnedTotal, weekRevenue, xp, dayNumber, currentBlock];
}