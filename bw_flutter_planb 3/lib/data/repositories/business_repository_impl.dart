// ─────────────────────────────────────────────────────────────────
// BusinessRepositoryImpl
// Per Flutter guide: Repository orchestrates between local (SQLite)
// and remote (API). Local is always source of truth.
// ─────────────────────────────────────────────────────────────────
import 'dart:convert';
import 'package:uuid/uuid.dart';
import '../../domain/entities/business.dart';
import '../../domain/repositories/business_repository.dart';
import '../services/local/database_service.dart';

class BusinessRepositoryImpl implements BusinessRepository {
  final DatabaseService _db;
  static const _uuid = Uuid();

  BusinessRepositoryImpl(this._db);

  @override
  Future<Business?> getBusiness() async {
    final rows = await _db.query('businesses', orderBy: 'created_at DESC', limit: 1);
    if (rows.isEmpty) return null;
    return _fromRow(rows.first);
  }

  @override
  Future<void> saveBusiness(Business business) async {
    await _db.insert('businesses', _toRow(business));
  }

  @override
  Future<Business> createBusiness({
    required String name,
    required BusinessType type,
  }) async {
    final business = Business(
      id: _uuid.v4(),
      name: name,
      type: type,
      cash: type.startingCapital,
      createdAt: DateTime.now(),
    );
    await _db.insert('businesses', _toRow(business));
    return business;
  }

  @override
  Future<bool> hasExistingBusiness() async {
    final rows = await _db.query('businesses', limit: 1);
    return rows.isNotEmpty;
  }

  // ── Mapping ───────────────────────────────────────────────────
  Business _fromRow(Map<String, dynamic> row) {
    final weekRevenueStr = row['week_revenue'] as String? ?? '0,0,0,0,0,0,0';
    return Business(
      id: row['id'] as String,
      name: row['name'] as String,
      type: BusinessType.values.firstWhere(
        (t) => t.name == row['type_key'],
        orElse: () => BusinessType.coffeeShop,
      ),
      level: (row['level'] as int?) ?? 1,
      cash: (row['cash'] as num?)?.toDouble() ?? 0,
      reputation: (row['reputation'] as int?) ?? 40,
      customersToday: (row['customers_today'] as int?) ?? 0,
      revenueToday: (row['revenue_today'] as num?)?.toDouble() ?? 0,
      earnedTotal: (row['earned_total'] as num?)?.toDouble() ?? 0,
      weekRevenue: weekRevenueStr.split(',').map(double.parse).toList(),
      xp: (row['xp'] as int?) ?? 0,
      dayNumber: (row['day_number'] as int?) ?? 1,
      currentBlock: TimeBlock.values.firstWhere(
        (b) => b.name == row['current_block'],
        orElse: () => TimeBlock.morning,
      ),
      createdAt: DateTime.parse(row['created_at'] as String),
    );
  }

  /// Converts entity to API PATCH body.
  /// Use this when syncing to backend via PATCH /v1/players/me/business
  Map<String, dynamic> toApiPatchBody(Business b) => {
    'cash': b.cash,
    'reputation': b.reputation,
    'customers_today': b.customersToday,
    'revenue_today': b.revenueToday,
    'earned_total': b.earnedTotal,
    'week_revenue': b.weekRevenue,  // API expects List, not comma string
    'xp': b.xp,
    'level': b.level,
    'day_number': b.dayNumber,
    'block_index': TimeBlock.values.indexOf(b.currentBlock),  // API wants int
  };

  Map<String, dynamic> _toRow(Business b) => {
    'id': b.id,
    'name': b.name,
    'type_key': b.type.name,
    'level': b.level,
    'cash': b.cash,
    'reputation': b.reputation,
    'customers_today': b.customersToday,
    'revenue_today': b.revenueToday,
    'earned_total': b.earnedTotal,
    'week_revenue': b.weekRevenue.join(','),
    'xp': b.xp,
    'day_number': b.dayNumber,
    'current_block': b.currentBlock.name,
    'created_at': b.createdAt.toIso8601String(),
  };
}