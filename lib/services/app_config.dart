import 'dart:io';
import 'package:flutter/foundation.dart';

class AppConfig {
  // Environment configuration
  static bool get isDebugMode => kDebugMode;
  static bool get isEmulator => _isRunningOnEmulator();
  static bool get isProduction => kReleaseMode;
  
  // FCM Configuration - Always enabled for testing
  static bool get enableFCM => true; // Always enable FCM
  
  // Network configuration
  static Duration get networkTimeout => const Duration(seconds: 10);
  static Duration get fcmTimeout => const Duration(seconds: 5);
  
  // Check if running on emulator
  static bool _isRunningOnEmulator() {
    // Check for emulator characteristics
    if (Platform.isAndroid) {
      // Common emulator characteristics
      return Platform.environment.containsKey('ANDROID_EMULATOR') ||
             Platform.environment['ANDROID_PRODUCT_NAME']?.contains('sdk') == true ||
             Platform.environment['ANDROID_MODEL']?.contains('Emulator') == true;
    }
    return false;
  }
  
  // Force enable FCM (useful for testing) - Always enabled now
  static void forceEnableFCM(bool enable) {
    // FCM is always enabled, this method is kept for compatibility
  }
  
  // Get configuration summary
  static Map<String, dynamic> getConfigSummary() {
    return {
      'isDebugMode': isDebugMode,
      'isEmulator': isEmulator,
      'isProduction': isProduction,
      'enableFCM': enableFCM,
      'networkTimeout': networkTimeout.inSeconds,
      'fcmTimeout': fcmTimeout.inSeconds,
    };
  }
}
