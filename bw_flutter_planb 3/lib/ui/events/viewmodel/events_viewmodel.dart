import 'package:flutter/foundation.dart';
import '../../../domain/entities/business.dart';
import '../../../domain/entities/game_event.dart';
import '../../../domain/repositories/business_repository.dart';
import '../../../data/services/remote/api_service.dart';

// Seed events — in production these come from bw-event-service API
// and are cached locally after first load
const _seedEvents = [
  GameEvent(
    id: 'machine-failure-01',
    title: 'Espresso Machine Failure',
    situation: 'Your espresso machine shut down mid-morning rush.',
    detail: 'A repair technician is available for \$380. Every block you wait costs ~\$80 in lost sales.',
    urgency: EventUrgency.critical,
    category: EventCategory.machine,
    choices: [
      EventChoice(label: 'Call technician', description: 'Pay \$380 now — machine back in 2 hours'),
      EventChoice(label: 'Rent replacement', description: '\$150 rental — survive the day'),
      EventChoice(label: 'Push filter coffee', description: 'Lose ~40% revenue, keep doors open'),
    ],
    outcomes: [
      EventOutcome(cashDelta: -380, repDelta: 5, customerDelta: 0, isGood: true,
        why: 'Quick fix preserved peak hour revenue. Customers barely noticed.',
        lesson: 'Decisive action under pressure minimizes the total damage.',
        alternative: 'A rental would have saved \$230 with similar reputation recovery.'),
      EventOutcome(cashDelta: -150, repDelta: 2, customerDelta: -5, isGood: true,
        why: 'You stayed open and kept some revenue flowing at lower cost.',
        lesson: 'Surviving the rush matters more than the cheapest fix.',
        alternative: 'Next time, budget 2x repair cost as an emergency reserve.'),
      EventOutcome(cashDelta: -180, repDelta: -6, customerDelta: -12, isGood: false,
        why: 'Wait times doubled. Reviews hit hard. 3 regulars didn't come back.',
        lesson: 'Saving money on a broken machine costs more in lost customers.',
        alternative: 'Even the rental was better — speed matters in a crisis.'),
    ],
  ),
];

class EventsUiState {
  final List<GameEvent> urgentEvents;
  final bool isLoading;
  final String? error;
  final GameEvent? activeEvent;  // Event with card expanded for resolution

  const EventsUiState({
    this.urgentEvents = const [],
    this.isLoading = false,
    this.error,
    this.activeEvent,
  });

  int get totalBadgeCount => urgentEvents.length;
  bool get hasActiveEvent => activeEvent != null;

  EventsUiState copyWith({
    List<GameEvent>? urgentEvents,
    bool? isLoading,
    String? error,
    GameEvent? activeEvent,
  }) => EventsUiState(
    urgentEvents: urgentEvents ?? this.urgentEvents,
    isLoading: isLoading ?? this.isLoading,
    error: error,
    activeEvent: activeEvent ?? this.activeEvent,
  );
}

class EventsViewModel extends ChangeNotifier {
  final BusinessRepository _businessRepo;
  final ApiService _api;

  EventsUiState _state = const EventsUiState(isLoading: true);
  EventsUiState get state => _state;

  // Last resolved outcome — shown in outcome card
  EventOutcome? lastOutcome;
  String? lastEventTitle;
  int? lastChoiceIndex;

  EventsViewModel({
    required BusinessRepository businessRepo,
    required ApiService apiService,
  })  : _businessRepo = businessRepo,
        _api = apiService {
    _loadEvents();
  }

  void _loadEvents() {
    // Phase 1: use seed events; Phase 2: fetch from API + cache locally
    _state = EventsUiState(urgentEvents: _seedEvents, isLoading: false);
    notifyListeners();
  }

  // ── Commands ─────────────────────────────────────────────────

  void openEvent(GameEvent event) {
    _state = _state.copyWith(activeEvent: event);
    notifyListeners();
  }

  void dismissEvent() {
    _state = EventsUiState(urgentEvents: _state.urgentEvents);
    notifyListeners();
  }

  /// Player resolves an event — applies outcome to business
  Future<void> resolveEvent(GameEvent event, int choiceIndex) async {
    final outcome = event.outcomes[choiceIndex];
    lastOutcome = outcome;
    lastEventTitle = event.title;
    lastChoiceIndex = choiceIndex;

    // Apply outcome locally immediately
    final biz = await _businessRepo.getBusiness();
    if (biz != null) {
      final updated = biz.copyWith(
        cash: biz.cash + outcome.cashDelta,
        reputation: (biz.reputation + outcome.repDelta).clamp(0, 100),
        customersToday: biz.customersToday + outcome.customerDelta,
        xp: biz.xp + (outcome.isGood ? 10 : 5),
      );
      await _businessRepo.saveBusiness(updated);
    }

    // Remove event from queue
    final remaining = _state.urgentEvents
        .where((e) => e.id != event.id)
        .toList();
    _state = EventsUiState(urgentEvents: remaining);
    notifyListeners();

    // Fire API call in background for richer AI narration (non-blocking)
    if (biz != null) {
      _api.simulateEvent(
        eventId: event.id,
        choiceIndex: choiceIndex,
        businessType: biz.type.name,
        reputation: biz.reputation,
        dayNumber: biz.dayNumber,
      );
    }
  }
}