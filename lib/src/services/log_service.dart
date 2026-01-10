import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/log_entry.dart';
import '../models/log_level.dart';
import 'log_storage.dart';

/// Main service for logging
class LogService {
  static final LogService _instance = LogService._internal();
  factory LogService() => _instance;
  LogService._internal();

  final _logController = StreamController<LogEntry>.broadcast();
  final _storage = LogStorage();
  
  String? _userId;
  String? _sessionId;
  bool _enableConsoleOutput = true;
  LogLevel _minimumLevel = LogLevel.verbose;
  int _maxStoredLogs = 10000;

  /// Stream of log entries
  Stream<LogEntry> get logStream => _logController.stream;

  /// Initialize the log service
  Future<void> initialize({
    String? userId,
    String? sessionId,
    bool enableConsoleOutput = true,
    LogLevel minimumLevel = LogLevel.verbose,
    int maxStoredLogs = 10000,
  }) async {
    _userId = userId;
    _sessionId = sessionId;
    _enableConsoleOutput = enableConsoleOutput;
    _minimumLevel = minimumLevel;
    _maxStoredLogs = maxStoredLogs;
    
    await _storage.initialize();
  }

  /// Set user ID for all future logs
  void setUserId(String? userId) {
    _userId = userId;
  }

  /// Set session ID for all future logs
  void setSessionId(String? sessionId) {
    _sessionId = sessionId;
  }

  /// Log a message with verbose level
  void verbose(String message, {String? tag, Map<String, dynamic>? metadata}) {
    _log(LogLevel.verbose, message, tag: tag, metadata: metadata);
  }

  /// Log a message with debug level
  void debug(String message, {String? tag, Map<String, dynamic>? metadata}) {
    _log(LogLevel.debug, message, tag: tag, metadata: metadata);
  }

  /// Log a message with info level
  void info(String message, {String? tag, Map<String, dynamic>? metadata}) {
    _log(LogLevel.info, message, tag: tag, metadata: metadata);
  }

  /// Log a message with warning level
  void warning(String message, {String? tag, Map<String, dynamic>? metadata}) {
    _log(LogLevel.warning, message, tag: tag, metadata: metadata);
  }

  /// Log a message with error level
  void error(
    String message, {
    String? tag,
    Map<String, dynamic>? metadata,
    Object? error,
    StackTrace? stackTrace,
  }) {
    _log(
      LogLevel.error,
      message,
      tag: tag,
      metadata: metadata,
      error: error,
      stackTrace: stackTrace,
    );
  }

  /// Log a message with fatal level
  void fatal(
    String message, {
    String? tag,
    Map<String, dynamic>? metadata,
    Object? error,
    StackTrace? stackTrace,
  }) {
    _log(
      LogLevel.fatal,
      message,
      tag: tag,
      metadata: metadata,
      error: error,
      stackTrace: stackTrace,
    );
  }

  /// Generic log method
  void log(
    LogLevel level,
    String message, {
    String? tag,
    Map<String, dynamic>? metadata,
    Object? error,
    StackTrace? stackTrace,
  }) {
    _log(level, message,
        tag: tag, metadata: metadata, error: error, stackTrace: stackTrace);
  }

  void _log(
    LogLevel level,
    String message, {
    String? tag,
    Map<String, dynamic>? metadata,
    Object? error,
    StackTrace? stackTrace,
  }) {
    // Check minimum level
    if (level.priority < _minimumLevel.priority) {
      return;
    }

    final entry = LogEntry(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      timestamp: DateTime.now(),
      level: level,
      message: message,
      tag: tag,
      metadata: metadata,
      stackTrace: stackTrace?.toString() ?? error?.toString(),
      userId: _userId,
      sessionId: _sessionId,
    );

    // Add to stream
    _logController.add(entry);

    // Store in storage
    _storage.addLog(entry, maxLogs: _maxStoredLogs);

    // Console output
    if (_enableConsoleOutput && kDebugMode) {
      debugPrint('[${level.displayName}] ${tag ?? ''} $message');
      if (error != null) {
        debugPrint('Error: $error');
      }
      if (stackTrace != null) {
        debugPrint('StackTrace: $stackTrace');
      }
    }
  }

  /// Get all stored logs
  Future<List<LogEntry>> getAllLogs() async {
    return await _storage.getAllLogs();
  }

  /// Clear all logs
  Future<void> clearLogs() async {
    await _storage.clearLogs();
  }

  /// Get logs count
  Future<int> getLogsCount() async {
    return await _storage.getLogsCount();
  }

  /// Dispose resources
  void dispose() {
    _logController.close();
  }
}
