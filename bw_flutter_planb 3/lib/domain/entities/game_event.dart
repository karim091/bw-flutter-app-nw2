import 'package:equatable/equatable.dart';

enum EventUrgency { critical, operational, opportunity }
enum EventCategory { supplier, staff, customer, machine, finance, government, growth }

class EventChoice extends Equatable {
  final String label;
  final String description;
  const EventChoice({required this.label, required this.description});
  @override List<Object?> get props => [label, description];
}

class EventOutcome extends Equatable {
  final double cashDelta;
  final int repDelta;
  final int customerDelta;
  final bool isGood;
  final String why;
  final String lesson;
  final String alternative;
  const EventOutcome({
    required this.cashDelta,
    required this.repDelta,
    required this.customerDelta,
    required this.isGood,
    required this.why,
    required this.lesson,
    required this.alternative,
  });
  @override List<Object?> get props => [cashDelta, repDelta, isGood];
}

class GameEvent extends Equatable {
  final String id;
  final String title;
  final String situation;
  final String detail;
  final EventUrgency urgency;
  final EventCategory category;
  final List<EventChoice> choices;
  final List<EventOutcome> outcomes;
  final int blocksIgnored;

  const GameEvent({
    required this.id,
    required this.title,
    required this.situation,
    required this.detail,
    required this.urgency,
    required this.category,
    required this.choices,
    required this.outcomes,
    this.blocksIgnored = 0,
  });

  bool get isCritical => urgency == EventUrgency.critical;
  int get estimatedExtraCost => blocksIgnored * 25;

  GameEvent withIncrementedIgnore() => GameEvent(
    id: id, title: title, situation: situation, detail: detail,
    urgency: urgency, category: category, choices: choices, outcomes: outcomes,
    blocksIgnored: blocksIgnored + 1,
  );

  @override List<Object?> get props => [id, blocksIgnored];
}