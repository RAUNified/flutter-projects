import 'package:flutter/material.dart';
import 'screenshot_view_screen.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async';
import '../services/api_service.dart';

class BookingDetailsScreen extends StatefulWidget {
  final dynamic booking;
  final int bookingIndex; // Add bookingIndex for sequential number
  const BookingDetailsScreen({super.key, required this.booking, required this.bookingIndex, required bookingId});

  @override
  State<BookingDetailsScreen> createState() => _BookingDetailsScreenState();
}

class _BookingDetailsScreenState extends State<BookingDetailsScreen> {
  late dynamic _currentBooking;
  bool _isRefreshing = false;
  DateTime? _lastUpdated;
  Timer? _statusPollingTimer;
  String _currentStatus = 'PENDING';

  @override
  void initState() {
    super.initState();
    _currentBooking = widget.booking;
    _currentStatus = _currentBooking['bookingStatus']?.toString().toUpperCase() ?? 'PENDING';
    _lastUpdated = DateTime.now();
    // Start polling for status updates if booking is still pending
    if (_currentStatus == 'PENDING') {
      _startStatusPolling();
    }
  }

  @override
  void dispose() {
    _stopStatusPolling();
    super.dispose();
  }

  void _startStatusPolling() {
    _statusPollingTimer = Timer.periodic(const Duration(seconds: 10), (timer) async {
      if (mounted) {
        await _checkBookingStatus(isPolling: true);
        
        // Stop polling if status is no longer PENDING
        if (_currentStatus != 'PENDING') {
          _stopStatusPolling();
        }
      }
    });
  }

  void _stopStatusPolling() {
    _statusPollingTimer?.cancel();
    _statusPollingTimer = null;
  }

  Future<void> _checkBookingStatus({bool isPolling = false}) async {
    if (!isPolling) {
      setState(() {
        _isRefreshing = true;
      });
    }

    try {
      // Use the specific booking endpoint
      final response = await http.get(
        Uri.parse('${ApiService.baseUrl}/bookings/${_currentBooking['id']}'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final updatedBooking = jsonDecode(response.body);
        String oldStatus = _currentStatus;
        String newStatus = updatedBooking['bookingStatus']?.toString().toUpperCase() ?? 'PENDING';
        
        setState(() {
          _currentBooking = updatedBooking;
          _currentStatus = newStatus;
          _lastUpdated = DateTime.now();
          if (!isPolling) _isRefreshing = false;
        });

        // Show notification only if status actually changed
        if (oldStatus != newStatus && oldStatus == 'PENDING') {
          _showStatusChangeNotification(newStatus);
        }

        // Stop polling if booking is no longer pending
        if (newStatus != 'PENDING') {
          _stopStatusPolling();
        }
      } else {
        if (!isPolling) {
          setState(() {
            _isRefreshing = false;
          });
          _showErrorSnackBar('Failed to refresh booking status');
        }
      }
    } catch (e) {
      if (!isPolling) {
        setState(() {
          _isRefreshing = false;
        });
        _showErrorSnackBar('Error refreshing: $e');
      }
    }
  }

  void _showStatusChangeNotification(String newStatus) {
    String message = '';
    Color backgroundColor = Colors.blue;
    IconData icon = Icons.info;
    String title = '';
    String actionDescription = '';
    String nextSteps = '';
    String customerAction = '';

    switch (newStatus) {
      case 'CONFIRMED':
        title = '🎉 Booking Confirmed!';
        message = 'Your booking has been ACCEPTED by the owner!';
        backgroundColor = Colors.green;
        icon = Icons.check_circle;
        actionDescription = 'Your booking (#${_currentBooking['id']}) for ${_currentBooking['courtName']} has been accepted by the owner';
        nextSteps = 'Please arrive 15 minutes before your booking time';
        customerAction = 'Please arrive 15 minutes early and bring a valid ID';
        break;
      case 'CANCELLED':
        title = '❌ Booking Declined';
        message = 'Your booking has been REJECTED by the owner';
        backgroundColor = Colors.red;
        icon = Icons.cancel;
        actionDescription = 'Your booking (#${_currentBooking['id']}) for ${_currentBooking['courtName']} has been declined by the owner';
        nextSteps = 'You can book another time slot or contact the owner for alternatives';
        customerAction = 'Please select a different time slot or contact support';
        break;
    }

    if (message.isNotEmpty) {
      // Show enhanced notification dialog
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            contentPadding: EdgeInsets.zero,
            content: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: LinearGradient(
                  colors: [backgroundColor.withOpacity(0.1), Colors.white],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Status Icon and Title
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: backgroundColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(50),
                    ),
                    child: Icon(
                      icon,
                      size: 48,
                      color: backgroundColor,
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: backgroundColor,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  
                  // Action Description
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: backgroundColor.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      actionDescription,
                      style: TextStyle(
                        fontSize: 14,
                        color: backgroundColor.withOpacity(0.8),
                        fontWeight: FontWeight.w500,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  // Next Steps
                  if (nextSteps.isNotEmpty) ...[
                    const Text(
                      'Next Steps:',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      nextSteps,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.black54,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                  ],
                  
                  // Customer Action Required
                  if (customerAction.isNotEmpty) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.orange.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.orange.withOpacity(0.3)),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.info_outline,
                            color: Colors.orange,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              customerAction,
                              style: const TextStyle(
                                fontSize: 13,
                                color: Colors.orange,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  
                  // Action Buttons
                  Row(
                    children: [
                      Expanded(
                        child: TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: const Text(
                            'Dismiss',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.of(context).pop();
                            // Optionally navigate to history or home
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: backgroundColor,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: const Text(
                            'Got it!',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      );
      
      // Also show the simple snackbar as backup
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(icon, color: Colors.white, size: 20),
              const SizedBox(width: 12),
              Expanded(child: Text(message)),
            ],
          ),
          backgroundColor: backgroundColor,
          duration: const Duration(seconds: 5),
          action: SnackBarAction(
            label: 'View',
            textColor: Colors.white,
            onPressed: () {
              // Scroll to top to show status
              Scrollable.ensureVisible(context);
            },
          ),
        ),
      );
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final status = _currentStatus;
    final isConfirmed = status == 'CONFIRMED';
    final isPending = status == 'PENDING';

    // Debug print to verify booking object
    print('BookingDetailsScreen booking object:');
    print(_currentBooking);

    Color statusColor = isPending ? Colors.orange : 
                       isConfirmed ? Colors.green : 
                       Colors.red;

    IconData statusIcon = isPending ? Icons.hourglass_empty :
                         isConfirmed ? Icons.check_circle :
                         Icons.cancel;

    String statusMessage = isPending ? 'Waiting for owner approval...' :
                          isConfirmed ? 'Your booking is confirmed! ✅' :
                          'Booking was rejected by owner ❌';

    // Get screenshot URL from either key
    final screenshotUrl = _currentBooking['paymentScreenshotUrl'] ?? _currentBooking['paymentScreenshot'] ?? '';

  return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.1),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: IconButton(
            icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.purple, size: 20),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        title: const Text(
          'Booking Details',
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.w700,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
        actions: [
          // Show polling indicator for pending bookings
          if (_currentStatus == 'PENDING')
            Container(
              margin: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                      // payment screenshot display handled in existing later section
                  children: [
                    SizedBox(
                      width: 12,
                      height: 12,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.orange.shade600),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Checking...',
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.orange.shade600,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          Container(
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                  ),
              ],
            ),
            child: IconButton(
              icon: _isRefreshing 
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.purple),
                      ),
                    )
                  : const Icon(Icons.refresh_rounded, color: Colors.purple, size: 20),
              onPressed: _isRefreshing ? null : () => _checkBookingStatus(isPolling: false),
              tooltip: 'Refresh Status',
            ),
          ),
        ],
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.purple.shade50, Colors.white],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Status Header Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [statusColor.withOpacity(0.8), statusColor],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: statusColor.withOpacity(0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(
                      statusIcon,
                      size: 40,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    status,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    statusMessage,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Booking Information Card
            Container(
              padding: const EdgeInsets.all(24),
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Colors.purple.shade300, Colors.blue.shade300],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.sports_soccer_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 16),
                      const Text(
                        'Booking Information',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 24),
                  
                  _DetailRow(
                    icon: Icons.confirmation_number_rounded,
                    iconColor: Colors.purple,
                    label: 'Booking Number',
                    value: ' #${widget.bookingIndex + 1}',
                  ),
                  _DetailRow(
                    icon: Icons.stadium_rounded,
                    iconColor: Colors.green,
                    label: 'Court Name',
                    value: _currentBooking['courtName'] ?? 'N/A',
                  ),
                  _DetailRow(
                    icon: Icons.person_rounded,
                    iconColor: Colors.blue,
                    label: 'Customer Name',
                    value: _currentBooking['customerName'] ?? 'N/A',
                  ),
                  _DetailRow(
                    icon: Icons.phone_rounded,
                    iconColor: Colors.orange,
                    label: 'Phone Number',
                    value: _currentBooking['customerPhone'] ?? 'N/A',
                  ),
                  _DetailRow(
                    icon: Icons.email_rounded,
                    iconColor: Colors.cyan,
                    label: 'Email',
                    value: _currentBooking['customerEmail'] ?? 'N/A',
                  ),
                  _DetailRow(
                    icon: Icons.calendar_today_rounded,
                    iconColor: Colors.red,
                    label: 'Date',
                    value: _currentBooking['date'] ?? 'N/A',
                  ),
                  _DetailRow(
                    icon: Icons.access_time_rounded,
                    iconColor: Colors.indigo,
                    label: 'Play Time',
                    value: _currentBooking['timeSlot'] != null 
                        ? '${_currentBooking['timeSlot']['start']} - ${_currentBooking['timeSlot']['end']}'
                        : 'N/A',
                  ),
                  _DetailRow(
                    icon: Icons.timer_rounded,
                    iconColor: Colors.teal,
                    label: 'Duration',
                    value: '${_currentBooking['duration'] ?? 1} hour(s)',
                  ),
                  _DetailRow(
                    icon: Icons.currency_rupee_rounded,
                    iconColor: Colors.green,
                    label: 'Total Amount',
                    value: 'Rs ${_currentBooking['totalAmount'] ?? '0'}',
                    isAmount: true,
                  ),
                  if (_currentBooking['notes'] != null && _currentBooking['notes'].toString().isNotEmpty)
                    _DetailRow(
                      icon: Icons.note_rounded,
                      iconColor: Colors.purple,
                      label: 'Notes',
                      value: _currentBooking['notes'],
                    ),
                ],
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Owner Action Reason Section (only show if booking is confirmed or rejected)
            if (_currentStatus != 'PENDING') ...[
              Container(
                padding: const EdgeInsets.all(24),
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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                _currentStatus == 'CONFIRMED' ? Colors.green.shade300 : Colors.red.shade300,
                                _currentStatus == 'CONFIRMED' ? Colors.blue.shade300 : Colors.orange.shade300,
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            _currentStatus == 'CONFIRMED' ? Icons.check_circle_rounded : Icons.cancel_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Text(
                          _currentStatus == 'CONFIRMED' ? 'Owner Response' : 'Rejection Details',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: Colors.black87,
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 20),
                    
                    // Status Row
                    _DetailRow(
                      icon: _currentStatus == 'CONFIRMED' ? Icons.verified_rounded : Icons.error_rounded,
                      iconColor: _currentStatus == 'CONFIRMED' ? Colors.green : Colors.red,
                      label: 'Status',
                      value: _currentStatus == 'CONFIRMED' ? 'Booking Accepted ✅' : 'Booking Rejected ❌',
                    ),
                    
                    // Reason Row (if available)
                    if (_getOwnerReason() != null && _getOwnerReason()!.isNotEmpty)
                      _DetailRow(
                        icon: Icons.chat_bubble_rounded,
                        iconColor: Colors.blue,
                        label: _currentStatus == 'CONFIRMED' ? 'Acceptance Reason' : 'Rejection Reason',
                        value: _getOwnerReason()!,
                      ),
                    
                    // Action timestamp (if available)
                    if (_currentBooking['updatedAt'] != null)
                      _DetailRow(
                        icon: Icons.schedule_rounded,
                        iconColor: Colors.grey,
                        label: 'Response Time',
                        value: _formatUpdateTime(_currentBooking['updatedAt']),
                      ),
                      
                    // Additional info based on status
                    if (_currentStatus == 'CONFIRMED') ...[
                      const SizedBox(height: 16),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.green.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.green.withOpacity(0.3)),
                        ),
                        child: const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.info_rounded, color: Colors.green, size: 18),
                                SizedBox(width: 8),
                                Text(
                                  'Next Steps',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.green,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 8),
                            Text(
                              '• Please arrive 15 minutes before your booking time\n• Bring a valid ID for verification\n• Contact the court if you need to make any changes',
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.green,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ] else ...[
                      const SizedBox(height: 16),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.red.withOpacity(0.3)),
                        ),
                        child: const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.lightbulb_rounded, color: Colors.red, size: 18),
                                SizedBox(width: 8),
                                Text(
                                  'What\'s Next?',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.red,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 8),
                            Text(
                              '• Try booking a different time slot\n• Contact the court owner for alternatives\n• Check court availability for other dates',
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.red,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              
              const SizedBox(height: 24),
            ],
            
            // Payment Screenshot Section
            Container(
              padding: const EdgeInsets.all(24),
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                children: [
                  Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                    colors: [Colors.green.shade300, Colors.blue.shade300],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.receipt_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                  ),
                  const SizedBox(width: 16),
                  const Text(
                  'Payment Screenshot',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Colors.black87,
                  ),
                  ),
                ],
                ),
                const SizedBox(height: 10),
                // Added branding image

                Container(
                width: double.infinity,
                height: 120,
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: screenshotUrl != null && screenshotUrl.toString().isNotEmpty
                    ? GestureDetector(
                      onTap: () {
                        Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ScreenshotViewScreen(
                          screenshotUrl: screenshotUrl,
                          bookingId: _currentBooking['bookingId']?.toString() ?? _currentBooking['id']?.toString() ?? 'Unknown',
                          ),
                        ),
                        );
                      },
                      child: Image.network(
                        screenshotUrl,
                        height: 120,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Image.asset(
                          'assets/branding/p.jpg',
                          height: 120,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),
                      )
                    : GestureDetector(
                      onTap: () {
                        Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ScreenshotViewScreen(
                          screenshotUrl: 'assets/branding/p.jpg',
                          bookingId: _currentBooking['bookingId']?.toString() ?? _currentBooking['id']?.toString() ?? 'Unknown',
                          ),
                        ),
                        );
                      },
                      child: Image.asset(
                        'assets/branding/p.jpg',
                        height: 120,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                ),
                ),
                const SizedBox(height: 16),
                // View Screenshot Button
                SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    final imageUrl = screenshotUrl != null && screenshotUrl.toString().isNotEmpty 
                        ? screenshotUrl 
                        : 'assets/branding/p.jpg';
                    Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ScreenshotViewScreen(
                      screenshotUrl: imageUrl,
                      bookingId: _currentBooking['bookingId']?.toString() ?? _currentBooking['id']?.toString() ?? 'Unknown',
                      ),
                    ),
                    );
                  },
                  icon: const Icon(Icons.fullscreen_rounded, size: 18),
                  label: const Text('View Full Screenshot'),
                  style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purple,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                  ),
                ),
                ),
              ],
              ),
            ),
            
            const SizedBox(height: 32),
            
            // Last Updated Info
            if (_lastUpdated != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.update_rounded, size: 16, color: Colors.grey.shade600),
                        const SizedBox(width: 8),
                        Text(
                          'Last updated: ${_formatTime(_lastUpdated!)}',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    if (_currentStatus == 'PENDING') ...[
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.autorenew_rounded, size: 14, color: Colors.orange.shade600),
                          const SizedBox(width: 6),
                          Text(
                            'Auto-checking every 10 seconds',
                            style: TextStyle(
                              color: Colors.orange.shade600,
                              fontSize: 10,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    final difference = now.difference(time);
    
    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes} minutes ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours} hours ago';
    } else {
      return '${time.day}/${time.month}/${time.year} at ${time.hour}:${time.minute.toString().padLeft(2, '0')}';
    }
  }

  // Get the owner's reason for accepting/rejecting the booking
  String? _getOwnerReason() {
    // Check for rejection reason first (standard field)
    if (_currentBooking['rejectionReason'] != null && _currentBooking['rejectionReason'].toString().isNotEmpty) {
      return _currentBooking['rejectionReason'].toString();
    }
    
    // Check for acceptance reason (might be stored in different fields)
    if (_currentBooking['acceptanceReason'] != null && _currentBooking['acceptanceReason'].toString().isNotEmpty) {
      return _currentBooking['acceptanceReason'].toString();
    }
    
    // Check for general reason field
    if (_currentBooking['reason'] != null && _currentBooking['reason'].toString().isNotEmpty) {
      return _currentBooking['reason'].toString();
    }
    
    // Check for action reason (from booking actions)
    if (_currentBooking['actionReason'] != null && _currentBooking['actionReason'].toString().isNotEmpty) {
      return _currentBooking['actionReason'].toString();
    }
    
    return null;
  }

  // Format update time for display
  String _formatUpdateTime(String? updatedAtString) {
    if (updatedAtString == null || updatedAtString.isEmpty) {
      return 'Unknown';
    }
    
    try {
      final updatedAt = DateTime.parse(updatedAtString);
      final now = DateTime.now();
      final difference = now.difference(updatedAt);
      
      if (difference.inMinutes < 1) {
        return 'Just now';
      } else if (difference.inMinutes < 60) {
        return '${difference.inMinutes} minutes ago';
      } else if (difference.inHours < 24) {
        return '${difference.inHours} hours ago';
      } else if (difference.inDays < 7) {
        return '${difference.inDays} days ago';
      } else {
        return '${updatedAt.day}/${updatedAt.month}/${updatedAt.year} at ${updatedAt.hour}:${updatedAt.minute.toString().padLeft(2, '0')}';
      }
    } catch (e) {
      return 'Unknown';
    }
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;
  final bool isAmount;

  const _DetailRow({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
    this.isAmount = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              size: 18,
              color: iconColor,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: isAmount ? 18 : 15,
                    fontWeight: isAmount ? FontWeight.w700 : FontWeight.w600,
                    color: isAmount ? Colors.green.shade700 : Colors.black87,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
