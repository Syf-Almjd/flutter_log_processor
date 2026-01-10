# 🚀 Getting Started with Flutter Log Processor

Welcome! This guide will help you get up and running with Flutter Log Processor in minutes.

## 📋 Prerequisites

- Flutter SDK >=3.0.0
- Dart SDK >=3.0.0
- Any Flutter-supported platform (iOS, Android, Web, Desktop)

## ⚡ 5-Minute Quickstart

### 1️⃣ Add to Your Project

**Option A: Local Package** (Development)
```yaml
# pubspec.yaml
dependencies:
  flutter_log_processor:
    path: ../flutter_log_processor  # Adjust path as needed
```

**Option B: Published Package** (When published to pub.dev)
```yaml
# pubspec.yaml
dependencies:
  flutter_log_processor: ^1.0.0
```

Run:
```bash
flutter pub get
```

### 2️⃣ Initialize in main.dart

```dart
import 'package:flutter/material.dart';
import 'package:flutter_log_processor/flutter_log_processor.dart';

void main() async {
  // Required for async operations before runApp
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize the log service
  await LogService().initialize(
    enableConsoleOutput: true,  // Show in console during development
    minimumLevel: LogLevel.verbose,  // Log everything in development
  );
  
  // Initialize the event tracker
  await EventTracker().initialize();
  
  // Add a startup log
  LogService().info('Application started successfully', tag: 'Startup');
  
  runApp(MyApp());
}
```

### 3️⃣ Add Your First Logs

```dart
class MyHomePage extends StatefulWidget {
  @override
  void initState() {
    super.initState();
    
    // Log screen view
    LogService().debug('MyHomePage initialized', tag: 'UI');
    
    // Track screen view event
    EventTracker().trackScreenView('MyHomePage');
  }
  
  void _onButtonPressed() {
    // Log the action
    LogService().info('Button was pressed', tag: 'UserAction');
    
    // Track the event
    EventTracker().trackButtonClick('my_button');
    
    // Your existing code...
  }
}
```

### 4️⃣ View the Dashboard

Add a button to open the dashboard:

```dart
FloatingActionButton(
  onPressed: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => LogDashboard(
          title: 'My App Logs',
          primaryColor: Colors.deepPurple,
        ),
      ),
    );
  },
  child: Icon(Icons.analytics),
)
```

That's it! You're now logging and tracking events. 🎉

## 📖 Common Use Cases

### Use Case 1: API Logging

```dart
class ApiService {
  Future<dynamic> fetchUserData(String userId) async {
    LogService().info('Fetching user data', 
      tag: 'API',
      metadata: {'user_id': userId},
    );
    
    try {
      final response = await http.get(Uri.parse('/api/users/$userId'));
      
      LogService().debug('API response received', 
        tag: 'API',
        metadata: {'status': response.statusCode},
      );
      
      return jsonDecode(response.body);
      
    } catch (e, stackTrace) {
      LogService().error('Failed to fetch user data', 
        tag: 'API',
        error: e,
        stackTrace: stackTrace,
        metadata: {'user_id': userId},
      );
      
      rethrow;
    }
  }
}
```

### Use Case 2: User Journey Tracking

```dart
class CheckoutFlow extends StatefulWidget {
  @override
  void initState() {
    super.initState();
    
    // Start timing the checkout
    EventTracker().startTimedEvent('checkout_flow');
    LogService().info('Checkout flow started', tag: 'Checkout');
  }
  
  void _completeCheckout() {
    // End the timed event
    EventTracker().endTimedEvent('checkout_flow',
      category: 'ecommerce',
      properties: {
        'items': cart.length,
        'total': total,
        'payment_method': selectedPaymentMethod,
      },
    );
    
    LogService().info('Checkout completed', 
      tag: 'Checkout',
      metadata: {'total': total},
    );
  }
}
```

### Use Case 3: Error Tracking

```dart
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize services
  await LogService().initialize();
  
  // Catch all Flutter errors
  FlutterError.onError = (FlutterErrorDetails details) {
    LogService().fatal(
      'Flutter Error: ${details.exceptionAsString()}',
      tag: 'FlutterError',
      stackTrace: details.stack,
    );
  };
  
  runApp(MyApp());
}
```

### Use Case 4: Performance Monitoring

```dart
Future<void> loadHeavyData() async {
  EventTracker().startTimedEvent('load_heavy_data');
  
  LogService().debug('Starting heavy data load', tag: 'Performance');
  
  try {
    // Your heavy operation
    await heavyOperation();
    
    EventTracker().endTimedEvent('load_heavy_data',
      category: 'performance',
      properties: {'success': true},
    );
    
    LogService().info('Heavy data loaded successfully', tag: 'Performance');
    
  } catch (e) {
    EventTracker().endTimedEvent('load_heavy_data',
      category: 'performance',
      properties: {'success': false},
    );
    
    LogService().error('Failed to load heavy data', 
      tag: 'Performance',
      error: e,
    );
  }
}
```

## 🎨 Customization Examples

### Custom Dashboard Theme

```dart
LogDashboard(
  title: 'My Custom Dashboard',
  primaryColor: Color(0xFF6200EA),  // Deep Purple
  showLogs: true,
  showEvents: true,
  showStatistics: true,
)
```

### Custom Log Filtering

```dart
// Get only errors from the last hour
Future<List<LogEntry>> getRecentErrors() async {
  final allLogs = await LogService().getAllLogs();
  
  final filter = LogFilter(
    levels: {LogLevel.error, LogLevel.fatal},
    startDate: DateTime.now().subtract(Duration(hours: 1)),
  );
  
  return allLogs.where((log) => filter.matches(log)).toList();
}
```

### Export for Support

```dart
Future<void> exportLogsForSupport() async {
  final logs = await LogService().getAllLogs();
  final jsonExport = LogExporter.exportLogsAsJson(logs);
  
  // Save to file, share via email, etc.
  final file = File('logs_export.json');
  await file.writeAsString(jsonExport);
  
  // Or share
  Share.shareFiles([file.path], text: 'App Logs for Support');
}
```

## 📊 Understanding Log Levels

Use appropriate log levels for better organization:

| Level | When to Use | Color |
|-------|-------------|-------|
| **Verbose** | Very detailed debugging info | Gray |
| **Debug** | General debugging during development | Blue |
| **Info** | Important informational messages | Green |
| **Warning** | Potentially harmful situations | Orange |
| **Error** | Error events that might still allow the app to continue | Red |
| **Fatal** | Very severe error events that will presumably lead to app crash | Purple |

## 🎯 Best Practices

### ✅ DO:
- Initialize services in `main()` before `runApp()`
- Use tags to categorize logs (`API`, `UI`, `Database`, etc.)
- Add metadata for context
- Track complete user journeys with timed events
- Use appropriate log levels
- Clean up old logs periodically

### ❌ DON'T:
- Log sensitive data (passwords, tokens, etc.)
- Over-log in tight loops (affects performance)
- Forget to handle errors when logging
- Use only one log level for everything
- Store unlimited logs (use maxStoredLogs)

## 🐛 Debugging Tips

### Logs Not Appearing?

1. Check initialization:
```dart
// Make sure this runs before any logging
await LogService().initialize();
```

2. Check minimum level:
```dart
// Make sure your log level is high enough
await LogService().initialize(
  minimumLevel: LogLevel.verbose,  // Lowest level, logs everything
);
```

3. Check console output:
```dart
await LogService().initialize(
  enableConsoleOutput: true,  // Should see in terminal
);
```

### Dashboard Empty?

1. Verify logs are stored:
```dart
final count = await LogService().getLogsCount();
print('Total logs: $count');  // Should be > 0
```

2. Clear filters:
- Remove all log level filters
- Clear search text
- Reset date range

### Performance Issues?

1. Reduce stored logs:
```dart
await LogService().initialize(
  maxStoredLogs: 1000,  // Default is 10,000
);
```

2. Increase minimum level in production:
```dart
await LogService().initialize(
  minimumLevel: kDebugMode ? LogLevel.debug : LogLevel.warning,
);
```

## 📱 Example: Complete Integration

Here's a complete example showing everything working together:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_log_processor/flutter_log_processor.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize services
  await LogService().initialize(
    enableConsoleOutput: true,
    minimumLevel: LogLevel.debug,
  );
  await EventTracker().initialize();
  
  // Generate session ID
  final sessionId = 'session_${DateTime.now().millisecondsSinceEpoch}';
  LogService().setSessionId(sessionId);
  EventTracker().setSessionId(sessionId);
  
  // Log startup
  LogService().info('App started', tag: 'Startup');
  
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Log Demo',
      theme: ThemeData(primarySwatch: Colors.deepPurple),
      home: HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _counter = 0;

  @override
  void initState() {
    super.initState();
    LogService().debug('HomePage initialized', tag: 'UI');
    EventTracker().trackScreenView('HomePage');
  }

  void _incrementCounter() {
    setState(() {
      _counter++;
    });
    
    LogService().info('Counter incremented to $_counter', tag: 'UserAction');
    EventTracker().trackButtonClick('increment_button');
  }

  void _openDashboard() {
    LogService().debug('Opening dashboard', tag: 'Navigation');
    EventTracker().track('dashboard_opened', category: 'navigation');
    
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => LogDashboard(
          title: 'My App Dashboard',
          primaryColor: Colors.deepPurple,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Log Demo'),
        actions: [
          IconButton(
            icon: Icon(Icons.analytics),
            onPressed: _openDashboard,
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('You have pushed the button this many times:'),
            Text('$_counter', style: Theme.of(context).textTheme.displayLarge),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _incrementCounter,
        child: Icon(Icons.add),
      ),
    );
  }
}
```

## 🎓 Next Steps

Now that you're set up:

1. **Explore the Example App**: Run the included example to see all features
   ```bash
   cd flutter_log_processor/example
   flutter run
   ```

2. **Read the Documentation**:
   - `README.md` - Complete API reference
   - `INTEGRATION.md` - Advanced integration patterns
   - `ARCHITECTURE.md` - Technical details

3. **Customize**: Adapt the package to your needs
   - Custom themes
   - Custom filters
   - Remote logging integration

4. **Share**: If published to pub.dev, share with the community!

## 💬 Need Help?

- Check the comprehensive `README.md`
- Review the `INTEGRATION.md` guide
- Look at the example app for working code
- Review source code - it's well commented!

---

Happy logging! 🎉 Your app is now instrumented for success!
