# Integration Guide

This guide will help you integrate Flutter Log Processor into your existing Flutter application.

## Step 1: Installation

Add the dependency to your `pubspec.yaml`:

```yaml
dependencies:
  flutter_log_processor: ^1.0.0
```

Run:
```bash
flutter pub get
```

## Step 2: Initialize in main.dart

Update your `main.dart` file:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_log_processor/flutter_log_processor.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize logging
  await LogService().initialize(
    enableConsoleOutput: true,
    minimumLevel: LogLevel.debug, // Use LogLevel.info in production
    maxStoredLogs: 5000,
  );
  
  // Initialize event tracking
  await EventTracker().initialize();
  
  runApp(MyApp());
}
```

## Step 3: Add Logging Throughout Your App

### In Your Widgets

```dart
class MyWidget extends StatefulWidget {
  @override
  void initState() {
    super.initState();
    LogService().debug('MyWidget initialized', tag: 'Widgets');
    EventTracker().trackScreenView('MyWidget');
  }
  
  void _handleButtonPress() {
    LogService().info('Button pressed', tag: 'UserAction');
    EventTracker().trackButtonClick('my_button');
    
    // Your existing code...
  }
}
```

### In Your Services

```dart
class ApiService {
  Future<dynamic> fetchData() async {
    LogService().debug('Fetching data from API', tag: 'API');
    EventTracker().startTimedEvent('api_fetch');
    
    try {
      final response = await http.get(url);
      
      LogService().info('Data fetched successfully', 
        tag: 'API',
        metadata: {'status_code': response.statusCode},
      );
      
      EventTracker().endTimedEvent('api_fetch', 
        category: 'network',
        properties: {'success': true},
      );
      
      return response.data;
    } catch (e, stackTrace) {
      LogService().error('Failed to fetch data', 
        tag: 'API',
        error: e,
        stackTrace: stackTrace,
      );
      
      EventTracker().endTimedEvent('api_fetch', 
        category: 'network',
        properties: {'success': false, 'error': e.toString()},
      );
      
      rethrow;
    }
  }
}
```

### In Error Handlers

```dart
void main() {
  // ... initialization ...
  
  // Catch Flutter errors
  FlutterError.onError = (details) {
    LogService().fatal(
      'Flutter Error: ${details.exceptionAsString()}',
      tag: 'FlutterError',
      stackTrace: details.stack,
    );
    
    // Your existing error handling...
  };
  
  runApp(MyApp());
}
```

## Step 4: Add Dashboard Access

Add a way for users (or developers) to access the dashboard:

```dart
// Option 1: Add to debug menu
if (kDebugMode) {
  IconButton(
    icon: Icon(Icons.bug_report),
    onPressed: () {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => LogDashboard()),
      );
    },
  )
}

// Option 2: Secret gesture (e.g., triple tap)
GestureDetector(
  onTap: () {
    _tapCount++;
    if (_tapCount >= 3) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => LogDashboard()),
      );
      _tapCount = 0;
    }
  },
  child: YourWidget(),
)

// Option 3: Settings page
ListTile(
  leading: Icon(Icons.analytics),
  title: Text('View Logs'),
  onTap: () {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => LogDashboard()),
    );
  },
)
```

## Step 5: User and Session Tracking

Track users and sessions:

```dart
// When user logs in
void onUserLogin(String userId) {
  LogService().setUserId(userId);
  EventTracker().setUserId(userId);
  
  LogService().info('User logged in', tag: 'Auth');
  EventTracker().track('user_login', category: 'auth');
}

// Generate session ID at app start
void initializeSession() {
  final sessionId = 'session_${DateTime.now().millisecondsSinceEpoch}';
  LogService().setSessionId(sessionId);
  EventTracker().setSessionId(sessionId);
}
```

## Step 6: Production Considerations

### Adjust Log Levels for Production

```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await LogService().initialize(
    enableConsoleOutput: kDebugMode, // Only in debug mode
    minimumLevel: kDebugMode ? LogLevel.debug : LogLevel.warning, // Less verbose in production
    maxStoredLogs: kDebugMode ? 10000 : 1000, // Fewer logs in production
  );
  
  runApp(MyApp());
}
```

### Periodic Cleanup

```dart
// Clear old logs periodically (e.g., once a week)
void cleanupOldLogs() async {
  final logs = await LogService().getAllLogs();
  final oneWeekAgo = DateTime.now().subtract(Duration(days: 7));
  
  if (logs.isNotEmpty && logs.first.timestamp.isBefore(oneWeekAgo)) {
    await LogService().clearLogs();
    LogService().info('Cleared old logs', tag: 'Maintenance');
  }
}
```

### Export for Support

```dart
// Allow users to export logs for support tickets
void exportLogsForSupport() async {
  final logs = await LogService().getAllLogs();
  final json = LogExporter.exportLogsAsJson(logs);
  
  // Share via email, file picker, etc.
  Share.share(json, subject: 'App Logs');
}
```

## Advanced Features

### Custom Filtering

```dart
// Get only errors from the last hour
Future<List<LogEntry>> getRecentErrors() async {
  final logs = await LogService().getAllLogs();
  final filter = LogFilter(
    levels: {LogLevel.error, LogLevel.fatal},
    startDate: DateTime.now().subtract(Duration(hours: 1)),
  );
  
  return logs.where((log) => filter.matches(log)).toList();
}
```

### Analytics Integration

```dart
// Send critical errors to your analytics service
void _setupErrorReporting() {
  LogService().logStream.listen((log) {
    if (log.level == LogLevel.fatal || log.level == LogLevel.error) {
      // Send to Firebase, Sentry, etc.
      Analytics.logError(log.message, log.metadata);
    }
  });
}
```

### Performance Monitoring

```dart
// Track performance of operations
Future<T> trackPerformance<T>(
  String operationName,
  Future<T> Function() operation,
) async {
  EventTracker().startTimedEvent(operationName);
  
  try {
    final result = await operation();
    EventTracker().endTimedEvent(operationName, 
      category: 'performance',
      properties: {'success': true},
    );
    return result;
  } catch (e) {
    EventTracker().endTimedEvent(operationName, 
      category: 'performance',
      properties: {'success': false},
    );
    rethrow;
  }
}

// Usage
final data = await trackPerformance('load_user_data', () async {
  return await apiService.getUserData();
});
```

## Testing

### In Tests

```dart
void main() {
  setUp(() async {
    await LogService().initialize();
    await EventTracker().initialize();
  });
  
  tearDown(() async {
    await LogService().clearLogs();
    await EventTracker().clearEvents();
  });
  
  test('should log errors', () async {
    LogService().error('Test error', tag: 'Test');
    
    final logs = await LogService().getAllLogs();
    expect(logs.length, 1);
    expect(logs.first.message, 'Test error');
  });
}
```

## Troubleshooting

### Logs not persisting
- Ensure `initialize()` is called before any logging
- Check that `WidgetsFlutterBinding.ensureInitialized()` is called first

### Dashboard not showing logs
- Call `getAllLogs()` to verify logs are being stored
- Ensure filters are not hiding your logs

### Performance issues
- Reduce `maxStoredLogs` if storing too many logs
- Increase `minimumLevel` to reduce log volume
- Disable console output in production

## Best Practices

1. ✅ **Initialize early** - In `main()` before `runApp()`
2. ✅ **Use appropriate levels** - Debug for development, Info for important events, Error for failures
3. ✅ **Add tags** - Organize logs by feature/module
4. ✅ **Include metadata** - Add context for debugging
5. ✅ **Track user flows** - Use timed events for complete journeys
6. ✅ **Clean up regularly** - Don't let logs grow unbounded
7. ✅ **Test log integration** - Verify critical paths are logged
8. ✅ **Use in production** - But with appropriate log levels

Happy logging! 🎉
