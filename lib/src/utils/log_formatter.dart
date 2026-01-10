import 'package:intl/intl.dart';
import '../models/log_entry.dart';

/// Formatter for log entries
class LogFormatter {
  static final _dateFormatter = DateFormat('yyyy-MM-dd HH:mm:ss.SSS');
  static final _timeFormatter = DateFormat('HH:mm:ss.SSS');

  /// Format log entry as a string
  static String format(LogEntry entry, {bool includeMetadata = false}) {
    final buffer = StringBuffer();
    
    buffer.write('[${entry.level.displayName.toUpperCase()}] ');
    buffer.write('${_timeFormatter.format(entry.timestamp)} ');
    
    if (entry.tag != null) {
      buffer.write('[${entry.tag}] ');
    }
    
    buffer.write(entry.message);
    
    if (includeMetadata && entry.metadata != null) {
      buffer.write('\nMetadata: ${entry.metadata}');
    }
    
    if (entry.stackTrace != null) {
      buffer.write('\nStackTrace: ${entry.stackTrace}');
    }
    
    return buffer.toString();
  }

  /// Format log entry as detailed string
  static String formatDetailed(LogEntry entry) {
    final buffer = StringBuffer();
    
    buffer.writeln('═══════════════════════════════════════');
    buffer.writeln('Level: ${entry.level.displayName}');
    buffer.writeln('Time: ${_dateFormatter.format(entry.timestamp)}');
    
    if (entry.tag != null) {
      buffer.writeln('Tag: ${entry.tag}');
    }
    
    if (entry.userId != null) {
      buffer.writeln('User ID: ${entry.userId}');
    }
    
    if (entry.sessionId != null) {
      buffer.writeln('Session ID: ${entry.sessionId}');
    }
    
    buffer.writeln('─────────────────────────────────────');
    buffer.writeln('Message:');
    buffer.writeln(entry.message);
    
    if (entry.metadata != null && entry.metadata!.isNotEmpty) {
      buffer.writeln('─────────────────────────────────────');
      buffer.writeln('Metadata:');
      entry.metadata!.forEach((key, value) {
        buffer.writeln('  $key: $value');
      });
    }
    
    if (entry.stackTrace != null) {
      buffer.writeln('─────────────────────────────────────');
      buffer.writeln('Stack Trace:');
      buffer.writeln(entry.stackTrace);
    }
    
    buffer.writeln('═══════════════════════════════════════');
    
    return buffer.toString();
  }

  /// Format timestamp
  static String formatTimestamp(DateTime timestamp, {bool includeDate = true}) {
    return includeDate
        ? _dateFormatter.format(timestamp)
        : _timeFormatter.format(timestamp);
  }

  /// Format duration
  static String formatDuration(Duration duration) {
    if (duration.inDays > 0) {
      return '${duration.inDays}d ${duration.inHours % 24}h';
    } else if (duration.inHours > 0) {
      return '${duration.inHours}h ${duration.inMinutes % 60}m';
    } else if (duration.inMinutes > 0) {
      return '${duration.inMinutes}m ${duration.inSeconds % 60}s';
    } else if (duration.inSeconds > 0) {
      return '${duration.inSeconds}s';
    } else {
      return '${duration.inMilliseconds}ms';
    }
  }
}
