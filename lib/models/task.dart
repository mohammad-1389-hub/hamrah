/// مدل‌های داده کار، کاربر و برنامه سفر.
library;

class GeoPoint {
  final double lat;
  final double lng;

  const GeoPoint({required this.lat, required this.lng});

  @override
  String toString() => '${lat.toStringAsFixed(5)}, ${lng.toStringAsFixed(5)}';

  @override
  bool operator ==(Object other) =>
      other is GeoPoint && other.lat == lat && other.lng == lng;

  @override
  int get hashCode => lat.hashCode ^ lng.hashCode;
}

class Task {
  static const int priorityLow = 1;
  static const int priorityMedium = 2;
  static const int priorityHigh = 3;

  final int? id;
  final String title;
  final String description;
  final String address;
  final double? lat;
  final double? lng;
  final int priority;
  final int durationMinutes;
  final DateTime dueDate;
  final bool isDone;
  final DateTime? completedAt;
  final DateTime createdAt;

  const Task({
    this.id,
    required this.title,
    this.description = '',
    this.address = '',
    this.lat,
    this.lng,
    this.priority = priorityMedium,
    this.durationMinutes = 30,
    required this.dueDate,
    this.isDone = false,
    this.completedAt,
    required this.createdAt,
  });

  bool get hasLocation => lat != null && lng != null;

  GeoPoint? get geo => hasLocation ? GeoPoint(lat: lat!, lng: lng!) : null;

  String get priorityLabel {
    switch (priority) {
      case priorityHigh:
        return 'زیاد';
      case priorityLow:
        return 'کم';
      default:
        return 'متوسط';
    }
  }

  Task copyWith({
    int? id,
    String? title,
    String? description,
    String? address,
    double? lat,
    double? lng,
    bool clearLocation = false,
    int? priority,
    int? durationMinutes,
    DateTime? dueDate,
    bool? isDone,
    DateTime? completedAt,
    bool clearCompletedAt = false,
    DateTime? createdAt,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      address: address ?? this.address,
      lat: clearLocation ? null : (lat ?? this.lat),
      lng: clearLocation ? null : (lng ?? this.lng),
      priority: priority ?? this.priority,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      dueDate: dueDate ?? this.dueDate,
      isDone: isDone ?? this.isDone,
      completedAt: clearCompletedAt ? null : (completedAt ?? this.completedAt),
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// نگاشت به ستون‌های جدول tasks (بدون id و user_id).
  Map<String, dynamic> toMap() => {
        'title': title,
        'description': description,
        'address': address,
        'lat': lat,
        'lng': lng,
        'priority': priority,
        'duration_minutes': durationMinutes,
        'due_date': dueDate.toIso8601String(),
        'is_done': isDone ? 1 : 0,
        'completed_at': completedAt?.toIso8601String(),
        'created_at': createdAt.toIso8601String(),
      };

  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      id: map['id'] as int?,
      title: (map['title'] as String?) ?? '',
      description: (map['description'] as String?) ?? '',
      address: (map['address'] as String?) ?? '',
      lat: (map['lat'] as num?)?.toDouble(),
      lng: (map['lng'] as num?)?.toDouble(),
      priority: (map['priority'] as int?) ?? priorityMedium,
      durationMinutes: (map['duration_minutes'] as int?) ?? 30,
      dueDate: DateTime.parse(map['due_date'] as String),
      isDone: ((map['is_done'] as int?) ?? 0) == 1,
      completedAt: map['completed_at'] != null
          ? DateTime.parse(map['completed_at'] as String)
          : null,
      createdAt: map['created_at'] != null
          ? DateTime.parse(map['created_at'] as String)
          : DateTime.now(),
    );
  }
}

class AppUser {
  final int? id;
  final String name;
  final String identifier;
  final String passwordHash;
  final DateTime createdAt;

  const AppUser({
    this.id,
    required this.name,
    required this.identifier,
    required this.passwordHash,
    required this.createdAt,
  });

  AppUser copyWith({int? id, String? name, String? identifier, String? passwordHash, DateTime? createdAt}) {
    return AppUser(
      id: id ?? this.id,
      name: name ?? this.name,
      identifier: identifier ?? this.identifier,
      passwordHash: passwordHash ?? this.passwordHash,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'identifier': identifier,
        'password_hash': passwordHash,
        'created_at': createdAt.toIso8601String(),
      };

  factory AppUser.fromMap(Map<String, dynamic> map) {
    return AppUser(
      id: map['id'] as int?,
      name: (map['name'] as String?) ?? '',
      identifier: (map['identifier'] as String?) ?? '',
      passwordHash: (map['password_hash'] as String?) ?? '',
      createdAt: map['created_at'] != null
          ? DateTime.parse(map['created_at'] as String)
          : DateTime.now(),
    );
  }
}
