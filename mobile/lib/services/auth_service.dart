import '../core/api_client.dart';
import '../models/user.dart';

class PasswordResetRequestResult {
  const PasswordResetRequestResult({
    required this.detail,
    required this.delivery,
    this.resetToken,
    this.expiresInMinutes,
  });

  final String detail;
  final String delivery;
  final String? resetToken;
  final int? expiresInMinutes;

  bool get hasInAppToken =>
      delivery == 'in_app' && (resetToken?.isNotEmpty ?? false);

  factory PasswordResetRequestResult.fromJson(Map<String, dynamic> json) {
    return PasswordResetRequestResult(
      detail: json['detail']?.toString() ??
          'Құпиясөзді қалпына келтіру сұрауы дайындалды.',
      delivery: json['delivery']?.toString() ?? 'none',
      resetToken: json['reset_token']?.toString(),
      expiresInMinutes: json['expires_in_minutes'] as int?,
    );
  }
}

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

  Future<PasswordResetRequestResult> requestPasswordReset(String email) async {
    final client = ApiClient(null);
    final response =
        await client.post('/auth/password/reset-request', {'email': email});
    return PasswordResetRequestResult.fromJson(
      response as Map<String, dynamic>,
    );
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

  Future<UserModel> completeOnboarding(
    String token, {
    required List<String> focusAreas,
    required List<String> supportGoals,
    required String preferredCheckInTime,
    required List<String> copingStrategies,
  }) async {
    final client = ApiClient(token);
    final response = await client.post('/users/me/onboarding', {
      'focus_areas': focusAreas,
      'support_goals': supportGoals,
      'preferred_check_in_time': preferredCheckInTime,
      'coping_strategies': copingStrategies,
      'privacy_version': '2026-03',
    });
    return UserModel.fromJson(response as Map<String, dynamic>);
  }

  Future<Map<String, dynamic>> exportMyData(String token) async {
    final client = ApiClient(token);
    final response = await client.get('/users/me/export');
    return response as Map<String, dynamic>;
  }

  Future<void> deleteAccount(String token) async {
    final client = ApiClient(token);
    await client.delete('/users/me');
  }
}
