import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:io';
import '../services/api_constants.dart';
import 'main_navigation.dart';
import 'history_screen_clean.dart';

class TimeSlot {
  final String startTime;
  final String endTime;
  final bool isAvailable;

  TimeSlot({
    required this.startTime,
    required this.endTime,
    required this.isAvailable,
  });
}

class BookingScreen extends StatefulWidget {
  final String courtId;
  final String courtName;
  final double pricePerHour;

  const BookingScreen({
    super.key,
    required this.courtId,
    required this.courtName,
    required this.pricePerHour,
  });

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _customerNameController = TextEditingController();
  final _customerPhoneController = TextEditingController();
  final _customerEmailController = TextEditingController();
  final _notesController = TextEditingController();

  DateTime? _selectedDate;
  TimeSlot? _selectedTimeSlot;
  File? _paymentScreenshot;
  bool _isLoading = false;
  List<TimeSlot> _timeSlots = [];

  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    print('BookingScreen initialized for court: ${widget.courtName}, price: ${widget.pricePerHour}');
    
    // Pre-populate phone field with current user phone
    _customerPhoneController.text = ApiConstants.currentUserPhone;
    
    // Validate inputs
    if (widget.courtName.isEmpty) {
      print('Warning: Court name is empty');
    }
    if (widget.pricePerHour <= 0) {
      print('Warning: Invalid price: ${widget.pricePerHour}');
    }
    
    _generateTimeSlots();
  }

  @override
  void dispose() {
    _customerNameController.dispose();
    _customerPhoneController.dispose();
    _customerEmailController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _generateTimeSlots() {
    _timeSlots = [];
    for (int hour = 6; hour < 20; hour++) {
      final startTime = _formatTime(hour, 0);
      final endTime = _formatTime(hour + 1, 0);
      
      // For demo purposes, randomly make some slots unavailable
      // In real app, you'd fetch this from your backend based on existing bookings
      bool isAvailable = true;
      if (_selectedDate != null) {
        // Example: Make some slots unavailable (you'd get this from your backend)
        isAvailable = !(hour == 10 || hour == 14 || hour == 16); // Example unavailable slots
      }
      
      _timeSlots.add(TimeSlot(
        startTime: startTime,
        endTime: endTime,
        isAvailable: isAvailable,
      ));
    }
  }

  String _formatTime(int hour, int minute) {
    return '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
  }

  String _formatTimeDisplay(String time) {
    final parts = time.split(':');
    final hour = int.parse(parts[0]);
    final minute = int.parse(parts[1]);
    
    if (hour == 0) {
      return '12:${minute.toString().padLeft(2, '0')} AM';
    } else if (hour < 12) {
      return '$hour:${minute.toString().padLeft(2, '0')} AM';
    } else if (hour == 12) {
      return '12:${minute.toString().padLeft(2, '0')} PM';
    } else {
      return '${hour - 12}:${minute.toString().padLeft(2, '0')} PM';
    }
  }

  Future<void> _selectDate() async {
    final DateTime now = DateTime.now();
    final DateTime tomorrow = now.add(const Duration(days: 1));
    
    await showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Select Date'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.today, color: Colors.purple),
                title: Text('Today - ${_formatDate(now)}'),
                onTap: () {
                  setState(() {
                    _selectedDate = now;
                    _selectedTimeSlot = null; // Reset time slot when date changes
                    _generateTimeSlots(); // Refresh time slots for new date
                  });
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.event, color: Colors.purple), // Changed from Icons.calendar_today to Icons.event
                title: Text('Tomorrow - ${_formatDate(tomorrow)}'),
                onTap: () {
                  setState(() {
                    _selectedDate = tomorrow;
                    _selectedTimeSlot = null; // Reset time slot when date changes
                    _generateTimeSlots(); // Refresh time slots for new date
                  });
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${date.day} ${months[date.month - 1]}, ${date.year}';
  }

  Future<void> _pickPaymentScreenshot() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 80,
      );
      
      if (image != null) {
        setState(() {
          _paymentScreenshot = File(image.path);
        });
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Payment screenshot selected'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error picking image: $e')),
      );
    }
  }

  // Upload payment screenshot to backend
  Future<String> _uploadPaymentScreenshot(String filePath) async {
    try {
      print('Uploading screenshot from: $filePath');
      
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('http://10.253.48.186:8080/v1/api/upload-screenshot'),
      );

      // Add the file to the request
      request.files.add(await http.MultipartFile.fromPath('file', filePath));
      
      // Add headers
      request.headers.addAll({
        'Accept': 'application/json',
      });

      print('Sending multipart request to upload screenshot...');
      final response = await request.send().timeout(const Duration(seconds: 30));
      
      print('Upload response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final responseBody = await response.stream.bytesToString();
        print('Upload response body: $responseBody');
        
        final responseData = json.decode(responseBody);
        final fileUrl = responseData['fileUrl'] ?? responseData['url'] ?? '';
        
        if (fileUrl.isEmpty) {
          throw Exception('No file URL returned from server');
        }
        
        return fileUrl;
      } else {
        final responseBody = await response.stream.bytesToString();
        print('Upload failed with body: $responseBody');
        throw Exception('Failed to upload screenshot: ${response.statusCode}');
      }
    } catch (e) {
      print('Upload error: $e');
      throw Exception('Error uploading screenshot: $e');
    }
  }

  double get totalAmount => widget.pricePerHour * 1; // 1 hour slots
  // Extract backend error message if present
  String _extractError(http.Response response) {
    try {
      final body = jsonDecode(response.body);
      if (body is Map && body['message'] != null) return body['message'].toString();
      return 'Request failed (${response.statusCode})';
    } catch (_) {
      return 'Request failed (${response.statusCode})';
    }
  }

  // Upload with retry (exponential backoff) returning URL
  Future<String> _safeUploadPaymentScreenshot(String filePath) async {
    int attempt = 0;
    final delays = [const Duration(milliseconds: 500), const Duration(seconds: 1)];
    while (true) {
      attempt++;
      try {
        return await _uploadPaymentScreenshot(filePath);
      } catch (e) {
        if (attempt > delays.length + 1) rethrow;
        final delay = delays[attempt - 1];
        print('Upload attempt $attempt failed: $e -> retrying in ${delay.inMilliseconds}ms');
        await Future.delayed(delay);
      }
    }
  }

  void _validateBookingData(Map<String, dynamic> data) {
    // Validate all required fields are present and valid (based on backend error response)
  final requiredFields = ['customerName', 'customerPhone', 'customerEmail', 'courtId', 'courtName', 'bookingDate', 'timeSlot', 'totalAmount'];
    
    for (String field in requiredFields) {
      if (!data.containsKey(field) || data[field] == null) {
        throw Exception('Missing required field: $field');
      }
    }
    
    // Validate data types
    if (data['courtId'] is! int) {
      throw Exception('courtId must be a number');
    }
    if (data['totalAmount'] is! double && data['totalAmount'] is! int) {
      throw Exception('totalAmount must be a number');
    }
    if (data['timeSlot'] is! Map) {
      throw Exception('timeSlot must be an object');
    }
    
    // Validate timeSlot structure
    final timeSlot = data['timeSlot'] as Map<String, dynamic>;
    if (!timeSlot.containsKey('start') || !timeSlot.containsKey('end')) {
      throw Exception('timeSlot must have start and end times');
    }
    
    // Validate string fields are not empty
    if (data['customerName'].toString().trim().isEmpty) {
      throw Exception('customerName cannot be empty');
    }
    if (data['customerPhone'].toString().trim().isEmpty) {
      throw Exception('customerPhone cannot be empty');
    }
    if (data['customerEmail'].toString().trim().isEmpty) {
      throw Exception('customerEmail cannot be empty');
    }
  // courtName now included explicitly in payload due to backend validation requirement
    
    print('✅ Booking data validation passed');
  }

  Future<void> _submitBooking() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a date')),
      );
      return;
    }
    if (_selectedTimeSlot == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a time slot')),
      );
      return;
    }
    
    // Check if payment screenshot is required
    if (_paymentScreenshot == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please upload payment screenshot'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // Validate required fields before sending
      if (_customerNameController.text.trim().isEmpty) {
        throw Exception('Customer name is required');
      }
      if (_customerPhoneController.text.trim().isEmpty) {
        throw Exception('Phone number is required');
      }
      if (_customerEmailController.text.trim().isEmpty) {
        throw Exception('Email is required');
      }
      if (_selectedDate == null) {
        throw Exception('Date selection is required');
      }
      if (_selectedTimeSlot == null) {
        throw Exception('Time slot selection is required');
      }

      // Email regex
      final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
      if (!emailRegex.hasMatch(_customerEmailController.text.trim())) {
        throw Exception('Please enter a valid email');
      }

      // Create booking (without courtName / paymentScreenshot)
      // Normalize phone to digits only
      final normalizedPhone = _customerPhoneController.text.trim().replaceAll(RegExp(r'[^0-9]'), '');
      if (normalizedPhone.length != 10) {
        throw Exception('Phone must be 10 digits');
      }
      final bookingDateStr = '${_selectedDate!.year}-${_selectedDate!.month.toString().padLeft(2, '0')}-${_selectedDate!.day.toString().padLeft(2, '0')}';
      final bookingData = {
        'customerName': _customerNameController.text.trim(),
        'customerPhone': normalizedPhone,
        'customerEmail': _customerEmailController.text.trim(),
        'courtId': int.tryParse(widget.courtId) ?? 1,
        'courtName': widget.courtName,
        // Backend expects bookingDate (not date); keep both for compatibility
        'bookingDate': bookingDateStr,
        'date': bookingDateStr,
        'timeSlot': {
          // Provide multiple key variants to satisfy backend expectations
          'start': _selectedTimeSlot!.startTime,
          'end': _selectedTimeSlot!.endTime,
          'startTime': _selectedTimeSlot!.startTime,
          'endTime': _selectedTimeSlot!.endTime,
        },
        'duration': 60,
        'totalAmount': totalAmount,
        'notes': _notesController.text.trim().isEmpty ? 'No additional notes' : _notesController.text.trim(),
        'paymentStatus': 'Pending',
        'paymentScreenshotUrl': null,
      };
      _validateBookingData(bookingData);
      print('Creating booking payload: $bookingData');
      final createResp = await http.post(
        Uri.parse('http://10.253.48.186:8080/v1/api/bookings'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(bookingData),
      ).timeout(const Duration(seconds: 30));
      print('Create booking status: ${createResp.statusCode} body: ${createResp.body}');
      if (createResp.statusCode != 200 && createResp.statusCode != 201) {
        // Log detailed server validation errors if present
        try {
          final errBody = jsonDecode(createResp.body);
          if (errBody is Map && errBody['errors'] != null) {
            print('Server validation errors: ${errBody['errors']}');
          }
        } catch (_) {}
        throw Exception(_extractError(createResp));
      }
      final created = jsonDecode(createResp.body) as Map<String, dynamic>;
      final bookingId = created['id'] ?? created['bookingId'];
      // Upload screenshot after booking creation
      if (bookingId != null && _paymentScreenshot != null) {
        try {
          final url = await _safeUploadPaymentScreenshot(_paymentScreenshot!.path);
          final patchResp = await http.patch(
            Uri.parse('http://10.253.48.186:8080/v1/api/bookings/$bookingId'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode({'paymentScreenshotUrl': url, 'paymentStatus': 'Submitted'}),
          ).timeout(const Duration(seconds: 20));
          print('Patch screenshot status: ${patchResp.statusCode}');
        } catch (e) {
          print('Non-fatal screenshot patch error: $e');
        }
      }

      if (true) {
        // Show clean white success dialog
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (BuildContext context) {
            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(28),
              ),
              backgroundColor: Colors.white,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(
                    color: Colors.grey.shade200,
                    width: 1,
                  ),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 38),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        color: Colors.green,
                        borderRadius: BorderRadius.circular(60),
                      ),
                      child: const Icon(
                        Icons.check_circle_rounded,
                        size: 54,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Booking Submitted!',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1F2937),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Your booking has been submitted and is awaiting owner approval.',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 16,
                        color: Colors.grey.shade700,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 22),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.orange.shade50,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: Colors.orange.shade200),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.hourglass_empty, color: Colors.orange, size: 24),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Status: PENDING - You will be notified when the owner responds',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 15,
                                color: Colors.orange.shade700,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),
                    Text(
                      'Next Steps:',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey.shade800,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '• Check your booking history for status updates\n• You will receive a notification when owner responds\n• Keep your phone accessible for any updates',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 13,
                        color: Colors.grey.shade600,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 30),
                    Row(
                      children: [
                        Expanded(
                          child: TextButton(
                            onPressed: () {
                              Navigator.of(context).pop();
                              // Navigate to MainNavigation with Home tab (index 0)
                              Navigator.of(context).pushAndRemoveUntil(
                                MaterialPageRoute(builder: (_) => const MainNavigation()),
                                (route) => false,
                              );
                            },
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                                side: BorderSide(color: Colors.grey.shade300),
                              ),
                            ),
                            child: const Text(
                              'Back to Home',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 16,
                                color: Colors.grey,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 18),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.of(context).pop();
                              // Navigate directly to History screen
                              Navigator.of(context).pushAndRemoveUntil(
                                MaterialPageRoute(builder: (_) => const HistoryScreen(showNavBar: false)),
                                (route) => false,
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF7C3AED),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text(
                              'View History',
                              style: TextStyle(
                                fontFamily: 'Poppins',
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
  }
    } on http.ClientException catch (e) {
      print('Network error: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Network error - Please check your internet connection'),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 5),
        ),
      );
    } on FormatException catch (e) {
      print('Data format error: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Data format error - Please try again'),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 5),
        ),
      );
    } catch (e) {
      print('Booking error: $e');
      String displayMessage = e.toString();
      if (displayMessage.startsWith('Exception: ')) {
        displayMessage = displayMessage.substring(11);
      }
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $displayMessage'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 5),
        ),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Widget _buildTimeSlotGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 2.5,
      ),
      itemCount: _timeSlots.length,
      itemBuilder: (context, index) {
        final slot = _timeSlots[index];
        final isSelected = _selectedTimeSlot == slot;
        
        return GestureDetector(
          onTap: slot.isAvailable ? () {
            setState(() {
              _selectedTimeSlot = slot;
            });
          } : null,
          child: Container(
            decoration: BoxDecoration(
              color: slot.isAvailable 
                  ? (isSelected ? Colors.purple : Colors.white)
                  : Colors.grey.shade200,
              border: Border.all(
                color: slot.isAvailable 
                    ? (isSelected ? Colors.purple : Colors.grey.shade300)
                    : Colors.grey.shade300,
                width: isSelected ? 2 : 1,
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '${_formatTimeDisplay(slot.startTime)} - ${_formatTimeDisplay(slot.endTime)}',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                    color: slot.isAvailable 
                        ? (isSelected ? Colors.white : Colors.black87)
                        : Colors.grey.shade500,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                Text(
                  slot.isAvailable ? 'Available' : 'Booked',
                  style: TextStyle(
                    fontSize: 10,
                    color: slot.isAvailable 
                        ? (isSelected ? Colors.white70 : Colors.green.shade600)
                        : Colors.grey.shade500,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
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
        title: Column(
          children: [
            Text(
              'Book ${widget.courtName}',
              style: const TextStyle(
                color: Colors.black87,
                fontWeight: FontWeight.w700,
                fontSize: 20,
              ),
            ),
            Text(
              'Rs ${widget.pricePerHour.toStringAsFixed(0)}/hour',
              style: TextStyle(
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w500,
                fontSize: 14,
              ),
            ),
          ],
        ),
        centerTitle: true,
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
  body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Enhanced Court Info Card
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.purple.shade600, Colors.blue.shade600],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.purple.withOpacity(0.3),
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
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.sports_soccer_rounded,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.courtName,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              'Premium Futsal Court',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.white.withOpacity(0.8),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      _buildInfoChip(Icons.schedule, '6 AM - 8 PM'),
                      const SizedBox(width: 12),
                      _buildInfoChip(Icons.groups, '10 Players'),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Enhanced Date Selection
            _buildSectionHeader('Select Date', Icons.calendar_today_rounded),
            const SizedBox(height: 16),
            
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: InkWell(
                onTap: _selectDate,
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.purple.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.calendar_today_rounded, color: Colors.purple),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _selectedDate == null ? 'Choose Date' : 'Selected Date',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey.shade600,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _selectedDate == null
                                  ? 'Tap to select date'
                                  : _formatDate(_selectedDate!),
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: _selectedDate == null ? Colors.grey.shade400 : Colors.black87,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.arrow_forward_ios_rounded,
                        color: Colors.grey.shade400,
                        size: 16,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Enhanced Time Slot Selection
            _buildSectionHeader('Select Time Slot', Icons.access_time_rounded),
            const SizedBox(height: 16),
            
            if (_selectedDate == null)
              Container(
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Center(
                  child: Column(
                    children: [
                      Icon(Icons.access_time_outlined, size: 48, color: Colors.grey.shade400),
                      const SizedBox(height: 16),
                      Text(
                        'Select a date first',
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Choose your preferred date to see available time slots',
                        style: TextStyle(
                          color: Colors.grey.shade500,
                          fontSize: 14,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              )
            else ...[
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    _buildTimeSlotGrid(),
                    const SizedBox(height: 20),
                    // Enhanced Legend
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildLegendItem(Colors.white, Colors.grey.shade300, 'Available'),
                        _buildLegendItem(Colors.purple, Colors.purple, 'Selected'),
                        _buildLegendItem(Colors.grey.shade200, Colors.grey.shade300, 'Booked'),
                      ],
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 24),

            // Enhanced Booking Summary
            if (_selectedTimeSlot != null) ...[
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.green.shade50, Colors.blue.shade50],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.green.shade200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.green.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.check_circle, color: Colors.green, size: 20),
                        ),
                        const SizedBox(width: 12),
                        const Text(
                          'Booking Summary',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildSummaryRow('Date', _formatDate(_selectedDate!)),
                    _buildSummaryRow('Time', '${_formatTimeDisplay(_selectedTimeSlot!.startTime)} - ${_formatTimeDisplay(_selectedTimeSlot!.endTime)}'),
                    _buildSummaryRow('Duration', '1 hour'),
                    const Divider(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total Amount:',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.green,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'Rs ${totalAmount.toStringAsFixed(0)}',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],

            // Enhanced Customer Information
            _buildSectionHeader('Customer Information', Icons.person_rounded),
            const SizedBox(height: 16),
            
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  _buildEnhancedTextField(
                    controller: _customerNameController,
                    label: 'Full Name',
                    icon: Icons.person_rounded,
                    validator: (value) {
                      if (value?.isEmpty ?? true) return 'Please enter your name';
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  _buildEnhancedTextField(
                    controller: _customerPhoneController,
                    label: 'Phone Number',
                    icon: Icons.phone_rounded,
                    keyboardType: TextInputType.phone,
                    validator: (value) {
                      if (value?.isEmpty ?? true) return 'Please enter your phone number';
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  _buildEnhancedTextField(
                    controller: _customerEmailController,
                    label: 'Email Address',
                    icon: Icons.email_rounded,
                    keyboardType: TextInputType.emailAddress,
                    validator: (value) {
                      if (value?.isEmpty ?? true) return 'Please enter your email';
                      if (!value!.contains('@')) return 'Please enter a valid email';
                      return null;
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Enhanced Payment QR Code Section
            _buildSectionHeader('Payment QR Code', Icons.qr_code_rounded),
            const SizedBox(height: 16),
            
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.blue.shade50, Colors.purple.shade50],
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'Scan to Pay',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Colors.purple,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Image.asset(
                      'assets/branding/qrcode.png',
                      width: 200,
                      height: 300,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) {
                        print('QR Code loading error: $error');
                        print('Stack trace: $stackTrace');
                        return Container(
                          width: 200,
                          height: 200,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.error_outline, size: 40, color: Colors.grey.shade500),
                              const SizedBox(height: 8),
                              Text(
                                'QR Code unavailable',
                                style: TextStyle(color: Colors.grey.shade600),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Please contact support',
                                style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (_selectedTimeSlot != null)
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.green.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.green.shade200),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.currency_rupee, color: Colors.green, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            'Amount: NRP ${totalAmount.toStringAsFixed(0)}',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.green,
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 12),
                  Text(
                    '💳 Scan to complete payment',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade600,
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Enhanced Payment Screenshot Section
            _buildSectionHeader('Upload Payment Screenshot', Icons.receipt_rounded),
            const SizedBox(height: 16),
            
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: InkWell(
                onTap: _pickPaymentScreenshot,
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  height: 160,
                  padding: const EdgeInsets.all(20),
                  child: _paymentScreenshot == null
                      ? Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.blue.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(Icons.cloud_upload_rounded, size: 32, color: Colors.blue),
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'Upload payment screenshot',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.blue,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Take screenshot after payment & upload here',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        )
                      : Stack(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.file(
                                _paymentScreenshot!,
                                width: double.infinity,
                                height: double.infinity,
                                fit: BoxFit.cover,
                              ),
                            ),
                            Positioned(
                              top: 8,
                              right: 8,
                              child: GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _paymentScreenshot = null;
                                  });
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: const BoxDecoration(
                                    color: Colors.red,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.close, color: Colors.white, size: 16),
                                ),
                              ),
                            ),
                            Positioned(
                              bottom: 8,
                              left: 8,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.green,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: const Text(
                                  '✓ Uploaded',
                                  style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
                                ),
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Enhanced Notes Section
            // Enhanced Notes Section
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: TextFormField(
                controller: _notesController,
                decoration: InputDecoration(
                  labelText: 'Additional Notes (optional)',
                  prefixIcon: const Icon(Icons.note_rounded, color: Colors.purple),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Colors.purple, width: 2),
                  ),
                  labelStyle: const TextStyle(color: Colors.purple),
                ),
                maxLines: 3,
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildSubmitBar(),
    );
  }

  Widget _buildSubmitBar() {
    final bool ready = _selectedDate != null &&
        _selectedTimeSlot != null &&
        _customerNameController.text.trim().isNotEmpty &&
        _customerPhoneController.text.trim().isNotEmpty &&
        _customerEmailController.text.trim().isNotEmpty &&
        _paymentScreenshot != null &&
        !_isLoading;
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 12,
              offset: const Offset(0, -2),
            ),
          ],
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _selectedTimeSlot != null && _selectedDate != null
                        ? '${_formatDate(_selectedDate!)}\n${_formatTimeDisplay(_selectedTimeSlot!.startTime)} - ${_formatTimeDisplay(_selectedTimeSlot!.endTime)}'
                        : 'Select date & time',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Rs ${totalAmount.toStringAsFixed(0)}',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: Colors.purple,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            SizedBox(
              width: 160,
              height: 52,
              child: ElevatedButton(
                onPressed: ready ? _submitBooking : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF7C3AED),
                  disabledBackgroundColor: Colors.grey.shade300,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: _isLoading
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        'Book Now',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Helper widgets for enhanced UI
Widget _buildInfoChip(IconData icon, String text) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    decoration: BoxDecoration(
      color: Colors.white.withOpacity(0.2),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: Colors.white, size: 16),
        const SizedBox(width: 6),
        Text(
          text,
          style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w500),
        ),
      ],
    ),
  );
}

Widget _buildSectionHeader(String title, IconData icon) {
  return Row(
    children: [
      Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.purple.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: Colors.purple, size: 20),
      ),
      const SizedBox(width: 12),
      Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Colors.black87,
        ),
      ),
    ],
  );
}

Widget _buildLegendItem(Color bgColor, Color borderColor, String label) {
  return Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 16,
        height: 16,
        decoration: BoxDecoration(
          color: bgColor,
          border: Border.all(color: borderColor),
          borderRadius: BorderRadius.circular(4),
        ),
      ),
      const SizedBox(width: 6),
      Text(
        label,
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
      ),
    ],
  );
}

Widget _buildSummaryRow(String label, String value) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 14, color: Colors.grey.shade700),
        ),
        Text(
          value,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ],
    ),
  );
}

Widget _buildEnhancedTextField({
  required TextEditingController controller,
  required String label,
  required IconData icon,
  TextInputType? keyboardType,
  String? Function(String?)? validator,
}) {
  return TextFormField(
    controller: controller,
    decoration: InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: Colors.purple),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.purple, width: 2),
      ),
      labelStyle: const TextStyle(color: Colors.purple),
      filled: true,
      fillColor: Colors.grey.shade50,
    ),
    keyboardType: keyboardType,
    validator: validator,
  );
}
