import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async';
import '../models/booking.dart';
import '../models/court.dart';

class ApiService {
  // Dynamic base URL based on platform - Updated to match API documentation
  static String get baseUrl {
    return 'http://10.253.48.186:8080/v1/api';
  }
  
  // Fallback URL
  static String get fallbackUrl => 'http://10.253.48.186:8080/v1/api';
  
  // Standard headers
  static const Map<String, String> headers = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  // Check if server is reachable
  static Future<bool> isServerReachable() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/courts'),
        headers: headers,
      ).timeout(const Duration(seconds: 5));
      return response.statusCode < 500;
    } catch (e) {
      print('❌ Server not reachable: $e');
      return false;
    }
  }

  // Helper method to provide user-friendly error messages
  static String _getFriendlyErrorMessage(dynamic error, String operation) {
    final errorStr = error.toString();
    if (errorStr.contains('TimeoutException') || errorStr.contains('timeout')) {
      return '❌ $operation timed out. Please check your network connection and ensure the server at ${baseUrl.split('/v1')[0]} is running.';
    }
    if (errorStr.contains('Connection refused') || errorStr.contains('Connection failed')) {
      return '❌ $operation failed: Cannot connect to server at ${baseUrl.split('/v1')[0]}. Please ensure the server is running.';
    }
    if (errorStr.contains('SocketException')) {
      return '❌ $operation failed: Network error. Please check your internet connection.';
    }
    return '❌ $operation failed: $errorStr';
  }

  // Court APIs - Updated to match API documentation with better error handling
  static Future<List<Court>> getCourts() async {
    try {
      print('🔄 Attempting to fetch courts from: $baseUrl/courts');
      final response = await http.get(
        Uri.parse('$baseUrl/courts'),
        headers: headers,
      ).timeout(const Duration(seconds: 15));

      print('📊 Courts API response: ${response.statusCode}');
      if (response.statusCode == 200) {
        final List<dynamic> jsonList = json.decode(response.body);
        print('✅ Successfully fetched ${jsonList.length} courts');
        return jsonList.map((json) => Court.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load courts: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error fetching courts: $e');
      
      // For development: provide mock courts when server is down
      if (e.toString().contains('Connection refused') || e.toString().contains('timeout')) {
        print('⚠️  Server unavailable, providing mock courts data');
        return [
          Court.fromJson({
            'id': 1,
            'name': 'Mock Court 1',
            'location': 'Demo Location',
            'pricePerHour': 100.0,
            'description': 'Server unavailable - Mock data'
          }),
          Court.fromJson({
            'id': 2, 
            'name': 'Mock Court 2',
            'location': 'Demo Location',
            'pricePerHour': 150.0,
            'description': 'Server unavailable - Mock data'
          }),
        ];
      }
      
      final friendlyMessage = _getFriendlyErrorMessage(e, 'Fetching courts');
      throw Exception(friendlyMessage);
    }
  }

  static Future<Court> createCourt(Map<String, dynamic> courtData) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/courts'),
        headers: headers,
        body: json.encode(courtData),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200 || response.statusCode == 201) {
        return Court.fromJson(json.decode(response.body));
      } else {
        throw Exception('Failed to create court: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error creating court: $e');
    }
  }

  // Booking APIs - Updated to match API documentation
  static Future<List<Booking>> getUserBookings(int userId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/bookings/user/$userId'),
        headers: headers,
      ).timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = json.decode(response.body);
        return jsonList.map((json) => Booking.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load bookings: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching bookings: $e');
    }
  }

  // Legacy method for backward compatibility - redirects to getUserBookings
  static Future<List<Booking>> getCustomerBookings(String customerPhone) async {
    // Use current user ID from constants
    return getUserBookings(1); // Default user ID, should be replaced with actual user ID
  }

  // Get all bookings with filters - for compatibility with booking repository
  static Future<List<dynamic>> getAllBookings({
    String? customerPhone,
    String? customerEmail, 
    int? ownerId,
    bool? pendingOnly,
  }) async {
    try {
      // If customerPhone is provided, use getUserBookings
      if (customerPhone != null) {
        final bookings = await getUserBookings(1); // Default user ID
        return bookings.map((b) => b.toJson()).toList();
      }
      
      // If customerEmail is provided, try to find user bookings
      if (customerEmail != null) {
        final bookings = await getUserBookings(1); // Default user ID  
        return bookings.map((b) => b.toJson()).toList();
      }
      
      // If ownerId is provided, get pending bookings for now
      if (ownerId != null) {
        if (pendingOnly == true) {
          return await getPendingBookings();
        } else {
          // For now, return pending bookings - this should be enhanced
          return await getPendingBookings();
        }
      }
      
      // If no specific filters, return empty list
      return [];
    } catch (e) {
      throw Exception('Error fetching bookings: $e');
    }
  }

  static Future<Booking> createBooking(Map<String, dynamic> bookingData) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/bookings'),
        headers: headers,
        body: json.encode(bookingData),
      ).timeout(const Duration(seconds: 30));

      if (response.statusCode == 200 || response.statusCode == 201) {
        return Booking.fromJson(json.decode(response.body));
      } else {
        final errorBody = json.decode(response.body);
        throw Exception(errorBody['message'] ?? 'Failed to create booking: ${response.statusCode}');
      }
    } catch (e) {
      if (e is Exception) {
        rethrow;
      }
      throw Exception('Error creating booking: $e');
    }
  }

  static Future<Map<String, dynamic>> getBookingActions(int bookingId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/booking-actions/booking/$bookingId'),
        headers: headers,
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to load booking actions: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching booking actions: $e');
    }
  }

  // Owner APIs
  static Future<List<dynamic>> getPendingBookings() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/owner/bookings/pending'),
        headers: headers,
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final dynamic responseData = json.decode(response.body);
        if (responseData is List) {
          return responseData;
        } else {
          return [responseData];
        }
      } else {
        throw Exception('Failed to load pending bookings: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching pending bookings: $e');
    }
  }

  static Future<Map<String, dynamic>> acceptBooking({
    required int bookingId,
    required int ownerId,
    String? reason,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/owner/bookings/accept'),
        headers: headers,
        body: json.encode({
          'bookingId': bookingId,
          'ownerId': ownerId,
          'action': 'ACCEPT',
          'reason': reason ?? 'Booking approved',
        }),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to accept booking: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error accepting booking: $e');
    }
  }

  static Future<Map<String, dynamic>> rejectBooking({
    required int bookingId,
    required int ownerId,
    String? reason,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/owner/bookings/reject'),
        headers: headers,
        body: json.encode({
          'bookingId': bookingId,
          'ownerId': ownerId,
          'action': 'REJECT',
          'reason': reason ?? 'Booking declined',
        }),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to reject booking: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error rejecting booking: $e');
    }
  }

  // File Upload APIs
  static Future<String> uploadPaymentScreenshot(String filePath) async {
    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/upload-screenshot'),
      );

      request.files.add(await http.MultipartFile.fromPath('file', filePath));

      final response = await request.send().timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final responseBody = await response.stream.bytesToString();
        final responseData = json.decode(responseBody);
        return responseData['fileUrl'] ?? responseData['url'] ?? '';
      } else {
        throw Exception('Failed to upload screenshot: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error uploading screenshot: $e');
    }
  }

  // User Authentication APIs - Updated to use correct endpoints
  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      print('🔄 [LOGIN v2] Attempting login to: $baseUrl/user-login (email=$email)');
      final response = await http.post(
        Uri.parse('$baseUrl/user-login'),
        headers: headers,
        body: json.encode({
          'email': email,
          'password': password,
        }),
      ).timeout(const Duration(seconds: 15));

      print('📊 [LOGIN v2] Response status: ${response.statusCode}');
      // Log trimmed body for diagnostics (avoid dumping huge content)
      final rawBody = response.body;
      if (rawBody.isNotEmpty) {
        final snippet = rawBody.substring(0, rawBody.length.clamp(0, 300));
        print('📦 [LOGIN v2] Body snippet: ' + snippet.replaceAll('\n', ' '));
      }
      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        dynamic errorBody;
        try {
          errorBody = json.decode(response.body);
        } catch (_) {
          errorBody = response.body;
        }
        final msg = (errorBody is Map && errorBody['message'] != null)
            ? errorBody['message']
            : 'Login failed (${response.statusCode})';
        throw Exception('$msg -> $errorBody');
      }
    } catch (e) {
      print('❌ [LOGIN v2] Error: $e');
      final friendlyMessage = _getFriendlyErrorMessage(e, 'Login');
      
      // For development: provide a mock successful response when server is down
      if (e.toString().contains('Connection refused') || e.toString().contains('timeout')) {
        print('⚠️  [LOGIN v2] Server unavailable, providing mock login response');
        return {
          'success': true,
          'user': {
            'id': 1,
            'email': email,
            'username': 'Mock User',
            'phone': '1234567890'
          },
          'token': 'mock-token-${DateTime.now().millisecondsSinceEpoch}'
        };
      }
      
      throw Exception(friendlyMessage);
    }
  }

  static Future<Map<String, dynamic>> register({
    required String username,
    required String email,
    required String phone,
    required String location,
    required String password,
  }) async {
    try {
      print('🔄 Attempting registration to: $baseUrl/user-register');
      final response = await http.post(
        Uri.parse('$baseUrl/user-register'),
        headers: headers,
        body: json.encode({
          'username': username,
          'email': email,
          'phone': phone,
          'location': location,
          'password': password,
        }),
      ).timeout(const Duration(seconds: 15));

      print('📊 Registration API response: ${response.statusCode}');
      if (response.statusCode == 200 || response.statusCode == 201) {
        return json.decode(response.body);
      } else {
        final errorBody = json.decode(response.body);
        throw Exception(errorBody['message'] ?? 'Registration failed');
      }
    } catch (e) {
      print('❌ Registration error: $e');
      final friendlyMessage = _getFriendlyErrorMessage(e, 'Registration');
      
      // For development: provide a mock successful response when server is down
      if (e.toString().contains('Connection refused') || e.toString().contains('timeout')) {
        print('⚠️  Server unavailable, providing mock registration response');
        return {
          'success': true,
          'message': 'Mock registration successful - server unavailable',
          'user': {
            'id': 1,
            'username': username,
            'email': email,
            'phone': phone,
            'location': location
          }
        };
      }
      
      throw Exception(friendlyMessage);
    }
  }

  // Additional APIs based on your documentation
  static Future<List<dynamic>> getTimeslots(int courtId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/timeslots/court/$courtId'),
        headers: headers,
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        return json.decode(response.body) as List<dynamic>;
      } else {
        throw Exception('Failed to load timeslots: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching timeslots: $e');
    }
  }

  static Future<Map<String, dynamic>> getCourtDetails(int courtId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/courts/$courtId'),
        headers: headers,
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to load court details: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching court details: $e');
    }
  }

  static Future<Map<String, dynamic>> confirmBooking(int bookingId) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/bookings/$bookingId/confirm'),
        headers: headers,
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to confirm booking: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error confirming booking: $e');
    }
  }

  // Test/Health Check APIs
  static Future<Map<String, dynamic>> testConnection() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/test/mobile-notification/sample'),
        headers: headers,
      ).timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Test connection failed: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error testing connection: $e');
    }
  }

  // Utility method to check server health
  static Future<bool> isServerHealthy() async {
    try {
      await testConnection();
      return true;
    } catch (e) {
      return false;
    }
  }

  // Format phone number for API (ensure 10 digits as per BackendCred.md)
  static String formatPhoneNumber(String phone) {
    // Remove all non-digit characters
    String digitsOnly = phone.replaceAll(RegExp(r'[^0-9]'), '');
    
    // If it starts with +977, remove country code
    if (digitsOnly.startsWith('977') && digitsOnly.length == 13) {
      digitsOnly = digitsOnly.substring(3);
    }
    
    // Ensure exactly 10 digits
    if (digitsOnly.length == 10) {
      return digitsOnly;
    } else {
      throw Exception('Phone number must be exactly 10 digits');
    }
  }

  // Validate amount (minimum Rs. 100 as per BackendCred.md)
  static void validateAmount(double amount) {
    if (amount < 100) {
      throw Exception('Amount must be at least Rs. 100');
    }
  }
}
