class MoodEntryModel {
  const MoodEntryModel({
    required this.id,
    required this.moodScore,
    required this.sentiment,
    required this.entryDate,
    required this.createdAt,
    this.note,
  });

  factory MoodEntryModel.fromJson(Map<String, dynamic> json) {
    return MoodEntryModel(
      id: json['id'] as int,
      moodScore: json['mood_score'] as int,
      sentiment: json['sentiment'] as String,
      entryDate: DateTime.parse(json['entry_date'] as String),
      createdAt: DateTime.parse(json['created_at'] as String),
      note: json['note'] as String?,
    );
  }

  final int id;
  final int moodScore;
  final String sentiment;
  final DateTime entryDate;
  final DateTime createdAt;
  final String? note;
}
