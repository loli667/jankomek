import '../core/api_client.dart';
import '../models/self_checkin.dart';

class SelfCheckService {
  Future<List<SelfCheckinModel>> fetchHistory(String token) async {
    final client = ApiClient(token);
    final data = await client.get('/self-checkin/');
    final list = data as List<dynamic>;
    return list
        .map((item) => SelfCheckinModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<SelfCheckinModel> createEntry(
      String token, String emotion, String? body, String? thought) async {
    final client = ApiClient(token);
    final response = await client.post('/self-checkin/', {
      'emotion': emotion,
      'body_state': body,
      'thought': thought,
    });
    return SelfCheckinModel.fromJson(response as Map<String, dynamic>);
  }
}
