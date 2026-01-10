import '../models/log_entry.dart';
import '../models/log_level.dart';
import '../models/event_entry.dart';

/// Statistics for logs
class LogStatistics {
  final int totalLogs;
  final Map<LogLevel, int> logsByLevel;
  final Map<String, int> logsByTag;
  final DateTime? firstLogTime;
  final DateTime? lastLogTime;
  final int errorsCount;
  final int warningsCount;

  LogStatistics({
    required this.totalLogs,
    required this.logsByLevel,
    required this.logsByTag,
    this.firstLogTime,
    this.lastLogTime,
    required this.errorsCount,
    required this.warningsCount,
  });
}

/// Statistics for events
class EventStatistics {
  final int totalEvents;
  final Map<String, int> eventsByName;
  final Map<String, int> eventsByCategory;
  final DateTime? firstEventTime;
  final DateTime? lastEventTime;
  final Duration? averageDuration;

  EventStatistics({
    required this.totalEvents,
    required this.eventsByName,
    required this.eventsByCategory,
    this.firstEventTime,
    this.lastEventTime,
    this.averageDuration,
  });
}

/// Service for processing and analyzing logs
class LogProcessor {
  /// Process logs and generate statistics
  static LogStatistics processLogs(List<LogEntry> logs) {
    if (logs.isEmpty) {
      return LogStatistics(
        totalLogs: 0,
        logsByLevel: {},
        logsByTag: {},
        errorsCount: 0,
        warningsCount: 0,
      );
    }

    final logsByLevel = <LogLevel, int>{};
    final logsByTag = <String, int>{};
    int errorsCount = 0;
    int warningsCount = 0;

    for (final log in logs) {
      // Count by level
      logsByLevel[log.level] = (logsByLevel[log.level] ?? 0) + 1;

      // Count by tag
      if (log.tag != null) {
        logsByTag[log.tag!] = (logsByTag[log.tag!] ?? 0) + 1;
      }

      // Count errors and warnings
      if (log.level == LogLevel.error || log.level == LogLevel.fatal) {
        errorsCount++;
      } else if (log.level == LogLevel.warning) {
        warningsCount++;
      }
    }

    return LogStatistics(
      totalLogs: logs.length,
      logsByLevel: logsByLevel,
      logsByTag: logsByTag,
      firstLogTime: logs.first.timestamp,
      lastLogTime: logs.last.timestamp,
      errorsCount: errorsCount,
      warningsCount: warningsCount,
    );
  }

  /// Process events and generate statistics
  static EventStatistics processEvents(List<EventEntry> events) {
    if (events.isEmpty) {
      return EventStatistics(
        totalEvents: 0,
        eventsByName: {},
        eventsByCategory: {},
      );
    }

    final eventsByName = <String, int>{};
    final eventsByCategory = <String, int>{};
    final durations = <Duration>[];

    for (final event in events) {
      // Count by name
      eventsByName[event.eventName] = (eventsByName[event.eventName] ?? 0) + 1;

      // Count by category
      if (event.category != null) {
        eventsByCategory[event.category!] =
            (eventsByCategory[event.category!] ?? 0) + 1;
      }

      // Collect durations
      if (event.duration != null) {
        durations.add(event.duration!);
      }
    }

    // Calculate average duration
    Duration? averageDuration;
    if (durations.isNotEmpty) {
      final totalMs = durations.fold<int>(
        0,
        (sum, duration) => sum + duration.inMilliseconds,
      );
      averageDuration = Duration(milliseconds: totalMs ~/ durations.length);
    }

    return EventStatistics(
      totalEvents: events.length,
      eventsByName: eventsByName,
      eventsByCategory: eventsByCategory,
      firstEventTime: events.first.timestamp,
      lastEventTime: events.last.timestamp,
      averageDuration: averageDuration,
    );
  }

  /// Find patterns in logs (e.g., repeated errors)
  static List<String> findPatterns(List<LogEntry> logs) {
    final patterns = <String>[];
    final messageCount = <String, int>{};

    for (final log in logs) {
      if (log.level == LogLevel.error || log.level == LogLevel.warning) {
        messageCount[log.message] = (messageCount[log.message] ?? 0) + 1;
      }
    }

    // Find messages that appear more than 3 times
    messageCount.forEach((message, count) {
      if (count > 3) {
        patterns.add('Repeated ${count}x: $message');
      }
    });

    return patterns;
  }

  /// Get logs grouped by time periods
  static Map<String, List<LogEntry>> groupLogsByPeriod(
    List<LogEntry> logs,
    Duration period,
  ) {
    final grouped = <String, List<LogEntry>>{};

    for (final log in logs) {
      final periodKey = _getPeriodKey(log.timestamp, period);
      grouped.putIfAbsent(periodKey, () => []).add(log);
    }

    return grouped;
  }

  static String _getPeriodKey(DateTime timestamp, Duration period) {
    if (period.inHours >= 24) {
      return '${timestamp.year}-${timestamp.month.toString().padLeft(2, '0')}-${timestamp.day.toString().padLeft(2, '0')}';
    } else if (period.inMinutes >= 60) {
      return '${timestamp.year}-${timestamp.month.toString().padLeft(2, '0')}-${timestamp.day.toString().padLeft(2, '0')} ${timestamp.hour.toString().padLeft(2, '0')}:00';
    } else {
      return '${timestamp.year}-${timestamp.month.toString().padLeft(2, '0')}-${timestamp.day.toString().padLeft(2, '0')} ${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')}';
    }
  }
}
