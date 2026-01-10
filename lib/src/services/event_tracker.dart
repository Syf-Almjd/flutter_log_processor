import 'dart:async';
import '../models/event_entry.dart';
import 'log_storage.dart';

/// Service for tracking events
class EventTracker {
  static final EventTracker _instance = EventTracker._internal();
  factory EventTracker() => _instance;
  EventTracker._internal();

  final _eventController = StreamController<EventEntry>.broadcast();
  final _storage = LogStorage();
  final _timedEvents = <String, DateTime>{};

  String? _userId;
  String? _sessionId;

  /// Stream of event entries
  Stream<EventEntry> get eventStream => _eventController.stream;

  /// Initialize the event tracker
  Future<void> initialize({
    String? userId,
    String? sessionId,
  }) async {
    _userId = userId;
    _sessionId = sessionId;
    await _storage.initialize();
  }

  /// Set user ID for all future events
  void setUserId(String? userId) {
    _userId = userId;
  }

  /// Set session ID for all future events
  void setSessionId(String? sessionId) {
    _sessionId = sessionId;
  }

  /// Track an event
  void track(
    String eventName, {
    String? category,
    Map<String, dynamic>? properties,
  }) {
    final entry = EventEntry(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      timestamp: DateTime.now(),
      eventName: eventName,
      category: category,
      properties: properties,
      userId: _userId,
      sessionId: _sessionId,
    );

    _eventController.add(entry);
    _storage.addEvent(entry);
  }

  /// Start a timed event
  void startTimedEvent(String eventName) {
    _timedEvents[eventName] = DateTime.now();
  }

  /// End a timed event and track it
  void endTimedEvent(
    String eventName, {
    String? category,
    Map<String, dynamic>? properties,
  }) {
    final startTime = _timedEvents.remove(eventName);
    if (startTime == null) {
      return;
    }

    final duration = DateTime.now().difference(startTime);
    
    final entry = EventEntry(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      timestamp: DateTime.now(),
      eventName: eventName,
      category: category,
      properties: properties,
      userId: _userId,
      sessionId: _sessionId,
      duration: duration,
    );

    _eventController.add(entry);
    _storage.addEvent(entry);
  }

  /// Track screen view
  void trackScreenView(String screenName, {Map<String, dynamic>? properties}) {
    track(
      'screen_view',
      category: 'navigation',
      properties: {
        'screen_name': screenName,
        ...?properties,
      },
    );
  }

  /// Track button click
  void trackButtonClick(String buttonName, {Map<String, dynamic>? properties}) {
    track(
      'button_click',
      category: 'interaction',
      properties: {
        'button_name': buttonName,
        ...?properties,
      },
    );
  }

  /// Get all stored events
  Future<List<EventEntry>> getAllEvents() async {
    return await _storage.getAllEvents();
  }

  /// Clear all events
  Future<void> clearEvents() async {
    await _storage.clearEvents();
  }

  /// Dispose resources
  void dispose() {
    _eventController.close();
    _timedEvents.clear();
  }
}
