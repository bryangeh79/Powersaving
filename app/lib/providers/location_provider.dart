import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import '../core/api_client.dart';
import '../core/constants.dart';
import '../services/location_service.dart';

class LocationProvider extends ChangeNotifier {
  final LocationService _locationService;
  final ApiClient _apiClient;

  Position? _currentPosition;
  bool _isTracking = false;
  List<Position> _history = [];
  String? _error;

  LocationProvider(this._locationService, this._apiClient);

  // ── Getters ───────────────────────────────────────────────────────────────
  Position? get currentPosition => _currentPosition;
  bool get isTracking => _isTracking;
  List<Position> get history => List.unmodifiable(_history);
  String? get error => _error;

  /// Fetch the current location once and update state.
  Future<void> fetchCurrentLocation() async {
    try {
      final position = await _locationService.getCurrentLocation();
      _currentPosition = position;
      _error = null;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  /// Start background location tracking.
  Future<void> startTracking() async {
    if (_isTracking) return;

    try {
      await _locationService.getCurrentLocation(); // ensure permissions granted
      _isTracking = true;
      notifyListeners();

      _locationService.startBackgroundTracking((Position position) {
        _currentPosition = position;
        _history.add(position);

        // Trim history to limit
        if (_history.length > AppConstants.locationHistoryLimit) {
          _history = _history.sublist(
            _history.length - AppConstants.locationHistoryLimit,
          );
        }

        notifyListeners();
      });
    } catch (e) {
      _error = e.toString();
      _isTracking = false;
      notifyListeners();
    }
  }

  /// Stop background location tracking.
  void stopTracking() {
    _locationService.stopTracking();
    _isTracking = false;
    notifyListeners();
  }

  /// Fetch stored locations for a given device from the server.
  Future<List<Map<String, dynamic>>> fetchLocations(String deviceId) async {
    try {
      final response = await _apiClient.get('/locations/$deviceId');
      if (response.isSuccess) {
        final data = response.data;
        if (data != null) {
          final list = data['locations'] ?? data['data'] ?? [];
          return List<Map<String, dynamic>>.from(list);
        }
      }
      return [];
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return [];
    }
  }

  /// Clear the stored location history.
  void clearHistory() {
    _history.clear();
    notifyListeners();
  }
}
