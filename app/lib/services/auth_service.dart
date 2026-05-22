import 'package:shared_preferences/shared_preferences.dart';
import '../core/api_client.dart';

class AuthService {
  final ApiClient _client;

  AuthService(this._client);

  static const String _tokenKey = 'auth_token';
  static const String _userKey = 'auth_user';

  // â”€â”€ Register â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  Future<Map<String, dynamic>> register({
    required String email,
    required String password,
    required String phone,
  }) async {
    final response = await _client.post('/auth/register', body: {
      'email': email,
      'password': password,
      'phone': phone,
    });

    if (!response.isSuccess) {
      throw ApiException(
        response.error ?? 'Registration failed',
        response.statusCode,
      );
    }

    final data = response.data ?? {};
    if (data.containsKey('token')) {
      await _saveToken(data['token'] as String);
      _client.setToken(data['token'] as String);
    }
    return data;
  }

  // â”€â”€ Login â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final response = await _client.post('/auth/login', body: {
      'email': email,
      'password': password,
    });

    if (!response.isSuccess) {
      throw ApiException(
        response.error ?? 'Login failed',
        response.statusCode,
      );
    }

    final data = response.data ?? {};
    if (data.containsKey('token')) {
      await _saveToken(data['token'] as String);
      _client.setToken(data['token'] as String);
    }
    return data;
  }

  // â”€â”€ Send OTP â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  Future<Map<String, dynamic>> sendOtp(String phone) async {
    final response = await _client.post('/auth/send-otp', body: {
      'phone': phone,
    });

    if (!response.isSuccess) {
      throw ApiException(
        response.error ?? 'Failed to send OTP',
        response.statusCode,
      );
    }

    return response.data ?? {};
  }

  // â”€â”€ Verify OTP â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  Future<Map<String, dynamic>> verifyOtp({
    required String phone,
    required String code,
  }) async {
    final response = await _client.post('/auth/verify-otp', body: {
      'phone': phone,
      'code': code,
    });

    if (!response.isSuccess) {
      throw ApiException(
        response.error ?? 'OTP verification failed',
        response.statusCode,
      );
    }

    final data = response.data ?? {};
    if (data.containsKey('token')) {
      await _saveToken(data['token'] as String);
      _client.setToken(data['token'] as String);
    }
    return data;
  }

  // â”€â”€ Token persistence â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  Future<bool> hasToken() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userKey);
    _client.setToken(null);
  }

  Future<void> _saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  Future<void> saveUser(Map<String, dynamic> user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userKey, user.toString());
  }
}



