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
}
