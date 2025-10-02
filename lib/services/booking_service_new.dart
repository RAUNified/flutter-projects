import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_constants.dart';

class BookingService {
  // Robust method to get user bookings with multiple fallbacks
  static Future<List<dynamic>> getUserBookings() async {
    List<dynamic> allBookings = [];
    
    print('=== ROBUST BOOKING FETCH START ===');
    const phone = ApiConstants.currentUserPhone;

    // Method 1: Query param filtered endpoint (/bookings?customerPhone=...)
    try {
      print('Trying Method 1: Query param endpoint');
      final uri = Uri.parse('${ApiConstants.bookings}?customerPhone=$phone');
      final response = await http.get(
        uri,
        headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
      ).timeout(const Duration(seconds: 8));
      print('Query param endpoint response: ${response.statusCode}');
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data is List) {
          allBookings = data;
        } else if (data is Map && data['bookings'] is List) {
          allBookings = data['bookings'];
        } else if (data is Map && data['data'] is List) {
          allBookings = data['data'];
        }
        if (allBookings.isNotEmpty) {
          print('✅ Method 1 Success: Found ${allBookings.length} bookings');
          return _sortBookings(allBookings);
        } else {
          print('ℹ️ Method 1 returned 0 bookings');
        }
      } else {
        if (response.body.isNotEmpty) {
          print('Method 1 body: ${response.body}');
        }
      }
    } catch (e) {
      print('❌ Method 1 failed: $e');
    }
    
    // Method 2: Try getting all bookings then filter client-side
    try {
      print('Trying Method 2: Get all bookings (client-side filter)');
      final response = await http.get(
        Uri.parse(ApiConstants.allBookings),
        headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
      ).timeout(const Duration(seconds: 8));
      
      print('All bookings response: ${response.statusCode}');
      if (response.statusCode != 200 && response.body.isNotEmpty) {
        print('All bookings body: ${response.body}');
      }
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data is List) {
          allBookings = data;
        } else if (data is Map && data.containsKey('bookings')) {
          allBookings = data['bookings'];
        } else if (data is Map && data.containsKey('data')) {
          allBookings = data['data'];
        }
        
        // Filter for current user by phone
        allBookings = allBookings.where((booking) {
          final phone = booking['customerPhone']?.toString() ?? '';
          return phone == ApiConstants.currentUserPhone;
        }).toList();
        
        if (allBookings.isNotEmpty) {
          print('✅ Method 2 Success: Found ${allBookings.length} bookings');
          return _sortBookings(allBookings);
        } else {
          print('ℹ️ Method 2 returned 0 bookings after filtering');
        }
      }
    } catch (e) {
      print('❌ Method 2 failed: $e');
    }
    
    // Method 3: Try legacy customer path endpoint (/bookings/customer/{phone})
    try {
      print('Trying Method 3: Customer path endpoint');
      final response = await http.get(
        Uri.parse(ApiConstants.customerBookings(ApiConstants.currentUserPhone)),
        headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
      ).timeout(const Duration(seconds: 8));
      
      print('Customer path endpoint response: ${response.statusCode}');
      if (response.statusCode != 200 && response.body.isNotEmpty) {
        print('Customer path body: ${response.body}');
      }
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data is List) {
          allBookings = data;
        } else if (data is Map && data.containsKey('bookings')) {
          allBookings = data['bookings'];
        }
        
        if (allBookings.isNotEmpty) {
          print('✅ Method 3 Success: Found ${allBookings.length} bookings');
          return _sortBookings(allBookings);
        } else {
          print('ℹ️ Method 3 returned 0 bookings');
        }
      }
    } catch (e) {
      print('❌ Method 3 failed: $e');
    }
    
    // Method 4: Try user ID endpoint
    try {
      print('Trying Method 4: User ID endpoint');
      final response = await http.get(
        Uri.parse(ApiConstants.userBookings(ApiConstants.currentUserId)),
        headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
      ).timeout(const Duration(seconds: 8));
      
      print('User ID endpoint response: ${response.statusCode}');
      if (response.statusCode != 200 && response.body.isNotEmpty) {
        print('User ID endpoint body: ${response.body}');
      }
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data is List) {
          allBookings = data;
        } else if (data is Map && data.containsKey('bookings')) {
          allBookings = data['bookings'];
        }
        
        if (allBookings.isNotEmpty) {
          print('✅ Method 4 Success: Found ${allBookings.length} bookings');
          return _sortBookings(allBookings);
        } else {
          print('ℹ️ Method 4 returned 0 bookings');
        }
      }
    } catch (e) {
      print('❌ Method 4 failed: $e');
    }
    
    // Method 5: Try fallback base URL (mirrors Method 2 logic)
    try {
      print('Trying Method 5: Fallback URL');
      final response = await http.get(
        Uri.parse(ApiConstants.getFallbackAllBookings()),
        headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
      ).timeout(const Duration(seconds: 8));
      
      print('Fallback URL response: ${response.statusCode}');
      if (response.statusCode != 200 && response.body.isNotEmpty) {
        print('Fallback body: ${response.body}');
      }
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        List<dynamic> fallbackBookings = [];
        
        if (data is List) {
          fallbackBookings = data;
        } else if (data is Map && data.containsKey('bookings')) {
          fallbackBookings = data['bookings'];
        }
        
        // Filter for current user
        allBookings = fallbackBookings.where((booking) {
          final phone = booking['customerPhone']?.toString() ?? '';
          return phone == ApiConstants.currentUserPhone;
        }).toList();
        
        if (allBookings.isNotEmpty) {
          print('✅ Method 5 Success: Found ${allBookings.length} bookings');
          return _sortBookings(allBookings);
        } else {
          print('ℹ️ Method 5 returned 0 bookings');
        }
      }
    } catch (e) {
      print('❌ Method 5 failed: $e');
    }
    
    print('❌ All methods failed. Returning empty list.');
    return [];
  }
  
  static List<dynamic> _sortBookings(List<dynamic> bookings) {
    // Sort by creation date (newest first)
    bookings.sort((a, b) {
      try {
        final dateA = DateTime.tryParse(a['createdAt'] ?? a['date'] ?? '') ?? DateTime.now();
        final dateB = DateTime.tryParse(b['createdAt'] ?? b['date'] ?? '') ?? DateTime.now();
        return dateB.compareTo(dateA);
      } catch (e) {
        return 0;
      }
    });
    return bookings;
  }
  
  static Future<List<dynamic>> getAllBookings() async {
    try {
      final response = await http.get(
        Uri.parse(ApiConstants.bookings),
        headers: {'Content-Type': 'application/json'},
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        return json.decode(response.body) as List<dynamic>;
      } else {
        throw Exception('Failed to load bookings: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching bookings: $e');
    }
  }
  
  static Future<List<dynamic>> getCustomerBookings(String customerPhone) async {
    return getUserBookings(); // Use the robust method
  }
  
  static Future<List<dynamic>> getRecentBookings(String customerPhone, {int limit = 3}) async {
    try {
      final customerBookings = await getUserBookings();
      return customerBookings.take(limit).toList();
    } catch (e) {
      throw Exception('Error fetching recent bookings: $e');
    }
  }
  
  static Future<Map<String, dynamic>> createBooking(Map<String, dynamic> bookingData) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConstants.bookings),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(bookingData),
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode == 201 || response.statusCode == 200) {
        return json.decode(response.body) as Map<String, dynamic>;
      } else {
        throw Exception('Failed to create booking: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error creating booking: $e');
    }
  }
  
  static String getStatusDisplayText(String status) {
    switch (status.toUpperCase()) {
      case 'CONFIRMED':
        return 'Confirmed';
      case 'PENDING':
        return 'Pending';
      case 'REJECTED':
      case 'CANCELLED':
        return 'Rejected';
      default:
        return status;
    }
  }
  
  static String getFormattedDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      final now = DateTime.now();
      final difference = now.difference(date);

      if (difference.inDays == 0) {
        return 'Today';
      } else if (difference.inDays == 1) {
        return 'Yesterday';
      } else if (difference.inDays < 7) {
        return '${difference.inDays} days ago';
      } else {
        return '${date.day}/${date.month}/${date.year}';
      }
    } catch (e) {
      return dateString;
    }
  }
  
  // Helper method to get play time formatted nicely
  static String getPlayTime(dynamic booking) {
    if (booking['timeSlot'] != null) {
      final timeSlot = booking['timeSlot'];
      if (timeSlot is Map) {
        final start = timeSlot['start'] ?? timeSlot['startTime'] ?? '';
        final end = timeSlot['end'] ?? timeSlot['endTime'] ?? '';
        if (start.isNotEmpty && end.isNotEmpty) {
          return '$start - $end';
        }
      }
    }
    
    if (booking['time'] != null) {
      return booking['time'].toString();
    }
    
    return 'Time not specified';
  }
  
  // Helper method to get booking ID safely
  static String getBookingId(dynamic booking) {
    final id = booking['id'] ?? booking['bookingId'] ?? '0';
    return '#$id';
  }
}
