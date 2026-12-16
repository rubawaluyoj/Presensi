class AttendanceRecord {
  const AttendanceRecord({
    required this.type,
    required this.timestamp,
    required this.latitude,
    required this.longitude,
  });

  final String type;
  final DateTime timestamp;
  final double latitude;
  final double longitude;

  Map<String, dynamic> toJson() => {
        'type': type,
        'timestamp': timestamp.toIso8601String(),
        'latitude': latitude,
        'longitude': longitude,
      };

  factory AttendanceRecord.fromJson(Map<String, dynamic> json) {
    return AttendanceRecord(
      type: json['type'] as String? ?? 'Masuk',
      timestamp: DateTime.parse(json['timestamp'] as String),
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
    );
  }
}

class LeaveRecord {
  const LeaveRecord({
    required this.category,
    required this.startDate,
    required this.endDate,
    required this.reason,
    required this.createdAt,
  });

  final String category;
  final DateTime startDate;
  final DateTime endDate;
  final String reason;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => {
        'category': category,
        'startDate': startDate.toIso8601String(),
        'endDate': endDate.toIso8601String(),
        'reason': reason,
        'createdAt': createdAt.toIso8601String(),
      };

  factory LeaveRecord.fromJson(Map<String, dynamic> json) => LeaveRecord(
        category: json['category'] as String,
        startDate: DateTime.parse(json['startDate'] as String),
        endDate: DateTime.parse(json['endDate'] as String),
        reason: json['reason'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}

class LocalRequest {
  const LocalRequest({
    required this.title,
    required this.description,
    required this.createdAt,
    required this.type,
  });

  final String title;
  final String description;
  final DateTime createdAt;
  final String type;

  Map<String, dynamic> toJson() => {
        'title': title,
        'description': description,
        'createdAt': createdAt.toIso8601String(),
        'type': type,
      };

  factory LocalRequest.fromJson(Map<String, dynamic> json) => LocalRequest(
        title: json['title'] as String,
        description: json['description'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
        type: json['type'] as String,
      );
}

bool isSameCalendarDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;
