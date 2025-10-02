import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/booking_action_response.dart';

class BookingStatusService {
  static const String baseUrl = 'http://10.253.48.186:8080';
  
  // Check for booking status updates for a specific customer
  static Future<List<BookingActionResponse>> checkBookingUpdates(String customerPhone) async {
    try {
      print('Checking booking updates for customer: $customerPhone');
      
      // Get all bookings for this customer
      final response = await http.get(
        Uri.parse('$baseUrl/v1/api/bookings?customerPhone=$customerPhone'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(const Duration(seconds: 10));
      
      print('Booking updates response status: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        final List<dynamic> bookingsJson = jsonDecode(response.body);
        List<BookingActionResponse> updates = [];
        
        // Check each booking for recent updates
        for (var bookingJson in bookingsJson) {
          try {
            // Check if booking has recent status changes
            final currentStatus = bookingJson['bookingStatus']?.toString().toUpperCase() ?? 'PENDING';
            
            // If status is not PENDING, it means there was a recent action
            if (currentStatus != 'PENDING') {
              final update = _createBookingActionFromBooking(bookingJson);
              if (update != null) {
                updates.add(update);
              }
            }
          } catch (e) {
            print('Error processing booking: $e');
          }
        }
        
        print('Found ${updates.length} booking updates');
        return updates;
      }
      
      throw Exception('Failed to check booking updates: ${response.statusCode}');
    } catch (e) {
      print('Error checking booking updates: $e');
      return [];
    }
  }
  
  // Check a specific booking's status
  static Future<BookingActionResponse?> checkSpecificBookingStatus(int bookingId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/v1/api/bookings/$bookingId'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(const Duration(seconds: 10));
      
      if (response.statusCode == 200) {
        final bookingJson = jsonDecode(response.body);
        return _createBookingActionFromBooking(bookingJson);
      }
      
      return null;
    } catch (e) {
      print('Error checking specific booking status: $e');
      return null;
    }
  }
  
  static BookingActionResponse? _createBookingActionFromBooking(Map<String, dynamic> bookingJson) {
    try {
      final currentStatus = bookingJson['bookingStatus']?.toString().toUpperCase() ?? 'PENDING';
      
      // Only create updates for non-pending bookings
      if (currentStatus == 'PENDING') {
        return null;
      }
      
      final isAccepted = currentStatus == 'CONFIRMED';
      final actionType = isAccepted ? 'ACCEPT' : 'REJECT';
      
      // Generate mobile notification data
      final mobileData = MobileNotificationData(
        title: isAccepted ? 'Booking Confirmed!' : '❌ Booking Declined',
        body: isAccepted
            ? 'Your booking for ${bookingJson['courtName']} has been confirmed'
            : 'Your booking for ${bookingJson['courtName']} has been declined',
        actionType: actionType,
        statusColor: isAccepted ? '#4CAF50' : '#F44336',
        statusIcon: isAccepted ? '✅' : '❌',
        actionDescription: isAccepted
            ? 'Your booking (#${bookingJson['id']}) for ${bookingJson['courtName']} on ${bookingJson['date']} has been accepted by the owner'
            : 'Your booking (#${bookingJson['id']}) for ${bookingJson['courtName']} on ${bookingJson['date']} has been declined by the owner',
        formattedTimestamp: _formatTimestamp(DateTime.now()),
        nextSteps: isAccepted
            ? 'Please arrive 15 minutes before your booking time'
            : 'You can book another time slot or contact the owner for alternatives',
        requiresCustomerAction: true,
        customerActionRequired: isAccepted
            ? 'Please arrive 15 minutes early and bring a valid ID'
            : 'Please select a different time slot or contact support',
      );
      
      return BookingActionResponse(
        bookingId: bookingJson['id'],
        customerName: bookingJson['customerName'] ?? '',
        customerPhone: bookingJson['customerPhone'] ?? '',
        customerEmail: bookingJson['customerEmail'] ?? '',
        courtName: bookingJson['courtName'] ?? '',
        previousStatus: 'PENDING',
        newStatus: currentStatus,
        action: actionType,
        reason: isAccepted ? 'Booking approved by owner' : 'Booking declined by owner',
        actionTimestamp: DateTime.now(),
        message: 'Booking ${actionType.toLowerCase()}ed successfully',
        success: true,
        mobileData: mobileData,
      );
    } catch (e) {
      print('Error creating booking action from booking: $e');
      return null;
    }
  }
  
  static String _formatTimestamp(DateTime timestamp) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
                   'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    
    final day = timestamp.day;
    final month = months[timestamp.month - 1];
    final year = timestamp.year;
    final hour = timestamp.hour;
    final minute = timestamp.minute.toString().padLeft(2, '0');
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
    
    return '$month $day, $year at $displayHour:$minute $period';
  }
}
