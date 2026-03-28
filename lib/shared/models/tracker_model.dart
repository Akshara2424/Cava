enum TrackerType { period, mood, skincare, calories, water, sleep, digestion, custom }

class TrackerModel {
  final String id;
  final String userId;
  final String name;
  final TrackerType type;
  final Map<String, dynamic> config;
  final DateTime createdAt;

  const TrackerModel({
    required this.id,
    required this.userId,
    required this.name,
    required this.type,
    this.config = const {},
    required this.createdAt,
  });

  factory TrackerModel.fromJson(Map<String, dynamic> json) => TrackerModel(
    id: json['id'] as String,
    userId: json['user_id'] as String,
    name: json['name'] as String,
    type: TrackerType.values.firstWhere(
      (t) => t.name == json['type'],
      orElse: () => TrackerType.custom,
    ),
    config: Map<String, dynamic>.from(json['config'] ?? {}),
    createdAt: DateTime.parse(json['created_at'] as String),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'user_id': userId,
    'name': name,
    'type': type.name,
    'config': config,
  };
}

class TrackerEntry {
  final String id;
  final String trackerId;
  final String userId;
  final Map<String, dynamic> value;
  final DateTime date;
  final String? notes;
  final DateTime createdAt;

  const TrackerEntry({
    required this.id,
    required this.trackerId,
    required this.userId,
    required this.value,
    required this.date,
    this.notes,
    required this.createdAt,
  });

  factory TrackerEntry.fromJson(Map<String, dynamic> json) => TrackerEntry(
    id: json['id'] as String,
    trackerId: json['tracker_id'] as String,
    userId: json['user_id'] as String,
    value: Map<String, dynamic>.from(json['value'] ?? {}),
    date: DateTime.parse(json['date'] as String),
    notes: json['notes'] as String?,
    createdAt: DateTime.parse(json['created_at'] as String),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'tracker_id': trackerId,
    'user_id': userId,
    'value': value,
    'date': date.toIso8601String().split('T')[0],
    'notes': notes,
  };
}
