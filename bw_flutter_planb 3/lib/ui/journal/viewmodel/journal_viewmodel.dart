import 'package:flutter/foundation.dart';
import '../../../domain/entities/journal_entry.dart';
import '../../../domain/repositories/journal_repository.dart';

class JournalUiState {
  final List<JournalEntry> entries;
  final Map<String, double> judgmentComponents;
  final bool isLoading;
  final String? selectedCategory;

  const JournalUiState({
    this.entries = const [],
    this.judgmentComponents = const {},
    this.isLoading = false,
    this.selectedCategory,
  });

  double get overallScore {
    if (judgmentComponents.isEmpty) return 40;
    return judgmentComponents.values.reduce((a, b) => a + b) /
        judgmentComponents.length;
  }

  String get overallGrade {
    final s = overallScore;
    if (s >= 90) return 'A+';
    if (s >= 80) return 'A';
    if (s >= 70) return 'B+';
    if (s >= 60) return 'B';
    if (s >= 50) return 'C';
    return 'D';
  }

  JournalUiState copyWith({
    List<JournalEntry>? entries,
    Map<String, double>? judgmentComponents,
    bool? isLoading,
    String? selectedCategory,
  }) => JournalUiState(
    entries: entries ?? this.entries,
    judgmentComponents: judgmentComponents ?? this.judgmentComponents,
    isLoading: isLoading ?? this.isLoading,
    selectedCategory: selectedCategory ?? this.selectedCategory,
  );
}

class JournalViewModel extends ChangeNotifier {
  final JournalRepository _journalRepo;
  JournalUiState _state = const JournalUiState(isLoading: true);
  JournalUiState get state => _state;

  String? _currentBizId;

  JournalViewModel({required JournalRepository journalRepo})
      : _journalRepo = journalRepo;

  Future<void> load(String businessId) async {
    _currentBizId = businessId;
    _state = _state.copyWith(isLoading: true);
    notifyListeners();
    try {
      final entries = await _journalRepo.getEntries(businessId,
          category: _state.selectedCategory);
      final components = await _journalRepo.getJudgmentComponents(businessId);
      _state = JournalUiState(
        entries: entries,
        judgmentComponents: components,
        selectedCategory: _state.selectedCategory,
      );
    } catch (e) {
      _state = _state.copyWith(isLoading: false);
    }
    notifyListeners();
  }

  void filterByCategory(String? category) {
    _state = _state.copyWith(selectedCategory: category);
    if (_currentBizId != null) load(_currentBizId!);
  }
}