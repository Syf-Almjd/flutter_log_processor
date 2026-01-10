import 'dart:convert';
import '../models/log_entry.dart';
import '../models/event_entry.dart';
import 'log_formatter.dart';

/// Exporter for logs and events
class LogExporter {
  /// Export logs as JSON
  static String exportLogsAsJson(List<LogEntry> logs) {
    final jsonList = logs.map((log) => log.toJson()).toList();
    return const JsonEncoder.withIndent('  ').convert(jsonList);
  }

  /// Export events as JSON
  static String exportEventsAsJson(List<EventEntry> events) {
    final jsonList = events.map((event) => event.toJson()).toList();
    return const JsonEncoder.withIndent('  ').convert(jsonList);
  }

  /// Export logs as CSV
  static String exportLogsAsCsv(List<LogEntry> logs) {
    if (logs.isEmpty) return '';

    final buffer = StringBuffer();
    
    // Header
    buffer.writeln('Timestamp,Level,Message,Tag,User ID,Session ID');
    
    // Rows
    for (final log in logs) {
      buffer.write('"${log.timestamp.toIso8601String()}",');
      buffer.write('"${log.level.displayName}",');
      buffer.write('"${_escapeCsv(log.message)}",');
      buffer.write('"${log.tag ?? ''}",');
      buffer.write('"${log.userId ?? ''}",');
      buffer.writeln('"${log.sessionId ?? ''}"');
    }
    
    return buffer.toString();
  }

  /// Export events as CSV
  static String exportEventsAsCsv(List<EventEntry> events) {
    if (events.isEmpty) return '';

    final buffer = StringBuffer();
    
    // Header
    buffer.writeln('Timestamp,Event Name,Category,Duration (ms),User ID,Session ID');
    
    // Rows
    for (final event in events) {
      buffer.write('"${event.timestamp.toIso8601String()}",');
      buffer.write('"${_escapeCsv(event.eventName)}",');
      buffer.write('"${event.category ?? ''}",');
      buffer.write('"${event.duration?.inMilliseconds ?? ''}",');
      buffer.write('"${event.userId ?? ''}",');
      buffer.writeln('"${event.sessionId ?? ''}"');
    }
    
    return buffer.toString();
  }

  /// Export logs as plain text
  static String exportLogsAsText(List<LogEntry> logs) {
    return logs.map((log) => LogFormatter.format(log, includeMetadata: true)).join('\n');
  }

  /// Export logs as detailed text
  static String exportLogsAsDetailedText(List<LogEntry> logs) {
    return logs.map((log) => LogFormatter.formatDetailed(log)).join('\n\n');
  }

  static String _escapeCsv(String value) {
    return value.replaceAll('"', '""');
  }
}
