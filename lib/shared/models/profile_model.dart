class ProfileModel {
  final String userId;
  final String name;
  final int? age;
  final String? city;
  final List<String> healthConditions;
  final List<String> goals;
  final String language;
  final DateTime createdAt;

  const ProfileModel({
    required this.userId,
    required this.name,
    this.age,
    this.city,
    this.healthConditions = const [],
    this.goals = const [],
    this.language = 'en',
    required this.createdAt,
  });

  factory ProfileModel.fromJson(Map<String, dynamic> json) => ProfileModel(
    userId: json['user_id'] as String,
    name: json['name'] as String,
    age: json['age'] as int?,
    city: json['city'] as String?,
    healthConditions: List<String>.from(json['health_conditions'] ?? []),
    goals: List<String>.from(json['goals'] ?? []),
    language: json['language'] as String? ?? 'en',
    createdAt: DateTime.parse(json['created_at'] as String),
  );

  Map<String, dynamic> toJson() => {
    'user_id': userId,
    'name': name,
    'age': age,
    'city': city,
    'health_conditions': healthConditions,
    'goals': goals,
    'language': language,
  };

  ProfileModel copyWith({
    String? name,
    int? age,
    String? city,
    List<String>? healthConditions,
    List<String>? goals,
    String? language,
  }) => ProfileModel(
    userId: userId,
    name: name ?? this.name,
    age: age ?? this.age,
    city: city ?? this.city,
    healthConditions: healthConditions ?? this.healthConditions,
    goals: goals ?? this.goals,
    language: language ?? this.language,
    createdAt: createdAt,
  );
}
