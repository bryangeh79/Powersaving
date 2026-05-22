import '../core/api_client.dart';

class DeviceService {
  final ApiClient _client;

  DeviceService(this._client);

  /// Register a new device for power tracking.
  Future<Map<String, dynamic>> registerDevice({
    required String deviceId,
    required String platform,
    required String model,
  }) async {
    final response = await _client.post('/devices', body: {
      'deviceId': deviceId,
      'platform': platform,
      'model': model,
    });

    if (!response.isSuccess) {
      throw ApiException(
        response.error ?? 'Device registration failed',
        response.statusCode,
      );
    }
    return response.data ?? {};
  }

  /// List all registered devices for the current user.
  Future<List<Map<String, dynamic>>> listDevices() async {
    final response = await _client.get('/devices');

    if (!response.isSuccess) {
      throw ApiException(
        response.error ?? 'Failed to fetch devices',
        response.statusCode,
      );
    }

    final data = response.data;
    if (data == null) return [];
    final list = data['devices'] ?? data['data'] ?? [];
    return List<Map<String, dynamic>>.from(list);
  }
}
