import 'package:equatable/equatable.dart';

enum JournalCategory { decision, risk, recovery, timing, growth }

class JournalEntry extends Equatable {
  final int id;
  final int dayNumber;
  final String title;
  final String choiceMade;
  final double cashImpact;
  final int repImpact;
  final int xpEarned;
  final String lesson;
  final String? why;
  final String? alternative;
  final JournalCategory category;
  final String eventCategory;  // 'Supplier', 'Staff', etc.
  final DateTime timestamp;

  const JournalEntry({
    required this.id,
    required this.dayNumber,
    required this.title,
    required this.choiceMade,
    required this.cashImpact,
    required this.repImpact,
    required this.xpEarned,
    required this.lesson,
    this.why,
    this.alternative,
    required this.category,
    required this.eventCategory,
    required this.timestamp,
  });

  @override
  List<Object?> get props => [id, dayNumber, title, timestamp];
}