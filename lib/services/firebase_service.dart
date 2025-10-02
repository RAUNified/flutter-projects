import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'user_session.dart';
import 'api_constants.dart';
import 'firebase_notification_service.dart';
import 'app_config.dart';

class FirebaseService {
  static FirebaseMessaging? _messaging;
  static String? _currentToken;
  static bool _fcmAvailable = false;
  
  // Initialize Firebase
  static Future<void> initializeFirebase() async {
    try {
      // Initialize Firebase
      await Firebase.initializeApp();
      print('✅ Firebase Core initialized successfully');
      
      // Print configuration summary
      print('🔧 App Configuration: ${AppConfig.getConfigSummary()}');
      
      // Force FCM initialization
      print('🚀 Forcing FCM initialization...');
      
      // Initialize Firebase Messaging with comprehensive error handling
      try {
        _messaging = FirebaseMessaging.instance;
        
        // Initialize local notifications first (this should always work)
        await FirebaseNotificationService.initializeLocalNotifications();
        
        // Force FCM initialization regardless of internet check
        print('🔄 Attempting FCM initialization...');
        bool fcmInitialized = await _initializeFCMWithFallback();
        
        if (fcmInitialized) {
          print('✅ Firebase Cloud Messaging initialized successfully');
          _fcmAvailable = true;
        } else {
          print('⚠️  FCM initialization failed - continuing without push notifications');
          _fcmAvailable = false;
        }
        
      } catch (messagingError) {
        print('⚠️  Firebase Messaging initialization failed: $messagingError');
        print('ℹ️  App will continue without push notifications');
        _fcmAvailable = false;
      }
      
    } catch (e) {
      print('❌ Firebase initialization failed: $e');
    }
  }
  
  // Initialize FCM with multiple fallback strategies
  static Future<bool> _initializeFCMWithFallback() async {
    try {
      // Strategy 1: Try permissions first
      bool permissionsGranted = await _requestNotificationPermissions();
      if (!permissionsGranted) {
        print('❌ Notification permissions not granted');
        return false;
      }
      
      // Strategy 2: Try to get FCM token with shorter timeout
      String? token = await _getFCMToken();
      if (token != null) {
        // Strategy 3: Set up message handlers
        _setupMessageHandlers();
        return true;
      }
      
      return false;
    } catch (e) {
      print('❌ FCM fallback initialization failed: $e');
      return false;
    }
  }
  
  // Request notification permissions
  static Future<bool> _requestNotificationPermissions() async {
    try {
      if (_messaging == null) {
        print('⚠️  Firebase Messaging not initialized, skipping permissions');
        return false;
      }
      
      NotificationSettings settings = await _messaging!.requestPermission(
        alert: true,
        announcement: false,
        badge: true,
        carPlay: false,
        criticalAlert: false,
        provisional: false,
        sound: true,
      ).timeout(const Duration(seconds: 5)); // Shorter timeout
      
      print('📱 Notification permission status: ${settings.authorizationStatus}');
      
      if (settings.authorizationStatus == AuthorizationStatus.authorized) {
        print('✅ User granted notification permissions');
        return true;
      } else if (settings.authorizationStatus == AuthorizationStatus.provisional) {
        print('⚠️ User granted provisional notification permissions');
        return true;
      } else {
        print('❌ User declined or has not accepted notification permissions');
        return false;
      }
    } catch (e) {
      print('❌ Error requesting notification permissions: $e');
      print('ℹ️  This is normal in emulator without proper Google Play Services');
      return false;
    }
  }
  
  // Get FCM token
  static Future<String?> _getFCMToken() async {
    try {
      _currentToken = await _messaging!.getToken(
        vapidKey: null, // Use default vapid key
      ).timeout(const Duration(seconds: 5)); // Shorter timeout for faster failure
      print('🔑 FCM Token: $_currentToken');
      return _currentToken;
    } catch (e) {
      print('❌ Error getting FCM token: $e');
      print('ℹ️  This is normal in emulator without internet connectivity');
      return null;
    }
  }
  
  // Get current FCM token (public method)
  static Future<String?> getCurrentToken() async {
    if (!_fcmAvailable) {
      print('ℹ️  FCM not available, returning null token');
      return null;
    }
    
    if (_currentToken != null) {
      return _currentToken;
    }
    return await _getFCMToken();
  }
  
  // Check if FCM is available
  static bool isFCMAvailable() {
    return _fcmAvailable;
  }
  
  // Send FCM token to backend
  static Future<void> sendTokenToBackend({
    required int userId,
    required String userPhone,
    required String userEmail,
  }) async {
    try {
      if (!_fcmAvailable) {
        print('ℹ️  FCM not available, skipping token send to backend');
        return;
      }
      
      String? token = await getCurrentToken();
      if (token == null) {
        print('❌ No FCM token available to send to backend');
        return;
      }
      
      final response = await http.post(
        Uri.parse('${ApiConstants.baseUrl}/users/fcm-token'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: json.encode({
          'userId': userId,
          'userPhone': userPhone,
          'userEmail': userEmail,
          'fcmToken': token,
          'deviceType': defaultTargetPlatform == TargetPlatform.android ? 'ANDROID' : 'iOS',
          'appVersion': '1.0.0',
        }),
      ).timeout(const Duration(seconds: 10));
      
      if (response.statusCode == 200) {
        print('✅ FCM token sent to backend successfully');
      } else {
        print('❌ Failed to send FCM token to backend: ${response.statusCode}');
        print('Response: ${response.body}');
      }
    } catch (e) {
      print('❌ Error sending FCM token to backend: $e');
    }
  }
  
  // Setup message handlers
  static void _setupMessageHandlers() {
    try {
      // Handle messages when app is in foreground
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        print('📱 Received foreground message: ${message.notification?.title}');
        _handleForegroundMessage(message);
      });
      
      // Handle messages when app is in background but not terminated
      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        print('📱 App opened from background message: ${message.notification?.title}');
        _handleBackgroundMessage(message);
      });
      
      // Handle messages when app is completely terminated
      FirebaseMessaging.instance.getInitialMessage().then((RemoteMessage? message) {
        if (message != null) {
          print('📱 App opened from terminated state: ${message.notification?.title}');
          _handleTerminatedMessage(message);
        }
      });
      
      // Listen for token refresh
      _messaging!.onTokenRefresh.listen((newToken) {
        print('🔄 FCM token refreshed: $newToken');
        _currentToken = newToken;
        // Send updated token to backend
        if (UserSession.isLoggedIn) {
          sendTokenToBackend(
            userId: UserSession.currentUserId,
            userPhone: UserSession.currentUserPhone,
            userEmail: UserSession.currentUserEmail ?? '',
          );
        }
      });
      
    } catch (e) {
      print('❌ Error setting up message handlers: $e');
    }
  }
  
  // Handle foreground messages
  static void _handleForegroundMessage(RemoteMessage message) {
    try {
      // Show local notification for foreground messages
      _showLocalNotification(message);
      
      // Handle booking status updates
      if (message.data.containsKey('bookingId')) {
        _handleBookingStatusUpdate(message.data);
      }
    } catch (e) {
      print('❌ Error handling foreground message: $e');
    }
  }
  
  // Handle background messages
  static void _handleBackgroundMessage(RemoteMessage message) {
    try {
      // Navigate to specific screen based on message type
      if (message.data.containsKey('bookingId')) {
        // Navigate to booking details or history
        _navigateToBookingDetails(message.data['bookingId']);
      }
    } catch (e) {
      print('❌ Error handling background message: $e');
    }
  }
  
  // Handle terminated messages
  static void _handleTerminatedMessage(RemoteMessage message) {
    try {
      // App was opened from terminated state
      _handleBackgroundMessage(message);
    } catch (e) {
      print('❌ Error handling terminated message: $e');
    }
  }
  
  // Show local notification
  static void _showLocalNotification(RemoteMessage message) {
    // Show notification using Firebase notification service
    FirebaseNotificationService.showFirebaseNotification(message);
  }
  
  // Handle booking status updates
  static void _handleBookingStatusUpdate(Map<String, dynamic> data) {
    try {
      String? bookingId = data['bookingId'];
      String? status = data['status'];
      String? actionType = data['actionType'];
      
      print('📋 Booking update - ID: $bookingId, Status: $status, Action: $actionType');
      
      // Trigger app refresh or specific actions based on booking status
      // This can integrate with your existing booking status service
    } catch (e) {
      print('❌ Error handling booking status update: $e');
    }
  }
  
  // Navigate to booking details
  static void _navigateToBookingDetails(String bookingId) {
    print('🧭 Navigate to booking details: $bookingId');
    // Implement navigation logic here
  }
  
  // Subscribe to topic (for future use)
  static Future<void> subscribeToTopic(String topic) async {
    try {
      await _messaging!.subscribeToTopic(topic);
      print('✅ Subscribed to topic: $topic');
    } catch (e) {
      print('❌ Error subscribing to topic $topic: $e');
    }
  }
  
  // Unsubscribe from topic
  static Future<void> unsubscribeFromTopic(String topic) async {
    try {
      await _messaging!.unsubscribeFromTopic(topic);
      print('✅ Unsubscribed from topic: $topic');
    } catch (e) {
      print('❌ Error unsubscribing from topic $topic: $e');
    }
  }
  
  // Check if Firebase is initialized
  static bool get isInitialized => _messaging != null;
  
  // Get current token synchronously (if available)
  static String? get currentToken => _currentToken;
}
