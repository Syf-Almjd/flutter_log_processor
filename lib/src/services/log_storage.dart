import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/log_entry.dart';
import '../models/event_entry.dart';

/// Storage service for logs and events
class LogStorage {
  static const String _logsKey = 'flutter_log_processor_logs';
  static const String _eventsKey = 'flutter_log_processor_events';

  SharedPreferences? _prefs;

  /// Initialize storage
  Future<void> initialize() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  /// Add a log entry
  Future<void> addLog(LogEntry entry, {int maxLogs = 10000}) async {
    await initialize();
    
    final logs = await getAllLogs();
    logs.add(entry);

    // Keep only the most recent logs
    if (logs.length > maxLogs) {
      logs.removeRange(0, logs.length - maxLogs);
    }

    final jsonList = logs.map((log) => log.toJson()).toList();
    await _prefs!.setString(_logsKey, jsonEncode(jsonList));
  }

  /// Get all logs
  Future<List<LogEntry>> getAllLogs() async {
    await initialize();
    
    final jsonString = _prefs!.getString(_logsKey);
    if (jsonString == null) {
      return [];
    }

    try {
      final jsonList = jsonDecode(jsonString) as List;
      return jsonList
          .map((json) => LogEntry.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      return [];
    }
  }

  /// Clear all logs
  Future<void> clearLogs() async {
    await initialize();
    await _prefs!.remove(_logsKey);
  }

  /// Get logs count
  Future<int> getLogsCount() async {
    final logs = await getAllLogs();
    return logs.length;
  }

  /// Add an event entry
  Future<void> addEvent(EventEntry entry, {int maxEvents = 10000}) async {
    await initialize();
    
    final events = await getAllEvents();
    events.add(entry);

    // Keep only the most recent events
    if (events.length > maxEvents) {
      events.removeRange(0, events.length - maxEvents);
    }

    final jsonList = events.map((event) => event.toJson()).toList();
    await _prefs!.setString(_eventsKey, jsonEncode(jsonList));
  }

  /// Get all events
  Future<List<EventEntry>> getAllEvents() async {
    await initialize();
    
    final jsonString = _prefs!.getString(_eventsKey);
    if (jsonString == null) {
      return [];
    }

    try {
      final jsonList = jsonDecode(jsonString) as List;
      return jsonList
          .map((json) => EventEntry.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      return [];
    }
  }

  /// Clear all events
  Future<void> clearEvents() async {
    await initialize();
    await _prefs!.remove(_eventsKey);
  }

  /// Clear all data
  Future<void> clearAll() async {
    await clearLogs();
    await clearEvents();
  }
}
