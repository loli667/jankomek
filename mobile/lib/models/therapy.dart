class TherapyModel {
  const TherapyModel({
    required this.id,
    required this.category,
    required this.title,
    required this.description,
    required this.durationMinutes,
    required this.steps,
  });

  factory TherapyModel.fromJson(Map<String, dynamic> json) {
    return TherapyModel(
      id: json['id'] as int,
      category: json['category'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      durationMinutes: json['duration_minutes'] as int,
      steps: json['steps'] as String,
    );
  }

  final int id;
  final String category;
  final String title;
  final String description;
  final int durationMinutes;
  final String steps;
}
