import 'dart:async';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import '../core/api_client.dart';
import '../core/constants.dart';

class LocationService {
  final ApiClient _client;
  StreamSubscription<Position>? _positionSubscription;
  bool _isTracking = false;

  LocationService(this._client);

  /// Get the user's current location once.
  Future<Position> getCurrentLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw LocationServiceException('Location services are disabled');
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw LocationServiceException('Location permission denied');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw LocationServiceException(
          'Location permission permanently denied');
    }

    return await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 10,
      ),
    );
  }

  /// Convert a Position to a human-readable address string.
  Future<String> getAddressFromPosition(Position position) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );
      if (placemarks.isNotEmpty) {
        final p = placemarks.first;
        return '${p.street ?? ''}, ${p.locality ?? ''}, ${p.country ?? ''}'
            .replaceAll(RegExp(r'^,\s*|,\s*$'), '');
      }
    } catch (_) {
      // fall through
    }
    return '${position.latitude.toStringAsFixed(6)}, '
        '${position.longitude.toStringAsFixed(6)}';
  }

  /// Start tracking the user's location in the background.
  /// Calls [onLocationChanged] each time a new position is available.
  void startBackgroundTracking(
      void Function(Position) onLocationChanged) {
    if (_isTracking) return;
    _isTracking = true;

    _positionSubscription = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 10,
        timeLimit: Duration(seconds: 30),
      ),
    ).listen(
      (Position position) {
        onLocationChanged(position);
      },
      onError: (Object error) {
        // Log or handle stream errors
        _isTracking = false;
      },
      cancelOnError: false,
    );
  }

  /// Stop the background location tracking.
  void stopTracking() {
    _isTracking = false;
    _positionSubscription?.cancel();
    _positionSubscription = null;
  }

  bool get isTracking => _isTracking;

  /// Send a location update to the server.
  Future<void> sendLocationUpdate(Position position) async {
    final response = await _client.post('/locations', body: {
      'latitude': position.latitude,
      'longitude': position.longitude,
      'accuracy': position.accuracy,
      'speed': position.speed,
      'timestamp': position.timestamp?.millisecondsSinceEpoch,
    });

    if (!response.isSuccess) {
      throw LocationServiceException(
        response.error ?? 'Failed to send location update',
      );
    }
  }
}

class LocationServiceException implements Exception {
  final String message;
  LocationServiceException(this.message);

  @override
  String toString() => 'LocationServiceException: $message';
}
