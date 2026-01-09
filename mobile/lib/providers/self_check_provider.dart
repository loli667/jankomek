import 'package:flutter/foundation.dart';

import '../models/self_checkin.dart';
import '../services/self_check_service.dart';

class SelfCheckProvider extends ChangeNotifier {
  final _service = SelfCheckService();
  List<SelfCheckinModel> entries = [];
  bool loading = false;

  Future<void> load(String token) async {
    loading = true;
    notifyListeners();
    try {
      entries = await _service.fetchHistory(token);
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> add(
      String token, String emotion, String? body, String? thought) async {
    final entry = await _service.createEntry(token, emotion, body, thought);
    entries = [entry, ...entries];
    notifyListeners();
  }
}
