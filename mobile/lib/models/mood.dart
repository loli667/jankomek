class MoodEntryModel {
  const MoodEntryModel({
    required this.id,
    required this.moodScore,
    required this.sentiment,
    required this.entryDate,
    required this.createdAt,
    this.note,
    this.emotionLabel,
    this.energyLevel,
    this.sleepHours,
    this.triggers = const [],
    this.helpfulAction,
  });

  factory MoodEntryModel.fromJson(Map<String, dynamic> json) {
    return MoodEntryModel(
      id: json['id'] as int,
      moodScore: json['mood_score'] as int,
      sentiment: json['sentiment'] as String,
      entryDate: DateTime.parse(json['entry_date'] as String),
      createdAt: DateTime.parse(json['created_at'] as String),
      note: json['note'] as String?,
      emotionLabel: json['emotion_label'] as String?,
      energyLevel: json['energy_level'] as int?,
      sleepHours: (json['sleep_hours'] as num?)?.toDouble(),
      triggers: (json['triggers'] as List<dynamic>? ?? []).cast<String>(),
      helpfulAction: json['helpful_action'] as String?,
    );
  }

  final int id;
  final int moodScore;
  final String sentiment;
  final DateTime entryDate;
  final DateTime createdAt;
  final String? note;
  final String? emotionLabel;
  final int? energyLevel;
  final double? sleepHours;
  final List<String> triggers;
  final String? helpfulAction;
}
