import 'package:flutter/material.dart';

/// Log level enumeration
enum LogLevel {
  verbose,
  debug,
  info,
  warning,
  error,
  fatal;

  /// Get display name for the log level
  String get displayName {
    switch (this) {
      case LogLevel.verbose:
        return 'Verbose';
      case LogLevel.debug:
        return 'Debug';
      case LogLevel.info:
        return 'Info';
      case LogLevel.warning:
        return 'Warning';
      case LogLevel.error:
        return 'Error';
      case LogLevel.fatal:
        return 'Fatal';
    }
  }

  /// Get color associated with log level
  Color get color {
    switch (this) {
      case LogLevel.verbose:
        return Colors.grey;
      case LogLevel.debug:
        return Colors.blue;
      case LogLevel.info:
        return Colors.green;
      case LogLevel.warning:
        return Colors.orange;
      case LogLevel.error:
        return Colors.red;
      case LogLevel.fatal:
        return Colors.purple;
    }
  }

  /// Get icon for log level
  IconData get icon {
    switch (this) {
      case LogLevel.verbose:
        return Icons.text_snippet;
      case LogLevel.debug:
        return Icons.bug_report;
      case LogLevel.info:
        return Icons.info;
      case LogLevel.warning:
        return Icons.warning;
      case LogLevel.error:
        return Icons.error;
      case LogLevel.fatal:
        return Icons.dangerous;
    }
  }

  /// Get priority number (higher = more severe)
  int get priority {
    switch (this) {
      case LogLevel.verbose:
        return 0;
      case LogLevel.debug:
        return 1;
      case LogLevel.info:
        return 2;
      case LogLevel.warning:
        return 3;
      case LogLevel.error:
        return 4;
      case LogLevel.fatal:
        return 5;
    }
  }
}
