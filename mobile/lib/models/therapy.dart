class TherapyModel {
  const TherapyModel({
    required this.id,
    required this.category,
    required this.title,
    required this.description,
    required this.durationMinutes,
    required this.steps,
    this.recommendedReason,
  });

  factory TherapyModel.fromJson(Map<String, dynamic> json) {
    return TherapyModel(
      id: json['id'] as int,
      category: json['category'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      durationMinutes: json['duration_minutes'] as int,
      steps: json['steps'] as String,
      recommendedReason: json['recommended_reason'] as String?,
    );
  }

  final int id;
  final String category;
  final String title;
  final String description;
  final int durationMinutes;
  final String steps;
  final String? recommendedReason;
}

class TherapyProgressModel {
  const TherapyProgressModel({
    required this.therapyId,
    required this.lastCompletedStep,
    required this.status,
    this.reflectionNote,
    this.timerRemainingSeconds,
    this.timerStartedAt,
    this.timerIsRunning = false,
    this.createdAt,
    this.updatedAt,
  });

  factory TherapyProgressModel.fromJson(Map<String, dynamic> json) {
    return TherapyProgressModel(
      therapyId: json['therapy_id'] as int,
      lastCompletedStep: json['last_completed_step'] as int? ?? 0,
      status: json['status'] as String? ?? 'not_started',
      reflectionNote: json['reflection_note'] as String?,
      timerRemainingSeconds: json['timer_remaining_seconds'] as int?,
      timerStartedAt: json['timer_started_at'] == null
          ? null
          : DateTime.tryParse(json['timer_started_at'] as String),
      timerIsRunning: json['timer_is_running'] as bool? ?? false,
      createdAt: json['created_at'] == null
          ? null
          : DateTime.tryParse(json['created_at'] as String),
      updatedAt: json['updated_at'] == null
          ? null
          : DateTime.tryParse(json['updated_at'] as String),
    );
  }

  final int therapyId;
  final int lastCompletedStep;
  final String status;
  final String? reflectionNote;
  final int? timerRemainingSeconds;
  final DateTime? timerStartedAt;
  final bool timerIsRunning;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  bool get isCompleted => status == 'completed';
}
