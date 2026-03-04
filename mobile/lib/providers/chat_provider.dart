import 'package:flutter/foundation.dart';

import '../models/chat_message.dart';
import '../services/chat_service.dart';

class ChatProvider extends ChangeNotifier {
  final _service = ChatService();
  final List<ChatMessageModel> messages = [];
  String? _loadedForToken;
  bool loadingHistory = false;
  bool sending = false;
  String? errorMessage;

  Future<void> loadHistory(String token) async {
    if (loadingHistory || _loadedForToken == token) {
      return;
    }

    loadingHistory = true;
    errorMessage = null;
    if (_loadedForToken != token) {
      messages.clear();
    }
    notifyListeners();

    try {
      final history = await _service.fetchMessages(token);
      if (messages.isEmpty) {
        messages
          ..clear()
          ..addAll(history);
      } else {
        final existingIds = messages.map((message) => message.id).toSet();
        final mergedHistory = history
            .where((message) => !existingIds.contains(message.id))
            .toList();
        messages.insertAll(0, mergedHistory);
      }
      _loadedForToken = token;
    } catch (e) {
      errorMessage = e.toString();
      rethrow;
    } finally {
      loadingHistory = false;
      notifyListeners();
    }
  }

  Future<void> send(String token, String text) async {
    _loadedForToken = token;
    errorMessage = null;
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
    } catch (e) {
      errorMessage = e.toString();
      rethrow;
    } finally {
      sending = false;
      notifyListeners();
    }
  }
}
