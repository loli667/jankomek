import 'package:flutter/foundation.dart';

import '../models/chat_message.dart';
import '../services/chat_service.dart';

class ChatProvider extends ChangeNotifier {
  final _service = ChatService();
  final List<ChatMessageModel> messages = [];
  bool sending = false;

  Future<void> send(String token, String text) async {
    final localMessage = ChatMessageModel(
      id: DateTime.now().millisecondsSinceEpoch,
      role: 'user',
      content: text,
    );
    messages.add(localMessage);
    sending = true;
    notifyListeners();
    try {
      final response = await _service.sendMessage(token, text);
      messages.add(response);
    } finally {
      sending = false;
      notifyListeners();
    }
  }
}
