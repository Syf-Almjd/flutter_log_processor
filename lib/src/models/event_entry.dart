/// Represents a tracked event
class EventEntry {
  final String id;
  final DateTime timestamp;
  final String eventName;
  final String? category;
  final Map<String, dynamic>? properties;
  final String? userId;
  final String? sessionId;
  final Duration? duration;

  EventEntry({
    required this.id,
    required this.timestamp,
    required this.eventName,
    this.category,
    this.properties,
    this.userId,
    this.sessionId,
    this.duration,
  });

  /// Create an event entry from JSON
  factory EventEntry.fromJson(Map<String, dynamic> json) {
    return EventEntry(
      id: json['id'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      eventName: json['eventName'] as String,
      category: json['category'] as String?,
      properties: json['properties'] != null
          ? Map<String, dynamic>.from(json['properties'] as Map)
          : null,
      userId: json['userId'] as String?,
      sessionId: json['sessionId'] as String?,
      duration: json['duration'] != null
          ? Duration(milliseconds: json['duration'] as int)
          : null,
    );
  }

  /// Convert event entry to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'timestamp': timestamp.toIso8601String(),
      'eventName': eventName,
      if (category != null) 'category': category,
      if (properties != null) 'properties': properties,
      if (userId != null) 'userId': userId,
      if (sessionId != null) 'sessionId': sessionId,
      if (duration != null) 'duration': duration!.inMilliseconds,
    };
  }

  @override
  String toString() {
    return 'Event: $eventName at ${timestamp.toIso8601String()}';
  }
}
