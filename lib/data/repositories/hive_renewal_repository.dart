/// Hive implementation of RenewalRepository.
///
/// Persists renewal events locally using Hive database.
library;

import 'dart:async';

import 'package:hive_flutter/hive_flutter.dart';

import '../../domain/entities/renewal_event.dart';
import '../../domain/repositories/renewal_repository.dart';

/// Hive-based implementation of [RenewalRepository].
class HiveRenewalRepository implements RenewalRepository {
  static const String _boxName = 'renewal_events';

  Box<RenewalEvent>? _box;
  final StreamController<List<RenewalEvent>> _eventsController =
      StreamController<List<RenewalEvent>>.broadcast();

  /// Initializes the repository by opening the Hive box.
  Future<void> init() async {
    _box = await Hive.openBox<RenewalEvent>(_boxName);
    _emitEvents();
  }

  Box<RenewalEvent> get _safeBox {
    if (_box == null) {
      throw StateError(
        'HiveRenewalRepository not initialized. Call init() first.',
      );
    }
    return _box!;
  }

  void _emitEvents() {
    final events = _safeBox.values.toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    _eventsController.add(events);
  }

  @override
  Future<void> saveEvent(RenewalEvent event) async {
    await _safeBox.put(event.id, event);
    _emitEvents();
  }

  @override
  Future<List<RenewalEvent>> getEvents({int limit = 100}) async {
    final events = _safeBox.values.toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return events.take(limit).toList();
  }

  @override
  Future<List<RenewalEvent>> getEventsByTrigger(
    RenewalTrigger trigger, {
    int limit = 50,
  }) async {
    final events = _safeBox.values.where((e) => e.trigger == trigger).toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return events.take(limit).toList();
  }

  @override
  Future<List<RenewalEvent>> getEventsByOutcome(
    EventOutcome outcome, {
    int limit = 50,
  }) async {
    final events = _safeBox.values.where((e) => e.outcome == outcome).toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return events.take(limit).toList();
  }

  @override
  Future<void> clearEvents() async {
    await _safeBox.clear();
    _emitEvents();
  }

  @override
  Stream<List<RenewalEvent>> watchEvents() {
    // Create a stream that immediately emits current events, then continues with updates
    return Stream.multi((controller) {
      // Immediately emit current state to new subscribers
      final events = _safeBox.values.toList()
        ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
      controller.add(events);

      // Forward future updates
      final subscription = _eventsController.stream.listen(
        controller.add,
        onError: controller.addError,
        onDone: controller.close,
      );

      controller.onCancel = () => subscription.cancel();
    });
  }

  @override
  Future<int> getSuccessCount() async {
    return _safeBox.values
        .where((e) => e.outcome == EventOutcome.success)
        .length;
  }

  @override
  Future<RenewalEvent?> getLatestEvent() async {
    if (_safeBox.isEmpty) return null;
    final events = _safeBox.values.toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return events.first;
  }

  /// Closes the repository and releases resources.
  Future<void> dispose() async {
    await _eventsController.close();
    await _box?.close();
  }
}
