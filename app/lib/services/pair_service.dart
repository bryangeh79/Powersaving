import '../core/api_client.dart';

class PairService {
  final ApiClient _client;

  PairService(this._client);

  /// Create a new pairing (mode: "create" for host, or other modes).
  Future<Map<String, dynamic>> createPair(String mode) async {
    final response = await _client.post('/pairs', body: {
      'mode': mode,
    });

    if (!response.isSuccess) {
      throw ApiException(
        response.error ?? 'Failed to create pair',
        response.statusCode,
      );
    }
    return response.data ?? {};
  }

  /// Join an existing pair using a 6-character code.
  Future<Map<String, dynamic>> joinPair(String pairCode) async {
    final response = await _client.post('/pairs/join', body: {
      'code': pairCode,
    });

    if (!response.isSuccess) {
      throw ApiException(
        response.error ?? 'Failed to join pair',
        response.statusCode,
      );
    }
    return response.data ?? {};
  }

  /// List all pairs the current user belongs to.
  Future<List<Map<String, dynamic>>> listPairs() async {
    final response = await _client.get('/pairs');

    if (!response.isSuccess) {
      throw ApiException(
        response.error ?? 'Failed to fetch pairs',
        response.statusCode,
      );
    }

    final data = response.data;
    if (data == null) return [];
    final list = data['pairs'] ?? data['data'] ?? [];
    return List<Map<String, dynamic>>.from(list);
  }

  /// Delete (unpair / leave) a pair by its ID.
  Future<void> deletePair(String pairId) async {
    final response = await _client.delete('/pairs/$pairId');

    if (!response.isSuccess) {
      throw ApiException(
        response.error ?? 'Failed to delete pair',
        response.statusCode,
      );
    }
  }
}
