import 'dart:async';
import '../models/booking_action_response.dart';
import 'booking_status_service.dart';

class BookingUpdateService {
  static Timer? _timer;
  static String? _customerPhone;
  static Function(List<BookingActionResponse>)? _onUpdatesReceived;
  static final Set<int> _processedBookingIds = <int>{};
  
  static void startListening({
    required String customerPhone,
    required Function(List<BookingActionResponse>) onUpdatesReceived,
    Duration interval = const Duration(minutes: 2),
  }) {
    print('Starting booking update service for customer: $customerPhone');
    
    _customerPhone = customerPhone;
    _onUpdatesReceived = onUpdatesReceived;
    
    // Check immediately
    _checkForUpdates();
    
    // Start periodic checking
    _timer = Timer.periodic(interval, (timer) {
      _checkForUpdates();
    });
  }
  
  static void stopListening() {
    print('Stopping booking update service');
    _timer?.cancel();
    _timer = null;
    _customerPhone = null;
    _onUpdatesReceived = null;
    _processedBookingIds.clear();
  }
  
  static Future<void> _checkForUpdates() async {
    if (_customerPhone == null || _onUpdatesReceived == null) return;
    
    try {
      print('Checking for booking updates...');
      final updates = await BookingStatusService.checkBookingUpdates(_customerPhone!);
      
      // Filter out already processed updates
      final newUpdates = updates.where((update) {
        return !_processedBookingIds.contains(update.bookingId);
      }).toList();
      
      if (newUpdates.isNotEmpty) {
        print('Found ${newUpdates.length} new booking updates');
        
        // Mark these bookings as processed
        for (var update in newUpdates) {
          _processedBookingIds.add(update.bookingId);
        }
        
        _onUpdatesReceived!(newUpdates);
      }
    } catch (e) {
      print('Error checking for booking updates: $e');
    }
  }
  
  // Method to manually check for a specific booking update
  static Future<BookingActionResponse?> checkSpecificBooking(int bookingId) async {
    try {
      return await BookingStatusService.checkSpecificBookingStatus(bookingId);
    } catch (e) {
      print('Error checking specific booking: $e');
      return null;
    }
  }
  
  // Method to reset processed bookings (useful for testing or when user logs out/in)
  static void resetProcessedBookings() {
    _processedBookingIds.clear();
  }
}
