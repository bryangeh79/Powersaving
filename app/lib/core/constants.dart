import 'package:flutter/material.dart';

class AppConstants {
  AppConstants._();

  static const String appName = 'PowerSaving';

  // Android emulator uses 10.0.2.2 to reach host localhost.
  // Change to http://localhost:3000 for iOS simulator or web.
  static const String baseUrl = 'http://10.0.2.2:3000/api/v1';

  static const Color primaryColor = Color(0xFF7C3AED);
  static const Color secondaryColor = Color(0xFF1E1B2E);
  static const Color accentColor = Color(0xFF3B82F6);
  static const Color errorColor = Color(0xFFEF4444);
  static const Color successColor = Color(0xFF10B981);
  static const Color backgroundColor = Color(0xFF0F0D1A);
  static const Color surfaceColor = Color(0xFF1A1728);
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFF9CA3AF);

  static const Duration websocketReconnectDelay = Duration(seconds: 3);
  static const Duration locationUpdateInterval = Duration(seconds: 30);
  static const int locationHistoryLimit = 100;
}
