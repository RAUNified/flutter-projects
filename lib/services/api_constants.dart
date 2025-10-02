import 'dart:io';

class ApiConstants {
  // List of possible base URLs to try in order
  static List<String> get possibleBaseUrls {
    if (Platform.isAndroid) {
      return [
        'http://10.253.48.186:8080/v1/api',        // Android emulator special IP
        'http://10.253.48.186:8080/v1/api',  // Your actual IP
        'http://localhost:8080/v1/api',       // localhost fallback
      ];
    } else {
      return [
        'http://10.253.48.186:8080/v1/api',  // Your actual IP
        'http://localhost:8080/v1/api',       // localhost fallback
      ];
    }
  }
  
  // Primary base URL (first in the list)
  static String get baseUrl => possibleBaseUrls.first;
  
  static String get fallbackUrl {
    return possibleBaseUrls.length > 1 ? possibleBaseUrls[1] : baseUrl;
  }
  
  // Dynamic endpoints based on baseUrl
  static String get courts => '$baseUrl/courts';
  static String get bookings => '$baseUrl/bookings';
  
  // User session (will be replaced with real auth later)
  static const String currentUserPhone = '9819006452';
  static const int currentUserId = 1;
  
  // Customer specific endpoints - Updated to use query parameters
  static String customerBookings(String phone) => '$baseUrl/bookings?customerPhone=$phone';
  static String userBookings(int userId) => '$baseUrl/bookings?userId=$userId';
  static String get allBookings => '$baseUrl/bookings';
  
  // Owner specific endpoints - Updated to use query parameters  
  static String get ownerBookings => '$baseUrl/bookings?pendingOnly=true';
  static String ownerBookingsByOwnerId(int ownerId) => '$baseUrl/bookings?ownerId=$ownerId';
  static String get pendingBookings => '$baseUrl/bookings?pendingOnly=true';
  static String get acceptBooking => '$baseUrl/owner/bookings/accept';
  static String get rejectBooking => '$baseUrl/owner/bookings/reject';
  
  // Booking actions and history
  static String bookingActions(int ownerId) => '$baseUrl/booking-actions/owner/$ownerId';
  static String specificBooking(int bookingId) => '$baseUrl/bookings/$bookingId';
  
  // Alternative endpoints for fallback - Updated to use query parameters
  static String getFallbackCustomerBookings(String phone) => '$fallbackUrl/bookings?customerPhone=$phone';
  static String getFallbackUserBookings(int userId) => '$fallbackUrl/bookings?userId=$userId';
  static String getFallbackAllBookings() => '$fallbackUrl/bookings';
}
