import 'package:flutter/foundation.dart';

import '../models/mood.dart';
import '../services/mood_service.dart';

class MoodProvider extends ChangeNotifier {
  final _service = MoodService();
  List<MoodEntryModel> entries = [];
  bool loading = false;

  Future<void> loadEntries(String token) async {
    loading = true;
    notifyListeners();
    try {
      entries = await _service.fetchEntries(token);
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> addEntry(String token, int score, String? note) async {
    final entry = await _service.addEntry(token, score, note);
    entries = [entry, ...entries];
    notifyListeners();
  }

  double get averageMood {
    if (entries.isEmpty) return 0;
    final total = entries.fold<int>(0, (sum, item) => sum + item.moodScore);
    return total / entries.length;
  }
}
