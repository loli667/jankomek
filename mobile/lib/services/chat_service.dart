import '../core/api_client.dart';
import '../models/chat_message.dart';

class ChatService {
  Future<ChatMessageModel> sendMessage(String token, String text) async {
    final client = ApiClient(token);
    final data = await client.post('/chat/', {
      'message': text,
    });
    return ChatMessageModel.fromJson(data as Map<String, dynamic>);
  }
}
