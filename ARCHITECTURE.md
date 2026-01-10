# Flutter Log Processor Architecture

## Package Structure

```
flutter_log_processor/
├── lib/
│   ├── flutter_log_processor.dart          # Main export file
│   └── src/
│       ├── models/                          # Data models
│       │   ├── log_entry.dart              # Log entry model
│       │   ├── log_level.dart              # Log level enum
│       │   ├── event_entry.dart            # Event entry model
│       │   └── log_filter.dart             # Filter model
│       ├── services/                        # Core services
│       │   ├── log_service.dart            # Main logging service (Singleton)
│       │   ├── event_tracker.dart          # Event tracking service (Singleton)
│       │   ├── log_storage.dart            # Storage service
│       │   └── log_processor.dart          # Analytics & processing
│       ├── ui/                              # UI components
│       │   ├── log_dashboard.dart          # Main dashboard widget
│       │   ├── log_viewer.dart             # Log viewer with filters
│       │   └── event_viewer.dart           # Event viewer
│       └── utils/                           # Utilities
│           ├── log_formatter.dart          # Formatting utilities
│           └── log_exporter.dart           # Export utilities
├── example/                                 # Example application
│   ├── lib/
│   │   └── main.dart                       # Demo app
│   └── pubspec.yaml
├── README.md                                # Documentation
├── INTEGRATION.md                           # Integration guide
├── CHANGELOG.md                             # Version history
├── LICENSE                                  # MIT License
└── pubspec.yaml                            # Package manifest
```

## Architecture Overview

```
┌─────────────────────────────────────────────────────────────┐
│                      Your Flutter App                        │
└─────────────────────────────────────────────────────────────┘
                              │
                              │ Uses
                              ▼
┌─────────────────────────────────────────────────────────────┐
│               Flutter Log Processor Package                  │
│                                                              │
│  ┌────────────────────┐          ┌──────────────────────┐  │
│  │   LogService       │          │   EventTracker       │  │
│  │   (Singleton)      │          │   (Singleton)        │  │
│  │                    │          │                      │  │
│  │  - log()           │          │  - track()           │  │
│  │  - info()          │          │  - startTimedEvent() │  │
│  │  - error()         │          │  - trackScreenView() │  │
│  │  - Stream<Log>     │          │  - Stream<Event>     │  │
│  └─────────┬──────────┘          └──────────┬───────────┘  │
│            │                                 │              │
│            │                                 │              │
│            ▼                                 ▼              │
│  ┌──────────────────────────────────────────────────────┐  │
│  │              LogStorage Service                       │  │
│  │         (SharedPreferences Backend)                   │  │
│  │                                                        │  │
│  │  - Persists logs and events                          │  │
│  │  - Max 10,000 entries (configurable)                  │  │
│  └──────────────────────────────────────────────────────┘  │
│                                                              │
│  ┌──────────────────────────────────────────────────────┐  │
│  │              LogProcessor                              │  │
│  │                                                        │  │
│  │  - processLogs()      → Statistics                    │  │
│  │  - findPatterns()     → Pattern detection             │  │
│  │  - groupByPeriod()    → Time-based grouping           │  │
│  └──────────────────────────────────────────────────────┘  │
│                                                              │
│  ┌──────────────────────────────────────────────────────┐  │
│  │              UI Components                             │  │
│  │                                                        │  │
│  │  ┌──────────────┐  ┌──────────────┐  ┌────────────┐ │  │
│  │  │ LogDashboard │  │  LogViewer   │  │EventViewer │ │  │
│  │  │              │  │              │  │            │ │  │
│  │  │ - Overview   │  │ - Filtering  │  │ - Category │ │  │
│  │  │ - Stats      │  │ - Search     │  │ - Details  │ │  │
│  │  │ - Export     │  │ - Details    │  │            │ │  │
│  │  └──────────────┘  └──────────────┘  └────────────┘ │  │
│  └──────────────────────────────────────────────────────┘  │
│                                                              │
│  ┌──────────────────────────────────────────────────────┐  │
│  │              Utilities                                 │  │
│  │                                                        │  │
│  │  - LogFormatter  → Format logs in various styles      │  │
│  │  - LogExporter   → Export as JSON/CSV/Text            │  │
│  └──────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────┘
```

## Data Flow

### Logging Flow

```
User Code
    │
    │ LogService().info("message")
    ▼
LogService (Singleton)
    │
    ├─→ Create LogEntry
    │   - Timestamp
    │   - Level
    │   - Message
    │   - Tag, Metadata
    │   - User/Session ID
    │
    ├─→ Broadcast to Stream
    │   (Real-time listeners)
    │
    ├─→ Save to Storage
    │   (Persistent)
    │
    └─→ Console Output
        (Debug mode)
```

### Event Tracking Flow

```
User Code
    │
    │ EventTracker().track("event_name")
    ▼
EventTracker (Singleton)
    │
    ├─→ Create EventEntry
    │   - Timestamp
    │   - Event Name
    │   - Category
    │   - Properties
    │   - Duration (if timed)
    │
    ├─→ Broadcast to Stream
    │   (Real-time listeners)
    │
    └─→ Save to Storage
        (Persistent)
```

### Dashboard Flow

```
User Opens Dashboard
    │
    ▼
LogDashboard Widget
    │
    ├─→ Load Data
    │   │
    │   ├─→ LogService.getAllLogs()
    │   └─→ EventTracker.getAllEvents()
    │
    ├─→ Process Data
    │   │
    │   └─→ LogProcessor.processLogs()
    │       - Generate statistics
    │       - Find patterns
    │       - Group by periods
    │
    └─→ Display
        │
        ├─→ Overview Tab
        │   - Statistics cards
        │   - Distribution charts
        │   - Top tags/events
        │   - Pattern warnings
        │
        ├─→ Logs Tab
        │   - Filterable list
        │   - Search
        │   - Detail view
        │
        └─→ Events Tab
            - Categorized list
            - Detail view
```

## Key Components

### 1. LogService (Singleton)

**Responsibility**: Central logging hub
- Accepts log messages at various levels
- Attaches metadata automatically (user, session, timestamp)
- Streams logs in real-time
- Persists to storage
- Configurable behavior

**Key Methods**:
- `initialize()` - Setup
- `verbose/debug/info/warning/error/fatal()` - Log at level
- `getAllLogs()` - Retrieve all logs
- `clearLogs()` - Clear storage

### 2. EventTracker (Singleton)

**Responsibility**: Track user events and analytics
- Simple event tracking
- Timed event tracking (start/end)
- Predefined helpers (screen view, button click)
- Custom properties support

**Key Methods**:
- `initialize()` - Setup
- `track()` - Track event
- `startTimedEvent()` / `endTimedEvent()` - Track with duration
- `getAllEvents()` - Retrieve all events

### 3. LogStorage

**Responsibility**: Persist data locally
- Uses SharedPreferences
- JSON serialization
- Automatic cleanup (max entries)
- Handles both logs and events

### 4. LogProcessor

**Responsibility**: Analyze and process logs
- Generate statistics (counts by level, tag, etc.)
- Find patterns (repeated errors)
- Group by time periods
- Calculate event statistics

### 5. LogDashboard

**Responsibility**: Visual interface
- Tabbed interface (Overview, Logs, Events)
- Interactive statistics
- Filtering and search
- Export functionality
- Beautiful, modern design

## Integration Points

### Initialization
```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LogService().initialize();
  await EventTracker().initialize();
  runApp(MyApp());
}
```

### Logging
```dart
LogService().info('User action', tag: 'UI');
```

### Event Tracking
```dart
EventTracker().track('button_click');
```

### Dashboard
```dart
Navigator.push(context, 
  MaterialPageRoute(builder: (_) => LogDashboard()));
```

## Performance Considerations

1. **Memory**: Max 10,000 logs stored (configurable)
2. **Storage**: SharedPreferences (small footprint)
3. **UI**: Lazy loading in lists
4. **Filtering**: In-memory (fast)
5. **Serialization**: Efficient JSON codec

## Security & Privacy

- All data stored locally
- No network transmission
- User/Session IDs are optional
- Can be cleared anytime
- Export requires user action

## Extensibility

The package is designed to be extended:

1. **Custom Storage**: Replace LogStorage with your implementation
2. **Remote Logging**: Listen to log stream and send to server
3. **Custom UI**: Use individual viewers or build your own
4. **Analytics Integration**: Connect to Firebase, Sentry, etc.
5. **Custom Formatters**: Implement your own export formats

## Dependencies

- `flutter` - Framework
- `intl` - Date formatting
- `path_provider` - File access (future use)
- `shared_preferences` - Local storage

## Future Enhancements

Potential additions:
- Cloud sync
- Advanced charts
- Log search indexing
- Performance profiling
- Network traffic logging
- Crash reporting integration
- Custom log levels
- Log encryption
