import 'log_level.dart';
import 'log_entry.dart';

/// Filter configuration for logs
class LogFilter {
  final Set<LogLevel>? levels;
  final String? searchQuery;
  final String? tag;
  final DateTime? startDate;
  final DateTime? endDate;
  final String? userId;
  final String? sessionId;

  const LogFilter({
    this.levels,
    this.searchQuery,
    this.tag,
    this.startDate,
    this.endDate,
    this.userId,
    this.sessionId,
  });

  /// Check if a log entry matches this filter
  bool matches(LogEntry entry) {
    // Check log level
    if (levels != null && !levels!.contains(entry.level)) {
      return false;
    }

    // Check search query
    if (searchQuery != null && searchQuery!.isNotEmpty) {
      final query = searchQuery!.toLowerCase();
      if (!entry.message.toLowerCase().contains(query) &&
          (entry.tag == null || !entry.tag!.toLowerCase().contains(query))) {
        return false;
      }
    }

    // Check tag
    if (tag != null && entry.tag != tag) {
      return false;
    }

    // Check date range
    if (startDate != null && entry.timestamp.isBefore(startDate!)) {
      return false;
    }
    if (endDate != null && entry.timestamp.isAfter(endDate!)) {
      return false;
    }

    // Check user ID
    if (userId != null && entry.userId != userId) {
      return false;
    }

    // Check session ID
    if (sessionId != null && entry.sessionId != sessionId) {
      return false;
    }

    return true;
  }

  /// Create a copy with updated fields
  LogFilter copyWith({
    Set<LogLevel>? levels,
    String? searchQuery,
    String? tag,
    DateTime? startDate,
    DateTime? endDate,
    String? userId,
    String? sessionId,
  }) {
    return LogFilter(
      levels: levels ?? this.levels,
      searchQuery: searchQuery ?? this.searchQuery,
      tag: tag ?? this.tag,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      userId: userId ?? this.userId,
      sessionId: sessionId ?? this.sessionId,
    );
  }
}
