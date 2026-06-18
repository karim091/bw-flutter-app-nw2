import 'dart:convert';
import '../../domain/entities/journal_entry.dart';
import '../../domain/repositories/journal_repository.dart';
import '../services/local/database_service.dart';

class JournalRepositoryImpl implements JournalRepository {
  final DatabaseService _db;
  JournalRepositoryImpl(this._db);

  @override
  Future<List<JournalEntry>> getEntries(String businessId, {String? category}) async {
    final rows = await _db.query(
      'journal_entries',
      where: category != null
          ? 'business_id = ? AND event_category = ?'
          : 'business_id = ?',
      whereArgs: category != null ? [businessId, category] : [businessId],
      orderBy: 'timestamp DESC',
    );
    return rows.map(_fromRow).toList();
  }

  @override
  Future<void> addEntry(String businessId, JournalEntry entry) async {
    await _db.insert('journal_entries', {
      'business_id': businessId,
      'day_number': entry.dayNumber,
      'title': entry.title,
      'choice_made': entry.choiceMade,
      'cash_impact': entry.cashImpact,
      'rep_impact': entry.repImpact,
      'xp_earned': entry.xpEarned,
      'lesson': entry.lesson,
      'why': entry.why,
      'alternative': entry.alternative,
      'category': entry.category.name,
      'event_category': entry.eventCategory,
      'timestamp': entry.timestamp.toIso8601String(),
    });
  }

  @override
  Future<Map<String, double>> getJudgmentComponents(String businessId) async {
    final entries = await getEntries(businessId);
    if (entries.isEmpty) {
      return {'decision': 40, 'risk': 40, 'timing': 40, 'recovery': 40};
    }
    final total = entries.length;
    final positive = entries.where((e) => e.cashImpact >= 0 && e.repImpact >= 0).length;
    final decisionScore = (positive / total * 100).clamp(0.0, 100.0);
    return {
      'decision': decisionScore,
      'risk': (decisionScore * 0.85 + 15).clamp(0.0, 100.0),
      'timing': (decisionScore * 0.9 + 10).clamp(0.0, 100.0),
      'recovery': (50 + total * 2.0).clamp(0.0, 100.0),
    };
  }

  JournalEntry _fromRow(Map<String, dynamic> row) => JournalEntry(
    id: row['id'] as int,
    dayNumber: row['day_number'] as int,
    title: row['title'] as String,
    choiceMade: row['choice_made'] as String,
    cashImpact: (row['cash_impact'] as num).toDouble(),
    repImpact: row['rep_impact'] as int,
    xpEarned: (row['xp_earned'] as int?) ?? 5,
    lesson: row['lesson'] as String,
    why: row['why'] as String?,
    alternative: row['alternative'] as String?,
    category: JournalCategory.values.firstWhere(
      (c) => c.name == row['category'],
      orElse: () => JournalCategory.decision,
    ),
    eventCategory: row['event_category'] as String,
    timestamp: DateTime.parse(row['timestamp'] as String),
  );
}