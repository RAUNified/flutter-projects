import 'package:flutter/material.dart';
import 'booking_details_screen.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class HistoryScreen extends StatefulWidget {
  final bool showNavBar;
  const HistoryScreen({super.key, this.showNavBar = false});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<dynamic> _bookings = [];
  bool _isLoading = true;
  String? _errorMessage;

  // Use the correct base URL from BackendCred.md - Your backend server IP
  final String baseUrl = 'http://10.253.48.186:8080/v1/api';
  final String phoneNumber = '9819006452'; 

  @override
  void initState() {
    super.initState();
    _fetchBookingHistory();
  }

  Future<void> _fetchBookingHistory() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Use the BookingService approach - get all bookings and filter by customer
      List<dynamic> allBookings = [];
      
      print('=== FETCHING BOOKING HISTORY ===');
      print('Phone Number: $phoneNumber');
      print('Base URL: $baseUrl');
      
      // Method 1: Try to get bookings with customerPhone filter (backend requires filter)
      try {
        print('🔍 Trying Method 1: GET $baseUrl/bookings?customerPhone=$phoneNumber');
        final response = await http.get(
          Uri.parse('$baseUrl/bookings?customerPhone=$phoneNumber'),
          headers: {'Content-Type': 'application/json'},
        ).timeout(const Duration(seconds: 15));

        print('Filtered Bookings API Response Status: ${response.statusCode}');
        print('Filtered Bookings API Response Body: ${response.body}');

        if (response.statusCode == 200) {
          final responseData = json.decode(response.body);
          
          if (responseData is List) {
            allBookings = responseData;
            print('📋 Response is a List with ${allBookings.length} items');
          } else if (responseData is Map && responseData.containsKey('bookings')) {
            allBookings = responseData['bookings'];
            print('📋 Response has "bookings" key with ${allBookings.length} items');
          } else if (responseData is Map && responseData.containsKey('data')) {
            allBookings = responseData['data'];
            print('📋 Response has "data" key with ${allBookings.length} items');
          } else {
            print('📋 Response structure unknown: ${responseData.runtimeType}');
            print('📋 Response: $responseData');
          }
          
          print('✅ Loaded ${allBookings.length} bookings for customer $phoneNumber');
        } else {
          print('❌ Failed to get filtered bookings: ${response.statusCode}');
          if (response.body.isNotEmpty) {
            print('❌ Error body: ${response.body}');
          }
        }
      } catch (e) {
        print('❌ Filtered bookings method failed: $e');
        // Continue to next method
      }

      // Method 2: Try specific customer endpoint (fallback)
      if (allBookings.isEmpty) {
        try {
          final customerResponse = await http.get(
            Uri.parse('$baseUrl/bookings/customer/$phoneNumber'),
            headers: {'Content-Type': 'application/json'},
          ).timeout(const Duration(seconds: 15));
          
          print('Customer Bookings API Response Status: ${customerResponse.statusCode}');
          print('Customer Bookings API Response Body: ${customerResponse.body}');
          
          if (customerResponse.statusCode == 200) {
            final customerData = json.decode(customerResponse.body);
            if (customerData is List) {
              allBookings = customerData;
            } else if (customerData is Map && customerData.containsKey('bookings')) {
              allBookings = customerData['bookings'];
            }
            print('✅ Loaded ${allBookings.length} bookings from customer endpoint');
          }
        } catch (e) {
          print('Customer endpoint failed: $e');
        }
      }

      // Sort bookings by creation date (newest first)
      if (allBookings.isNotEmpty) {
        allBookings.sort((a, b) {
          try {
            final dateA = DateTime.tryParse(a['createdAt'] ?? a['date'] ?? '') ?? DateTime.now();
            final dateB = DateTime.tryParse(b['createdAt'] ?? b['date'] ?? '') ?? DateTime.now();
            return dateB.compareTo(dateA);
          } catch (e) {
            return 0;
          }
        });
      }

      setState(() {
        _bookings = allBookings;
        _isLoading = false;
        _errorMessage = null;
      });
      
      print('✅ Total bookings loaded: ${_bookings.length}');
      
    } catch (e) {
      print('❌ History fetch error: $e');
      setState(() {
        _errorMessage = 'Failed to load booking history. Please check your internet connection.';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      body: RefreshIndicator(
        color: const Color(0xFF7C3AED),
        backgroundColor: Colors.white,
        onRefresh: _fetchBookingHistory,
        child: CustomScrollView(
          slivers: [
            // Content
            _isLoading
                ? SliverFillRemaining(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const CircularProgressIndicator(color: Color(0xFF7C3AED)),
                          const SizedBox(height: 16),
                          Text(
                            'Loading booking history...',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              color: Colors.grey.shade600,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : _errorMessage != null
                    ? SliverFillRemaining(
                        child: Center(
                          child: Container(
                            margin: const EdgeInsets.all(20),
                            padding: const EdgeInsets.all(32),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.grey.withOpacity(0.1),
                                  blurRadius: 20,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: Colors.red.shade50,
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Icon(Icons.error_outline_rounded, size: 48, color: Colors.red.shade400),
                                ),
                                const SizedBox(height: 20),
                                const Text(
                                  'Failed to load history',
                                  style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 20,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF1F2937),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 16),
                                  child: Text(
                                    _errorMessage!,
                                    style: TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 14,
                                      color: Colors.grey.shade600,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                                const SizedBox(height: 24),
                                ElevatedButton.icon(
                                  onPressed: _fetchBookingHistory,
                                  icon: const Icon(Icons.refresh_rounded, size: 18),
                                  label: const Text('Try Again'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF7C3AED),
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    elevation: 0,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                    : _bookings.isEmpty
                        ? SliverFillRemaining(
                            child: Center(
                              child: Container(
                                margin: const EdgeInsets.all(20),
                                padding: const EdgeInsets.all(32),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(20),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.grey.withOpacity(0.1),
                                      blurRadius: 20,
                                      offset: const Offset(0, 8),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(16),
                                      decoration: BoxDecoration(
                                        color: Colors.grey.shade50,
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      child: Icon(Icons.history_rounded, size: 48, color: Colors.grey.shade400),
                                    ),
                                    const SizedBox(height: 20),
                                    const Text(
                                      'No booking history found',
                                      style: TextStyle(
                                        fontFamily: 'Poppins',
                                        fontSize: 20,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF1F2937),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    const Text(
                                      'Your booking history will appear here after you make bookings',
                                      style: TextStyle(
                                        fontFamily: 'Poppins',
                                        fontSize: 14,
                                        color: Color(0xFF6B7280),
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                    const SizedBox(height: 24),
                                    ElevatedButton.icon(
                                      onPressed: () {
                                        // Navigate to courts to make a booking
                                        if (Navigator.canPop(context)) {
                                          Navigator.pop(context);
                                        }
                                      },
                                      icon: const Icon(Icons.sports_soccer_rounded, size: 18),
                                      label: const Text('Browse Courts'),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: const Color.fromARGB(255, 255, 0, 76),
                                        foregroundColor: Colors.white,
                                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        elevation: 0,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          )
                        : SliverPadding(
                            padding: const EdgeInsets.all(20),
                            sliver: SliverList(
                              delegate: SliverChildBuilderDelegate(
                                (context, index) {
                                  final booking = _bookings[index];
                                  return _buildEnhancedBookingCard(booking, index);
                                },
                                childCount: _bookings.length,
                              ),
                            ),
                          ),
          ],
        ),
      ),
    );
  }

  // Enhanced booking card with modern design
  Widget _buildEnhancedBookingCard(dynamic booking, int index) {
    // Handle different field names from backend
    final status = (booking['bookingStatus'] ?? booking['status'] ?? 'PENDING').toString().toUpperCase();
    final courtName = booking['courtName'] ?? booking['court'] ?? 'Unknown Court';
    final bookingDate = booking['date'] ?? booking['bookingDate'] ?? 'Unknown Date';
    final totalAmount = booking['totalAmount'] ?? booking['amount'] ?? 0;
    final bookingId = booking['id'] ?? booking['bookingId'] ?? index + 1;
    
    // Handle time slot - check multiple possible structures
    String playTime = 'Not specified';
    if (booking['timeSlot'] != null) {
      final timeSlot = booking['timeSlot'];
      if (timeSlot is Map) {
        final start = timeSlot['start'] ?? timeSlot['startTime'] ?? '';
        final end = timeSlot['end'] ?? timeSlot['endTime'] ?? '';
        if (start.isNotEmpty && end.isNotEmpty) {
          playTime = '$start - $end';
        } else {
          playTime = timeSlot.toString();
        }
      } else {
        playTime = timeSlot.toString();
      }
    } else if (booking['time'] != null) {
      playTime = booking['time'].toString();
    } else if (booking['playTime'] != null) {
      playTime = booking['playTime'].toString();
    }

    Color statusColor;
    IconData statusIcon;
    String statusText;
    
    switch (status) {
      case 'CONFIRMED':
        statusColor = Colors.green;
        statusIcon = Icons.check_circle;
        statusText = 'CONFIRMED';
        break;
      case 'PENDING':
        statusColor = Colors.orange;
        statusIcon = Icons.hourglass_empty;
        statusText = 'PENDING';
        break;
      case 'CANCELLED':
      case 'REJECTED':
        statusColor = Colors.red;
        statusIcon = Icons.cancel;
        statusText = 'REJECTED';
        break;
      default:
        statusColor = Colors.grey;
        statusIcon = Icons.help_outline;
        statusText = status;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Card(
        elevation: 8,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              colors: [Colors.white, Colors.grey.shade50],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            border: Border.all(
              color: statusColor.withOpacity(0.3),
              width: 1.5,
            ),
          ),
          child: InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => BookingDetailsScreen(
                    booking: booking,
                    bookingId: bookingId,
                    bookingIndex: index,
                  ),
                ),
              );
            },
            borderRadius: BorderRadius.circular(20),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header with court name and status
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              courtName,
                              style: const TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1F2937),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Booking #$bookingId',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 12,
                                color: Colors.grey.shade500,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: statusColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: statusColor.withOpacity(0.3)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(statusIcon, size: 14, color: statusColor),
                            const SizedBox(width: 6),
                            Text(
                              statusText,
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                color: statusColor,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Play Time Row (emphasized)
                    Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFCE7F3),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFF9A8D4)),
                    ),
                    child: Row(
                      children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                        color: const Color(0xFFEC4899),
                        borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.schedule, size: 16, color: Colors.white),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Play Time',
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 11,
                                  color: Colors.grey,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                playTime,
                                style: const TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF1F2937),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 12),
                  
                  // Bottom row with date and amount
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.calendar_today_rounded, size: 14, color: Colors.grey.shade600),
                          const SizedBox(width: 6),
                          Text(
                            bookingDate,
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 13,
                              color: Colors.grey.shade600,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Colors.green.shade400, Colors.green.shade600],
                          ),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.green.withOpacity(0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Text(
                          'Rs $totalAmount',
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                  
                  // Footer with booking ID
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'Booking ID: $bookingId',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ));
    }
}