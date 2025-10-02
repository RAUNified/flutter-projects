import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'api_constants.dart';

class BookingService {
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
    try {
      final allBookings = await getAllBookings();
      
      // Filter bookings by customer phone number
      final customerBookings = allBookings.where((booking) {
        return booking['customerPhone']?.toString() == customerPhone;
      }).toList();
      
      // Sort by date (newest first)
      customerBookings.sort((a, b) {
        final dateA = DateTime.tryParse(a['bookedAt'] ?? '') ?? DateTime.now();
        final dateB = DateTime.tryParse(b['bookedAt'] ?? '') ?? DateTime.now();
        return dateB.compareTo(dateA);
      });
      
      return customerBookings;
    } catch (e) {
      throw Exception('Error fetching customer bookings: $e');
    }
  }
  
  static Future<List<dynamic>> getRecentBookings(String customerPhone, {int limit = 3}) async {
    try {
      final customerBookings = await getCustomerBookings(customerPhone);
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

  static String formatBookingStatus(String status) {
    return getStatusDisplayText(status);
  }

  static Color getStatusColor(String status) {
    switch (status.toUpperCase()) {
      case 'CONFIRMED':
        return const Color(0xFF4CAF50); // Green
      case 'PENDING':
        return const Color(0xFFFF9800); // Orange
      case 'REJECTED':
      case 'CANCELLED':
        return const Color(0xFFF44336); // Red
      default:
        return const Color(0xFF757575); // Grey
    }
  }
}
