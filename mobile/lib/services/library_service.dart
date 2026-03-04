import '../core/api_client.dart';
import '../models/resource_item.dart';

class LibraryService {
  Future<List<ResourceItemModel>> fetchBooks(String token,
      {String? mood}) async {
    final client = ApiClient(token);
    final query = mood != null
        ? '?mood=${Uri.encodeQueryComponent(mood)}'
        : '';
    final data = await client.get('/library/books$query');
    final list = data as List<dynamic>;
    return list
        .map((item) => ResourceItemModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
