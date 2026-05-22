import 'package:flutter/foundation.dart';
import '../core/api_client.dart';

class SubscriptionProvider extends ChangeNotifier {
  final ApiClient _apiClient;

  Map<String, dynamic>? _subscription;
  bool _isLoading = false;
  String? _error;

  SubscriptionProvider(this._apiClient);

  // ── Getters ───────────────────────────────────────────────────────────────
  Map<String, dynamic>? get subscription => _subscription;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Fetch the current subscription details for the authenticated user.
  Future<void> fetchSubscription() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiClient.get('/subscription');
      if (response.isSuccess) {
        _subscription = response.data;
      } else {
        _error = response.error ?? 'Failed to fetch subscription';
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Create a Stripe Checkout session URL for purchasing a subscription.
  ///
  /// [basePairs] – number of base device pairs included.
  /// [extraPairs] – number of extra device pairs to add.
  Future<String?> createCheckoutUrl({
    required int basePairs,
    required int extraPairs,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiClient.post('/subscription/checkout', body: {
        'basePairs': basePairs,
        'extraPairs': extraPairs,
      });

      if (response.isSuccess) {
        final data = response.data;
        return data?['url'] as String?;
      } else {
        _error = response.error ?? 'Failed to create checkout URL';
        return null;
      }
    } catch (e) {
      _error = e.toString();
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
