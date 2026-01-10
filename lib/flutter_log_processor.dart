/// Flutter Log Processor
/// 
/// A comprehensive package for logging, event tracking, and log preprocessing
/// with an integrated dashboard for visualization.
library flutter_log_processor;

// Core exports
export 'src/models/log_entry.dart';
export 'src/models/log_level.dart';
export 'src/models/event_entry.dart';
export 'src/models/log_filter.dart';

// Services exports
export 'src/services/log_service.dart';
export 'src/services/event_tracker.dart';
export 'src/services/log_processor.dart';
export 'src/services/log_storage.dart';

// UI exports
export 'src/ui/log_dashboard.dart';
export 'src/ui/log_viewer.dart';
export 'src/ui/event_viewer.dart';

// Utilities exports
export 'src/utils/log_formatter.dart';
export 'src/utils/log_exporter.dart';
