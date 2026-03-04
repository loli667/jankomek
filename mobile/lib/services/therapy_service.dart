import '../core/api_client.dart';
import '../models/therapy.dart';

class TherapyService {
  Future<List<TherapyModel>> fetchPractices(String token) async {
    final client = ApiClient(token);
    final data = await client.get('/therapy/');
    final list = data as List<dynamic>;
    return list
        .map((item) => TherapyModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<List<TherapyModel>> recommend(String token, int moodScore) async {
    final client = ApiClient(token);
    final data = await client.get('/therapy/recommendations/$moodScore');
    final list = data as List<dynamic>;
    return list
        .map((item) => TherapyModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<TherapyProgressModel?> fetchProgress(
      String token, int therapyId) async {
    final client = ApiClient(token);
    final data = await client.get('/therapy/progress/$therapyId');
    if (data == null) {
      return null;
    }
    return TherapyProgressModel.fromJson(data as Map<String, dynamic>);
  }

  Future<TherapyProgressModel> saveProgress(
    String token, {
    required int therapyId,
    required int lastCompletedStep,
    required String status,
    String? reflectionNote,
    int? timerRemainingSeconds,
    DateTime? timerStartedAt,
    bool timerIsRunning = false,
  }) async {
    final client = ApiClient(token);
    final data = await client.post('/therapy/progress', {
      'therapy_id': therapyId,
      'last_completed_step': lastCompletedStep,
      'status': status,
      'reflection_note': reflectionNote,
      'timer_remaining_seconds': timerRemainingSeconds,
      'timer_started_at': timerStartedAt?.toUtc().toIso8601String(),
      'timer_is_running': timerIsRunning,
    });
    return TherapyProgressModel.fromJson(data as Map<String, dynamic>);
  }
}
