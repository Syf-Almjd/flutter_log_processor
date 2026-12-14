<h1 align="center">Flutter Log Processor</h1>

<p align="center">
  <b>Logging, event tracking and an in-app log dashboard for Flutter: persistent logs, filtering, statistics and JSON/CSV/text export in one package.</b>
</p>

<p align="center">
  <a href="https://pub.dev/packages/flutter_log_processor"><img src="https://img.shields.io/pub/v/flutter_log_processor?logo=dart&label=pub.dev" alt="pub version"></a>
  <a href="https://pub.dev/packages/flutter_log_processor/score"><img src="https://img.shields.io/pub/points/flutter_log_processor?logo=dart&label=pub%20points" alt="pub points"></a>
  <img src="https://img.shields.io/badge/Flutter-%3E%3D3.0-02569B?logo=flutter&logoColor=white" alt="Flutter >=3.0">
  <img src="https://img.shields.io/badge/Dart-%3E%3D3.0-0175C2?logo=dart&logoColor=white" alt="Dart >=3.0">
  <a href="LICENSE"><img src="https://img.shields.io/github/license/Syf-Almjd/flutter_log_processor" alt="License"></a>
  <img src="https://img.shields.io/github/last-commit/Syf-Almjd/flutter_log_processor" alt="Last commit">
  <a href="https://github.com/Syf-Almjd/flutter_log_processor/stargazers"><img src="https://img.shields.io/github/stars/Syf-Almjd/flutter_log_processor?style=flat&logo=github" alt="Stars"></a>
</p>

---

## What it does

`flutter_log_processor` ([pub.dev](https://pub.dev/packages/flutter_log_processor)) is a small logging and lightweight analytics toolkit for Flutter apps. Two singleton services, `LogService` and `EventTracker`, record structured log entries and user events, persist them locally with `shared_preferences`, and expose them as streams. A ready-made `LogDashboard` widget lets you inspect logs and events inside your running app, and `LogProcessor` / `LogExporter` turn the stored data into statistics and exportable text.

## Features

- **Six log levels**: verbose, debug, info, warning, error, fatal, with a configurable minimum level and optional console output (debug mode only).
- **Structured entries**: tag, metadata map, error/stack trace, user ID and session ID on every log.
- **Event tracking**: custom events with category and properties, screen views, button clicks and timed events (`startTimedEvent` / `endTimedEvent`).
- **Persistence**: logs and events stored locally via `shared_preferences`, capped at 10,000 entries each by default (`maxStoredLogs` is configurable for logs).
- **Filtering**: `LogFilter` by level set, search text, tag, date range, user and session.
- **Analysis**: `LogProcessor.processLogs` / `processEvents` for counts per level, tag, name and category; `findPatterns` for repeated errors/warnings; `groupLogsByPeriod`.
- **Export**: `LogExporter` for JSON, CSV and plain/detailed text.
- **UI**: `LogDashboard` (Overview, Logs, Events tabs, export menu), plus standalone `LogViewer` and `EventViewer` widgets.
- **Live streams**: `LogService().logStream` and `EventTracker().eventStream` for reactive consumers.

## Installation

```yaml
dependencies:
  flutter_log_processor: ^2.0.0
```

```bash
flutter pub get
```

Requires Dart `>=3.0.0 <4.0.0` and Flutter `>=3.0.0`.

## Quick start

```dart
import 'package:flutter/material.dart';
import 'package:flutter_log_processor/flutter_log_processor.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await LogService().initialize(
    userId: 'user123',
    sessionId: 'session456',
    minimumLevel: LogLevel.debug,
  );
  await EventTracker().initialize(userId: 'user123', sessionId: 'session456');

  runApp(const MyApp());
}

// Log
LogService().info('User logged in', tag: 'Auth');
LogService().error(
  'Failed to load data',
  tag: 'Network',
  metadata: {'url': 'https://api.example.com', 'statusCode': 404},
  error: e,
  stackTrace: st,
);

// Track events
EventTracker().trackScreenView('HomeScreen');
EventTracker().trackButtonClick('submit_form');
EventTracker().startTimedEvent('api_call');
// ... work ...
EventTracker().endTimedEvent('api_call', category: 'network');

// Open the dashboard
Navigator.push(
  context,
  MaterialPageRoute(builder: (_) => const LogDashboard(title: 'My App Logs')),
);
```

### Filter, analyze and export

```dart
final logs = await LogService().getAllLogs();

final filter = LogFilter(
  levels: {LogLevel.error, LogLevel.warning},
  searchQuery: 'network',
  startDate: DateTime.now().subtract(const Duration(hours: 24)),
);
final recent = logs.where(filter.matches).toList();

final stats = LogProcessor.processLogs(logs);
print('${stats.totalLogs} logs, ${stats.errorsCount} errors');

final patterns = LogProcessor.findPatterns(logs);            // List<String>
final byHour = LogProcessor.groupLogsByPeriod(logs, const Duration(hours: 1));

final json = LogExporter.exportLogsAsJson(logs);
final csv = LogExporter.exportLogsAsCsv(logs);
```

## API overview

| Class | Key members |
| --- | --- |
| `LogService` | `initialize({userId, sessionId, enableConsoleOutput, minimumLevel, maxStoredLogs})`, `verbose/debug/info/warning/error/fatal(message, {tag, metadata, ...})`, `log(level, message, ...)`, `setUserId`, `setSessionId`, `getAllLogs`, `getLogsCount`, `clearLogs`, `logStream`, `dispose` |
| `EventTracker` | `initialize({userId, sessionId})`, `track`, `trackScreenView`, `trackButtonClick`, `startTimedEvent`, `endTimedEvent`, `getAllEvents`, `clearEvents`, `setUserId`, `setSessionId`, `eventStream`, `dispose` |
| `LogProcessor` | `processLogs`, `processEvents`, `findPatterns`, `groupLogsByPeriod` (static) |
| `LogFilter` | `levels`, `searchQuery`, `tag`, `startDate`, `endDate`, `userId`, `sessionId`, `matches(entry)` |
| `LogExporter` | `exportLogsAsJson/Csv/Text/DetailedText`, `exportEventsAsJson/Csv` (static) |
| `LogFormatter` | `format`, `formatDetailed`, `formatTimestamp`, `formatDuration` (static) |
| `LogDashboard` | `title`, `showLogs`, `showEvents`, `showStatistics`, `primaryColor` |
| `LogViewer` / `EventViewer` | `logs` / `events`, `onRefresh`, `showFilters` (LogViewer only) |

More guides in the repo: [GETTING_STARTED.md](GETTING_STARTED.md), [INTEGRATION.md](INTEGRATION.md), [QUICK_REFERENCE.md](QUICK_REFERENCE.md), [ARCHITECTURE.md](ARCHITECTURE.md). Some snippets in those older guides may lag behind the API listed above; the source in `lib/` is authoritative.

## Architecture

```mermaid
flowchart TD
    App["Your Flutter app"] --> LS["LogService (singleton)"]
    App --> ET["EventTracker (singleton)"]
    App --> Dash["LogDashboard / LogViewer / EventViewer"]

    LS --> Store["LogStorage"]
    ET --> Store
    Store --> Prefs[("shared_preferences")]

    LS -.->|"logStream"| Listeners["Your stream listeners"]
    ET -.->|"eventStream"| Listeners

    Dash --> Store
    Dash --> Proc["LogProcessor (statistics, patterns)"]
    Dash --> Filter["LogFilter"]
    Dash --> Export["LogExporter (JSON, CSV, text)"]
```

### Project structure

```text
lib/
├── flutter_log_processor.dart   # public exports
└── src/
    ├── models/      # LogEntry, LogLevel, EventEntry, LogFilter
    ├── services/    # LogService, EventTracker, LogStorage, LogProcessor
    ├── ui/          # LogDashboard, LogViewer, EventViewer
    └── utils/       # LogFormatter, LogExporter
example/             # demo app
doc/images/          # design mockups (illustrative, not app screenshots)
```

## Tech stack

| Layer | Technology |
| --- | --- |
| Language / framework | Dart, Flutter |
| Dependencies | `shared_preferences`, `path_provider`, `intl` |
| Tooling | `flutter_lints`, `flutter_test` |

## Development

```bash
git clone https://github.com/Syf-Almjd/flutter_log_processor.git
cd flutter_log_processor
flutter pub get
flutter analyze
cd example
flutter create --platforms=web .   # the example ships without platform folders; add ios or android as needed
flutter run -d chrome
```

The example app needs Flutter 3.27 or later.

## Status

Published on pub.dev (v2.0.0, see [CHANGELOG.md](CHANGELOG.md)). Known gaps: the package has no automated test suite yet, and `flutter analyze` reports lint notices in `lib/` and `example/` (for example deprecated `withOpacity` calls), with no errors on Flutter 3.38.5. Logs are stored unencrypted in `shared_preferences`, so avoid logging secrets or personal data.

## Contributing

Contributions are welcome, see [CONTRIBUTING.md](CONTRIBUTING.md).

## License

MIT. See [LICENSE](LICENSE).

## More projects

- [Ravel](https://github.com/Syf-Almjd/Ravel): zero-trust security gateway for LLM agents
- [agentic-clean-coded](https://github.com/Syf-Almjd/agentic-clean-coded): template where people and AI agents ship together
- [flutter_clean_coded](https://github.com/Syf-Almjd/flutter_clean_coded): feature-first Clean Architecture starter
- [dart_secure](https://github.com/Syf-Almjd/dart_secure): Flutter security toolkit on pub.dev

## Author

**Saif Almajd** - full-stack, Flutter and AI engineer.
[GitHub](https://github.com/Syf-Almjd) | [LinkedIn](https://www.linkedin.com/in/saif-almajd/)
