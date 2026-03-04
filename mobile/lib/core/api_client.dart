import 'dart:convert';

import 'package:http/http.dart' as http;

import 'constants.dart';

class ApiException implements Exception {
  ApiException(this.message, {required this.statusCode});

  final String message;
  final int statusCode;

  @override
  String toString() => message;
}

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

  Future<dynamic> delete(String path) async {
    final response = await http.delete(
      Uri.parse('${AppConstants.apiBaseUrl}$path'),
      headers: _headers(),
    );
    return _decode(response);
  }

  dynamic _decode(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return response.body.isEmpty ? null : jsonDecode(response.body);
    }

    throw ApiException(
      _extractMessage(response),
      statusCode: response.statusCode,
    );
  }

  String _extractMessage(http.Response response) {
    if (response.body.isEmpty) {
      return 'Сұрау сәтсіз аяқталды: ${response.statusCode}';
    }

    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        final detail = decoded['detail'];
        if (detail is String && detail.isNotEmpty) {
          return detail;
        }
        if (detail is List) {
          final messages = detail
              .map((item) {
                if (item is Map<String, dynamic>) {
                  return item['msg']?.toString();
                }
                return item?.toString();
              })
              .whereType<String>()
              .where((message) => message.isNotEmpty)
              .toList();

          if (messages.isNotEmpty) {
            return messages.join('\n');
          }
        }
      }
    } catch (_) {
      return response.body;
    }

    return 'Сұрау сәтсіз аяқталды: ${response.statusCode}';
  }
}
