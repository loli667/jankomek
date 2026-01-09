import 'dart:convert';

import 'package:http/http.dart' as http;

import 'constants.dart';

class ApiClient {
  ApiClient(this._token);

  final String? _token;

  Map<String, String> _headers() {
    return {
      'Content-Type': 'application/json',
      if (_token != null) 'Authorization': 'Bearer $_token',
    };
  }

  Future<dynamic> get(String path) async {
    final response = await http.get(
      Uri.parse('${AppConstants.apiBaseUrl}$path'),
      headers: _headers(),
    );
    return _decode(response);
  }

  Future<dynamic> post(String path, [Map<String, dynamic>? data]) async {
    final response = await http.post(
      Uri.parse('${AppConstants.apiBaseUrl}$path'),
      headers: _headers(),
      body: data == null ? null : jsonEncode(data),
    );
    return _decode(response);
  }

  Future<dynamic> patch(String path, Map<String, dynamic> data) async {
    final response = await http.patch(
      Uri.parse('${AppConstants.apiBaseUrl}$path'),
      headers: _headers(),
      body: jsonEncode(data),
    );
    return _decode(response);
  }

  dynamic _decode(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return response.body.isEmpty ? null : jsonDecode(response.body);
    }
    throw Exception('Request failed: ${response.statusCode}');
  }
}
