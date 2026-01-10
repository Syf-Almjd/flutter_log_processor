# 📋 Flutter Log Processor - Quick Reference Card

## 🚀 Installation & Setup

```dart
// 1. Add to pubspec.yaml
dependencies:
  flutter_log_processor: ^1.0.0

// 2. Initialize in main()
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LogService().initialize();
  await EventTracker().initialize();
  runApp(MyApp());
}
```

## 📝 Logging Quick Reference

### Basic Logging
```dart
LogService().verbose('Verbose message');
LogService().debug('Debug message');
LogService().info('Info message');
LogService().warning('Warning message');
LogService().error('Error message');
LogService().fatal('Fatal message');
```

### Logging with Tags
```dart
LogService().info('User logged in', tag: 'Auth');
LogService().error('API failed', tag: 'Network');
LogService().debug('Cache hit', tag: 'Performance');
```

### Logging with Metadata
```dart
LogService().info('Payment processed', 
  tag: 'Payment',
  metadata: {
    'amount': 99.99,
    'currency': 'USD',
    'user_id': '123',
  },
);
```

### Error Logging
```dart
try {
  // risky operation
} catch (e, stackTrace) {
  LogService().error('Operation failed',
    tag: 'Error',
    error: e,
    stackTrace: stackTrace,
  );
}
```

## 🎯 Event Tracking Quick Reference

### Simple Events
```dart
EventTracker().track('button_clicked');

EventTracker().track('purchase',
  category: 'ecommerce',
  properties: {'amount': 99.99},
);
```

### Timed Events
```dart
// Start
EventTracker().startTimedEvent('video_playback');

// End (automatically calculates duration)
EventTracker().endTimedEvent('video_playback',
  properties: {'quality': '1080p'},
);
```

### Predefined Events
```dart
EventTracker().trackScreenView('HomeScreen');
EventTracker().trackButtonClick('submit_button');
```

## 📊 Dashboard Usage

### Open Dashboard
```dart
Navigator.push(context,
  MaterialPageRoute(builder: (_) => LogDashboard()));
```

### Custom Dashboard
```dart
LogDashboard(
  title: 'Custom Title',
  primaryColor: Colors.purple,
  showLogs: true,
  showEvents: true,
  showStatistics: true,
)
```

## 🔍 Data Retrieval

### Get All Logs
```dart
final logs = await LogService().getAllLogs();
```

### Get All Events
```dart
final events = await EventTracker().getAllEvents();
```

### Get Logs Count
```dart
final count = await LogService().getLogsCount();
```

### Clear Data
```dart
await LogService().clearLogs();
await EventTracker().clearEvents();
```

## 🎨 Filtering

### Create Filter
```dart
final filter = LogFilter(
  levels: {LogLevel.error, LogLevel.warning},
  searchQuery: 'network',
  tag: 'API',
  startDate: DateTime.now().subtract(Duration(hours: 24)),
);
```

### Apply Filter
```dart
final logs = await LogService().getAllLogs();
final filtered = logs.where((log) => filter.matches(log));
```

## 📈 Analytics

### Process Logs
```dart
final logs = await LogService().getAllLogs();
final stats = LogProcessor.processLogs(logs);

print('Total: ${stats.totalLogs}');
print('Errors: ${stats.errorsCount}');
print('Warnings: ${stats.warningsCount}');
```

### Find Patterns
```dart
final patterns = LogProcessor.findPatterns(logs);
// Returns list of repeated issues
```

### Group by Time
```dart
final grouped = LogProcessor.groupLogsByPeriod(
  logs,
  Duration(hours: 1),
);
```

## 📤 Export

### Export as JSON
```dart
final logs = await LogService().getAllLogs();
final json = LogExporter.exportLogsAsJson(logs);
```

### Export as CSV
```dart
final csv = LogExporter.exportLogsAsCsv(logs);
```

### Export as Text
```dart
final text = LogExporter.exportLogsAsText(logs);
```

## 🎨 Formatting

### Format Single Log
```dart
final formatted = LogFormatter.format(logEntry);
```

### Format Detailed
```dart
final detailed = LogFormatter.formatDetailed(logEntry);
```

### Format Timestamp
```dart
final time = LogFormatter.formatTimestamp(
  DateTime.now(),
  includeDate: true,
);
```

## 🔧 Configuration

### Set User ID
```dart
LogService().setUserId('user123');
EventTracker().setUserId('user123');
```

### Set Session ID
```dart
LogService().setSessionId('session456');
EventTracker().setSessionId('session456');
```

### Initialize with Options
```dart
await LogService().initialize(
  userId: 'user123',
  sessionId: 'session456',
  enableConsoleOutput: true,
  minimumLevel: LogLevel.debug,
  maxStoredLogs: 5000,
);
```

## 📊 Log Levels

| Level | Usage | Color | Priority |
|-------|-------|-------|----------|
| Verbose | Very detailed info | Gray | 0 |
| Debug | Development debugging | Blue | 1 |
| Info | Important information | Green | 2 |
| Warning | Potential issues | Orange | 3 |
| Error | Errors that allow continuation | Red | 4 |
| Fatal | Critical errors | Purple | 5 |

## 🎯 Common Patterns

### API Call Pattern
```dart
LogService().debug('API call started', tag: 'API');
try {
  final result = await api.fetch();
  LogService().info('API success', tag: 'API');
  return result;
} catch (e, stack) {
  LogService().error('API failed', tag: 'API', error: e, stackTrace: stack);
  rethrow;
}
```

### Screen Tracking Pattern
```dart
@override
void initState() {
  super.initState();
  LogService().debug('Screen loaded', tag: 'Navigation');
  EventTracker().trackScreenView('MyScreen');
}
```

### Performance Tracking Pattern
```dart
EventTracker().startTimedEvent('operation');
// Do work
EventTracker().endTimedEvent('operation',
  category: 'performance',
  properties: {'success': true},
);
```

### Error Boundary Pattern
```dart
FlutterError.onError = (details) {
  LogService().fatal(
    details.exceptionAsString(),
    tag: 'FlutterError',
    stackTrace: details.stack,
  );
};
```

## 🚫 Common Mistakes

### ❌ Don't Do
```dart
// Forget to initialize
LogService().info('message'); // Will fail!

// Log in tight loops
for (var i = 0; i < 10000; i++) {
  LogService().debug('Loop $i'); // Bad performance!
}

// Log sensitive data
LogService().info('Password: $password'); // Security risk!
```

### ✅ Do This Instead
```dart
// Initialize first
await LogService().initialize();
LogService().info('message');

// Log summary
LogService().debug('Processed 10000 items');

// Omit sensitive data
LogService().info('Login successful', metadata: {'user_id': id});
```

## 🎓 Best Practices

1. ✅ Initialize services in `main()` before `runApp()`
2. ✅ Use appropriate log levels
3. ✅ Add tags for organization
4. ✅ Include metadata for context
5. ✅ Track complete user flows with timed events
6. ✅ Reduce logging level in production
7. ✅ Clear old logs periodically
8. ✅ Never log sensitive information

## 📱 Production Checklist

- [ ] Initialize services in `main()`
- [ ] Set minimum log level to `warning` or `error`
- [ ] Disable console output (`enableConsoleOutput: false`)
- [ ] Set appropriate `maxStoredLogs` (e.g., 1000)
- [ ] Implement periodic log cleanup
- [ ] Add error boundary with logging
- [ ] Track critical user flows
- [ ] Test dashboard access
- [ ] Verify no sensitive data is logged
- [ ] Add export capability for support

## 🔗 Quick Links

- **Full Documentation**: See `README.md`
- **Integration Guide**: See `INTEGRATION.md`
- **Architecture**: See `ARCHITECTURE.md`
- **Getting Started**: See `GETTING_STARTED.md`
- **Example App**: See `example/lib/main.dart`

---

**Keep this card handy for quick reference!** 📌
