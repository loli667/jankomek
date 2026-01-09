import '../core/api_client.dart';
import '../models/user.dart';

class AuthService {
  Future<String> login(String email, String password) async {
    final client = ApiClient(null);
    final response = await client.post('/auth/login', {
      'email': email,
      'password': password,
    });
    return response['access_token'] as String;
  }

  Future<void> register({
    required String email,
    required String password,
    required String fullName,
    int? age,
    String? emergencyPhone,
  }) async {
    final client = ApiClient(null);
    await client.post('/auth/register', {
      'email': email,
      'password': password,
      'full_name': fullName,
      'age': age,
      'emergency_phone': emergencyPhone,
    });
  }

  Future<void> requestPasswordReset(String email) async {
    final client = ApiClient(null);
    await client.post('/auth/password/reset-request', {'email': email});
  }

  Future<void> resetPassword(String token, String newPassword) async {
    final client = ApiClient(null);
    await client.post('/auth/password/reset', {
      'token': token,
      'new_password': newPassword,
    });
  }

  Future<UserModel> fetchProfile(String token) async {
    final client = ApiClient(token);
    final data = await client.get('/users/me');
    return UserModel.fromJson(data as Map<String, dynamic>);
  }

  Future<UserModel> updateProfile(
      String token, Map<String, dynamic> data) async {
    final client = ApiClient(token);
    final response = await client.patch('/users/me', data);
    return UserModel.fromJson(response as Map<String, dynamic>);
  }

  Future<void> changePassword(
      String token, String currentPassword, String newPassword) async {
    final client = ApiClient(token);
    await client.post('/users/me/change-password', {
      'current_password': currentPassword,
      'new_password': newPassword,
    });
  }
}
