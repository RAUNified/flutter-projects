import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'firebase_notification_service.dart';

class FirebaseServiceLite {
  // Simple Firebase initialization without FCM
  static Future<void> initializeFirebaseWithoutFCM() async {
    try {
      // Initialize Firebase Core only
      await Firebase.initializeApp();
      print('✅ Firebase Core initialized successfully');
      
      // Initialize local notifications only
      await FirebaseNotificationService.initializeLocalNotifications();
      print('✅ Local notifications initialized (FCM disabled)');
      
      print('ℹ️  Running in development mode - FCM disabled');
      
    } catch (e) {
      print('❌ Firebase Core initialization failed: $e');
    }
  }
  
  // Dummy methods for compatibility
  static Future<String?> getCurrentToken() async {
    if (kDebugMode) {
      print('ℹ️  FCM disabled in development - returning null token');
    }
    return null;
  }
  
  static Future<void> sendTokenToBackend({
    required int userId,
    required String userPhone,
    required String userEmail,
  }) async {
    if (kDebugMode) {
      print('ℹ️  FCM disabled in development - skipping token send');
    }
  }
  
  static bool isFCMAvailable() {
    return false; // Always false in lite mode
  }
}
