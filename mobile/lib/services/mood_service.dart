import '../core/api_client.dart';
import '../models/mood.dart';

class MoodService {
  Future<List<MoodEntryModel>> fetchEntries(String token) async {
    final client = ApiClient(token);
    final data = await client.get('/mood/');
    final list = data as List<dynamic>;
    return list
        .map((item) => MoodEntryModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<MoodEntryModel> addEntry(
    String token,
    int score,
    String? note, {
    String? emotionLabel,
    int? energyLevel,
    double? sleepHours,
    List<String> triggers = const [],
    String? helpfulAction,
  }) async {
    final client = ApiClient(token);
    final data = await client.post('/mood/', {
      'mood_score': score,
      'note': note,
      'emotion_label': emotionLabel,
      'energy_level': energyLevel,
      'sleep_hours': sleepHours,
      'triggers': triggers,
      'helpful_action': helpfulAction,
    });
    return MoodEntryModel.fromJson(data as Map<String, dynamic>);
  }
}
