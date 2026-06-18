import '../entities/journal_entry.dart';

abstract class JournalRepository {
  Future<List<JournalEntry>> getEntries(String businessId, {String? category});
  Future<void> addEntry(String businessId, JournalEntry entry);
  Future<Map<String, double>> getJudgmentComponents(String businessId);
}