class ChatSupportActionModel {
  const ChatSupportActionModel({
    required this.label,
    required this.kind,
    this.payload,
  });

  factory ChatSupportActionModel.fromJson(Map<String, dynamic> json) {
    return ChatSupportActionModel(
      label: json['label'] as String,
      kind: json['kind'] as String,
      payload: json['payload'] as String?,
    );
  }

  final String label;
  final String kind;
  final String? payload;
}

class ChatMessageModel {
  const ChatMessageModel({
    required this.id,
    required this.role,
    required this.content,
    this.detectedCrisis = false,
    this.supportActions = const [],
  });

  factory ChatMessageModel.fromJson(Map<String, dynamic> json) {
    final actions = json['support_actions'] as List<dynamic>? ?? [];
    return ChatMessageModel(
      id: json['id'] as int,
      role: json['role'] as String,
      content: json['content'] as String,
      detectedCrisis: json['detected_crisis'] as bool? ?? false,
      supportActions: actions
          .map((item) =>
              ChatSupportActionModel.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  final int id;
  final String role;
  final String content;
  final bool detectedCrisis;
  final List<ChatSupportActionModel> supportActions;
}
