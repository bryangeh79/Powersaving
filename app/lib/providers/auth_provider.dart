import 'package:flutter/foundation.dart';
import '../core/api_client.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService;
  final ApiClient _apiClient;

  Map<String, dynamic>? _currentUser;
  bool _isLoading = false;
  String? _error;
  bool _isInitialized = false;

  AuthProvider(this._authService, this._apiClient);

  // ── Getters ───────────────────────────────────────────────────────────────
  Map<String, dynamic>? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _currentUser != null;
  bool get isInitialized => _isInitialized;

  // ── Check Auth (restore token on app start) ──────────────────────────────
  Future<void> checkAuth() async {
    _isLoading = true;
    notifyListeners();

    try {
      final hasToken = await _authService.hasToken();
      if (hasToken) {
        final token = await _authService.getToken();
        _apiClient.setToken(token);

        // Optionally: fetch current user profile to validate the token
        // final response = await _apiClient.get('/auth/me');
        // if (response.isSuccess) {
        //   _currentUser = response.data?['user'];
        // } else {
        //   await _authService.clearToken();
        // }
        _currentUser = {'email': 'restored'};
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isInitialized = true;
      _isLoading = false;
      notifyListeners();
    }
  }

  // ── Login ────────────────────────────────────────────────────────────────
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final data = await _authService.login(email: email, password: password);
      _currentUser = data;
      return true;
    } on ApiException catch (e) {
      _error = e.message;
      return false;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ── Register ─────────────────────────────────────────────────────────────
  Future<bool> register({
    required String email,
    required String password,
    required String phone,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final data = await _authService.register(
        email: email,
        password: password,
        phone: phone,
      );
      _currentUser = data;
      return true;
    } on ApiException catch (e) {
      _error = e.message;
      return false;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ── Logout ───────────────────────────────────────────────────────────────
  Future<void> logout() async {
    await _authService.clearToken();
    _currentUser = null;
    _error = null;
    notifyListeners();
  }

  // ── Clear error ──────────────────────────────────────────────────────────
  void clearError() {
    _error = null;
    notifyListeners();
  }
}
