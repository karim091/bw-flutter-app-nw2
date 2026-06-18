import '../entities/game_event.dart';

abstract class EventRepository {
  /// Active events the player must deal with.
  Future<List<GameEvent>> getEventQueue(String businessId);

  /// Remove resolved event from queue.
  Future<void> removeEvent(String businessId, String eventId);

  /// Age all events (called on time-block advance).
  Future<void> ageAllEvents(String businessId);

  /// Push a new event onto the queue.
  Future<void> addEvent(String businessId, GameEvent event);
}