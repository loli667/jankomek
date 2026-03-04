import '../core/api_client.dart';
import '../models/chat_message.dart';

class ChatService {
  Future<List<ChatMessageModel>> fetchMessages(
    String token, {
    int limit = 30,
  }) async {
    final client = ApiClient(token);
    final data = await client.get('/chat/?limit=$limit');
    return (data as List<dynamic>)
        .map((item) => ChatMessageModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<ChatMessageModel> sendMessage(String token, String text) async {
    final client = ApiClient(token);
    final data = await client.post('/chat/', {
      'message': text,
    });
    return ChatMessageModel.fromJson(data as Map<String, dynamic>);
  }
}
