class ChatMessageModel {
  const ChatMessageModel({
    required this.id,
    required this.role,
    required this.content,
  });

  factory ChatMessageModel.fromJson(Map<String, dynamic> json) {
    return ChatMessageModel(
      id: json['id'] as int,
      role: json['role'] as String,
      content: json['content'] as String,
    );
  }

  final int id;
  final String role;
  final String content;
}
