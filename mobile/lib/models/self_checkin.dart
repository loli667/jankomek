class SelfCheckinModel {
  const SelfCheckinModel({
    required this.emotion,
    this.bodyState,
    this.thought,
    this.createdAt,
  });

  factory SelfCheckinModel.fromJson(Map<String, dynamic> json) {
    return SelfCheckinModel(
      emotion: json['emotion'] as String,
      bodyState: json['body_state'] as String?,
      thought: json['thought'] as String?,
      createdAt: DateTime.tryParse(json['created_at'] as String? ?? ''),
    );
  }

  final String emotion;
  final String? bodyState;
  final String? thought;
  final DateTime? createdAt;
}
