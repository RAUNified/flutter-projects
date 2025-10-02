import 'package:flutter/material.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'dart:convert';

class FirebaseNotificationService {
  static final FlutterLocalNotificationsPlugin _localNotifications = 
      FlutterLocalNotificationsPlugin();
  
  static bool _isInitialized = false;
  
  // Initialize local notifications
  static Future<void> initializeLocalNotifications() async {
    if (_isInitialized) return;
    
    try {
      // Android initialization
      const AndroidInitializationSettings initializationSettingsAndroid =
          AndroidInitializationSettings('@mipmap/ic_launcher');
      
      // iOS initialization
      const DarwinInitializationSettings initializationSettingsIOS =
          DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      );
      
      const InitializationSettings initializationSettings =
          InitializationSettings(
        android: initializationSettingsAndroid,
        iOS: initializationSettingsIOS,
      );
      
      await _localNotifications.initialize(
        initializationSettings,
        onDidReceiveNotificationResponse: _onNotificationTapped,
      );
      
      _isInitialized = true;
      print('✅ Local notifications initialized');
    } catch (e) {
      print('❌ Error initializing local notifications: $e');
    }
  }
  
  // Handle notification taps
  static void _onNotificationTapped(NotificationResponse notificationResponse) {
    try {
      final payload = notificationResponse.payload;
      print('📱 Notification tapped with payload: $payload');
      
      if (payload != null) {
        final data = json.decode(payload);
        _handleNotificationAction(data);
      }
    } catch (e) {
      print('❌ Error handling notification tap: $e');
    }
  }
  
  // Handle notification actions
  static void _handleNotificationAction(Map<String, dynamic> data) {
    try {
      String? actionType = data['actionType'];
      String? bookingId = data['bookingId'];
      
      print('🎯 Handling notification action: $actionType for booking: $bookingId');
      
      // Navigate to specific screens based on action type
      switch (actionType) {
        case 'BOOKING_ACCEPTED':
        case 'BOOKING_CONFIRMED':
          _navigateToBookingDetails(bookingId);
          break;
        case 'BOOKING_REJECTED':
        case 'BOOKING_CANCELLED':
          _navigateToBookingHistory();
          break;
        default:
          _navigateToHome();
      }
    } catch (e) {
      print('❌ Error handling notification action: $e');
    }
  }
  
  // Navigation methods (implement based on your routing)
  static void _navigateToBookingDetails(String? bookingId) {
    print('🧭 Navigate to booking details: $bookingId');
    // Implement navigation to booking details screen
  }
  
  static void _navigateToBookingHistory() {
    print('🧭 Navigate to booking history');
    // Implement navigation to booking history screen
  }
  
  static void _navigateToHome() {
    print('🧭 Navigate to home');
    // Implement navigation to home screen
  }
  
  // Show local notification for Firebase messages
  static Future<void> showFirebaseNotification(RemoteMessage message) async {
    try {
      await initializeLocalNotifications();
      
      // Extract notification data
      String title = message.notification?.title ?? 'Khelyo Notification';
      String body = message.notification?.body ?? 'You have a new update';
      
      // Create notification channel for Android
      const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
        'khelyo_booking_updates',
        'Booking Updates',
        channelDescription: 'Notifications for booking status updates',
        importance: Importance.high,
        priority: Priority.high,
        showWhen: true,
        icon: '@mipmap/ic_launcher',
        color: Color(0xFF7C3AED),
        playSound: true,
        enableVibration: true,
      );
      
      // Create notification details
      const NotificationDetails notificationDetails = NotificationDetails(
        android: androidDetails,
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      );
      
      // Create payload with action data
      String payload = json.encode(message.data);
      
      // Show notification
      await _localNotifications.show(
        DateTime.now().millisecondsSinceEpoch.remainder(100000),
        title,
        body,
        notificationDetails,
        payload: payload,
      );
      
      print('✅ Local notification shown: $title');
    } catch (e) {
      print('❌ Error showing Firebase notification: $e');
    }
  }
  
  // Show booking status notification
  static Future<void> showBookingStatusNotification({
    required String title,
    required String body,
    required String bookingId,
    required String actionType,
    required String status,
    Color? color,
  }) async {
    try {
      await initializeLocalNotifications();
      
      // Determine notification color based on status
      Color notificationColor = color ?? _getStatusColor(status);
      
      // Create Android notification details
      AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
        'khelyo_booking_status',
        'Booking Status Updates',
        channelDescription: 'Real-time updates for your booking status',
        importance: Importance.high,
        priority: Priority.high,
        showWhen: true,
        icon: '@mipmap/ic_launcher',
        color: notificationColor,
        playSound: true,
        enableVibration: true,
        category: AndroidNotificationCategory.status,
        styleInformation: BigTextStyleInformation(
          body,
          contentTitle: title,
          summaryText: 'Booking ID: $bookingId',
        ),
      );
      
      // Create notification details
      NotificationDetails notificationDetails = NotificationDetails(
        android: androidDetails,
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
          categoryIdentifier: 'booking_status',
        ),
      );
      
      // Create payload
      String payload = json.encode({
        'bookingId': bookingId,
        'actionType': actionType,
        'status': status,
      });
      
      // Show notification
      await _localNotifications.show(
        int.parse(bookingId),
        title,
        body,
        notificationDetails,
        payload: payload,
      );
      
      print('✅ Booking status notification shown: $title');
    } catch (e) {
      print('❌ Error showing booking status notification: $e');
    }
  }
  
  // Get color based on booking status
  static Color _getStatusColor(String status) {
    switch (status.toUpperCase()) {
      case 'CONFIRMED':
      case 'ACCEPTED':
        return const Color(0xFF10B981); // Green
      case 'REJECTED':
      case 'CANCELLED':
        return const Color(0xFFEF4444); // Red
      case 'PENDING':
        return const Color(0xFFF59E0B); // Orange
      default:
        return const Color(0xFF7C3AED); // Purple (default)
    }
  }
  
  // Cancel notification
  static Future<void> cancelNotification(int notificationId) async {
    try {
      await _localNotifications.cancel(notificationId);
      print('✅ Notification cancelled: $notificationId');
    } catch (e) {
      print('❌ Error cancelling notification: $e');
    }
  }
  
  // Cancel all notifications
  static Future<void> cancelAllNotifications() async {
    try {
      await _localNotifications.cancelAll();
      print('✅ All notifications cancelled');
    } catch (e) {
      print('❌ Error cancelling all notifications: $e');
    }
  }
  
  // Check if notifications are enabled
  static Future<bool> areNotificationsEnabled() async {
    try {
      await initializeLocalNotifications();
      final settings = await _localNotifications
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.areNotificationsEnabled();
      return settings ?? false;
    } catch (e) {
      print('❌ Error checking notification permissions: $e');
      return false;
    }
  }
  
  // Request notification permissions
  static Future<bool> requestNotificationPermissions() async {
    try {
      await initializeLocalNotifications();
      final androidImplementation = _localNotifications
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();
      
      if (androidImplementation != null) {
        final granted = await androidImplementation.requestNotificationsPermission();
        print('📱 Notification permission granted: $granted');
        return granted ?? false;
      }
      return false;
    } catch (e) {
      print('❌ Error requesting notification permissions: $e');
      return false;
    }
  }
}
