import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_constants.dart';
import 'user_session.dart';
import 'firebase_notification_service.dart';

class BookingNotificationService {
  static Timer? _pollingTimer;
  static List<dynamic> _lastKnownBookings = [];
  static bool _isPolling = false;
  
  // Start polling for booking status changes
  static void startPolling({
    Duration interval = const Duration(minutes: 2),
  }) {
    if (_isPolling) {
      print('⚠️ Polling already active');
      return;
    }
    
    print('🔄 Starting booking status polling');
    _isPolling = true;
    
    // Check immediately
    _checkForBookingUpdates();
    
    // Start periodic checking
    _pollingTimer = Timer.periodic(interval, (timer) {
      _checkForBookingUpdates();
    });
  }
  
  // Stop polling
  static void stopPolling() {
    print('⏹️ Stopping booking status polling');
    _pollingTimer?.cancel();
    _pollingTimer = null;
    _isPolling = false;
  }
  
  // Check for booking status updates
  static Future<void> _checkForBookingUpdates() async {
    try {
      if (!UserSession.isLoggedIn) {
        print('⚠️ User not logged in, skipping status check');
        return;
      }
      
      // Get current user bookings
      List<dynamic> currentBookings = await _fetchUserBookings();
      
      if (_lastKnownBookings.isNotEmpty) {
        // Compare with last known bookings to detect changes
        List<dynamic> changedBookings = _detectStatusChanges(currentBookings);
        
        if (changedBookings.isNotEmpty) {
          print('📋 Found ${changedBookings.length} booking status changes');
          _handleBookingStatusChanges(changedBookings);
        }
      }
      
      // Update last known bookings
      _lastKnownBookings = List.from(currentBookings);
      
    } catch (e) {
      print('❌ Error checking booking updates: $e');
    }
  }
  
  // Fetch user bookings from API
  static Future<List<dynamic>> _fetchUserBookings() async {
    try {
      // Try multiple endpoints for better reliability
      List<String> endpoints = [
        ApiConstants.customerBookings(UserSession.currentUserPhone),
        ApiConstants.userBookings(UserSession.currentUserId),
        ApiConstants.allBookings,
      ];
      
      for (String endpoint in endpoints) {
        try {
          final response = await http.get(
            Uri.parse(endpoint),
            headers: {'Content-Type': 'application/json'},
          ).timeout(const Duration(seconds: 8));
          
          if (response.statusCode == 200) {
            final data = json.decode(response.body);
            if (data is List) {
              return data;
            } else if (data is Map && data.containsKey('bookings')) {
              return data['bookings'];
            }
          }
        } catch (e) {
          print('⚠️ Endpoint $endpoint failed: $e');
          continue;
        }
      }
      
      return [];
    } catch (e) {
      print('❌ Error fetching user bookings: $e');
      return [];
    }
  }
  
  // Detect status changes between old and new bookings
  static List<dynamic> _detectStatusChanges(List<dynamic> currentBookings) {
    List<dynamic> changedBookings = [];
    
    try {
      for (var currentBooking in currentBookings) {
        // Find corresponding booking in last known list
        var oldBooking = _lastKnownBookings.firstWhere(
          (booking) => booking['bookingId'] == currentBooking['bookingId'],
          orElse: () => null,
        );
        
        if (oldBooking != null) {
          // Check if status changed
          String oldStatus = oldBooking['bookingStatus'] ?? '';
          String newStatus = currentBooking['bookingStatus'] ?? '';
          
          if (oldStatus != newStatus && newStatus.isNotEmpty) {
            print('📝 Status change detected: Booking ${currentBooking['bookingId']} changed from $oldStatus to $newStatus');
            changedBookings.add(currentBooking);
          }
        } else {
          // New booking detected
          print('🆕 New booking detected: ${currentBooking['bookingId']}');
          changedBookings.add(currentBooking);
        }
      }
    } catch (e) {
      print('❌ Error detecting status changes: $e');
    }
    
    return changedBookings;
  }
  
  // Handle booking status changes
  static void _handleBookingStatusChanges(List<dynamic> changedBookings) {
    for (var booking in changedBookings) {
      _processBookingStatusChange(booking);
    }
  }
  
  // Process individual booking status change
  static void _processBookingStatusChange(dynamic booking) {
    try {
      String bookingId = booking['bookingId']?.toString() ?? '';
      String status = booking['bookingStatus'] ?? '';
      String courtName = booking['courtName'] ?? 'Court';
      
      // Create notification based on status
      String title = '';
      String body = '';
      String actionType = '';
      
      switch (status.toUpperCase()) {
        case 'CONFIRMED':
        case 'ACCEPTED':
          title = '🎉 Booking Confirmed!';
          body = 'Your booking for $courtName has been confirmed. Please arrive 15 minutes early.';
          actionType = 'BOOKING_CONFIRMED';
          break;
          
        case 'REJECTED':
        case 'CANCELLED':
          title = '❌ Booking Declined';
          body = 'Your booking for $courtName has been declined. Please check details or try another time.';
          actionType = 'BOOKING_REJECTED';
          break;
          
        case 'PENDING':
          title = '⏳ Booking Submitted';
          body = 'Your booking for $courtName is awaiting owner approval.';
          actionType = 'BOOKING_PENDING';
          break;
          
        default:
          title = '📋 Booking Update';
          body = 'Your booking for $courtName has been updated to $status.';
          actionType = 'BOOKING_UPDATED';
      }
      
      // Show notification
      FirebaseNotificationService.showBookingStatusNotification(
        title: title,
        body: body,
        bookingId: bookingId,
        actionType: actionType,
        status: status,
      );
      
      print('✅ Notification sent for booking $bookingId: $title');
      
    } catch (e) {
      print('❌ Error processing booking status change: $e');
    }
  }
  
  // Manual refresh - can be called by pull-to-refresh
  static Future<void> refreshBookingStatus() async {
    print('🔄 Manual booking status refresh');
    await _checkForBookingUpdates();
  }
  
  // Initialize service for a user
  static void initializeForUser({
    Duration pollingInterval = const Duration(minutes: 2),
  }) {
    if (UserSession.isLoggedIn) {
      print('🚀 Initializing booking notification service for user: ${UserSession.currentUserPhone}');
      startPolling(interval: pollingInterval);
    } else {
      print('⚠️ Cannot initialize booking notifications: User not logged in');
    }
  }
  
  // Cleanup service
  static void cleanup() {
    print('🧹 Cleaning up booking notification service');
    stopPolling();
    _lastKnownBookings.clear();
  }
  
  // Get current polling status
  static bool get isPolling => _isPolling;
  
  // Get last known bookings count
  static int get lastKnownBookingsCount => _lastKnownBookings.length;
}
