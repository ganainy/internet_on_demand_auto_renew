/// Repository interface for managing renewal events.
///
/// Defines the contract for persisting and retrieving renewal events.
/// Implementations should handle local storage (e.g., Hive).
library;

import '../entities/renewal_event.dart';

/// Abstract repository for renewal event persistence.
abstract class RenewalRepository {
  /// Saves a new renewal event.
  Future<void> saveEvent(RenewalEvent event);

  /// Retrieves all events, optionally limited.
  /// Events are returned in reverse chronological order (newest first).
  Future<List<RenewalEvent>> getEvents({int limit = 100});

  /// Retrieves events by trigger type.
  Future<List<RenewalEvent>> getEventsByTrigger(
    RenewalTrigger trigger, {
    int limit = 50,
  });

  /// Retrieves events by outcome.
  Future<List<RenewalEvent>> getEventsByOutcome(
    EventOutcome outcome, {
    int limit = 50,
  });

  /// Clears all stored events.
  Future<void> clearEvents();

  /// Returns a stream of events for reactive UI updates.
  Stream<List<RenewalEvent>> watchEvents();

  /// Returns the count of successful renewal events.
  Future<int> getSuccessCount();

  /// Returns the most recent event, if any.
  Future<RenewalEvent?> getLatestEvent();
}
