import '../core/api_client.dart';
import '../models/crisis.dart';

class CrisisService {
  Future<CrisisPayloadModel> fetchCrisisData(String token) async {
    final client = ApiClient(token);
    final data = await client.get('/crisis/');
    return CrisisPayloadModel.fromJson(data as Map<String, dynamic>);
  }
}
