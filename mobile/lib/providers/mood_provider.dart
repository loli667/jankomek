import 'package:flutter/foundation.dart';

import '../models/mood.dart';
import '../services/mood_service.dart';

class MoodProvider extends ChangeNotifier {
  final _service = MoodService();
  List<MoodEntryModel> entries = [];
  bool loading = false;
  String? errorMessage;

  Future<void> loadEntries(String token) async {
    loading = true;
    errorMessage = null;
    notifyListeners();
    try {
      entries = await _service.fetchEntries(token);
    } catch (e) {
      errorMessage = e.toString();
      rethrow;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> addEntry(
    String token,
    int score,
    String? note, {
    String? emotionLabel,
    int? energyLevel,
    double? sleepHours,
    List<String> triggers = const [],
    String? helpfulAction,
  }) async {
    final entry = await _service.addEntry(
      token,
      score,
      note,
      emotionLabel: emotionLabel,
      energyLevel: energyLevel,
      sleepHours: sleepHours,
      triggers: triggers,
      helpfulAction: helpfulAction,
    );
    entries = [entry, ...entries];
    notifyListeners();
  }

  double get averageMood {
    if (entries.isEmpty) return 0;
    final total = entries.fold<int>(0, (sum, item) => sum + item.moodScore);
    return total / entries.length;
  }
}
