import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:io';
import 'package:image_picker/image_picker.dart';

class PaymentScreen extends StatefulWidget {
  final DateTime? bookingDate;
  final String? bookingTime;
  final String? courtName;
  final double? paymentAmount;

  const PaymentScreen({
    super.key,
    required this.bookingDate,
    required this.bookingTime,
    required this.courtName,
    required this.paymentAmount,
  });

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  bool showQR = false;
  bool showConfirmation = false;
  bool _isLoading = false;

  final TextEditingController _remarksController = TextEditingController();

  // Variables for image upload
  File? _selectedImage;
  String? _base64Image;

  // Booking details from HomeScreen
  late DateTime bookingStart;
  late DateTime bookingEnd;
  late String courtName;
  late double paymentAmount;

  @override
  void initState() {
    super.initState();

    if (widget.bookingDate != null && widget.bookingTime != null && widget.paymentAmount != null) {
      final timeParts = widget.bookingTime!.split(' - ');
      final startTimeString = timeParts[0];
      final endTimeString = timeParts[1];

      final startTimeFormat = DateFormat('h:mm a');
      final endTimeFormat = DateFormat('h:mm a');

      final startTime = startTimeFormat.parse(startTimeString);
      final endTime = endTimeFormat.parse(endTimeString);

      bookingStart = DateTime(
        widget.bookingDate!.year,
        widget.bookingDate!.month,
        widget.bookingDate!.day,
        startTime.hour,
        startTime.minute,
      );
      bookingEnd = DateTime(
        widget.bookingDate!.year,
        widget.bookingDate!.month,
        widget.bookingDate!.day,
        endTime.hour,
        endTime.minute,
      );

      courtName = widget.courtName!;
      paymentAmount = widget.paymentAmount!;
    } else {
      bookingStart = DateTime.now();
      bookingEnd = bookingStart.add(const Duration(hours: 1));
      courtName = "Court #1";
      paymentAmount = 100.0;
    }
  }

  @override
  void dispose() {
    _remarksController.dispose();
    super.dispose();
  }

  // Method to open image picker and convert image to Base64
  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      final imageFile = File(pickedFile.path);
      final imageBytes = await imageFile.readAsBytes();
      final base64String = base64Encode(imageBytes);

      setState(() {
        _selectedImage = imageFile;
        // Prefix the base64 string with the image type for your backend
        _base64Image = "data:image/png;base64,$base64String";
      });
    }
  }

  void openQRPopup() {
    setState(() => showQR = true);
  }

  Future<void> _bookFutsal() async {
    // Check if an image has been selected
    if (_selectedImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please upload a payment screenshot first.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    const apiUrl = 'http://10.253.48.186:8080/v1/api/bookings';
    final url = Uri.parse(apiUrl);

    try {
      final requestBody = json.encode({
        'remarks': _remarksController.text.isEmpty ? 'No remarks' : _remarksController.text,
        'paymentAmount': paymentAmount,
        'paymentScreenshot': _base64Image,
      });

      // --- These print statements will show you the exact request body ---
      print('Sending booking request to: $apiUrl');
      print('Request Body: $requestBody');
      // ------------------------------------------------------------------

      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: requestBody,
      );

      if (response.statusCode == 200) {
        final responseBody = json.decode(response.body);
        setState(() {
          showQR = false;
          showConfirmation = true;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${responseBody['message'] ?? 'Booking successful!'}'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        final responseBody = json.decode(response.body);
        final errorMessage = responseBody['message'] ?? 'An unknown error occurred.';

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Booking Failed: $errorMessage'),
            backgroundColor: Colors.red,
          ),
        );
        // --- These print statements will show the server's error response ---
        print('Booking Failed with status code: ${response.statusCode}');
        print('Server response body: ${response.body}');
        // ----------------------------------------------------------------------
      }
    } on SocketException {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Network Error: Please check your connection.'),
          backgroundColor: Colors.red,
        ),
      );
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $error'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  String getFormattedBookingTime() {
    final dateFormat = DateFormat('EEE, MMM d');
    final timeFormat = DateFormat('h:mm a');
    return '${dateFormat.format(bookingStart)} · ${timeFormat.format(bookingStart)} - ${timeFormat.format(bookingEnd)}';
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.black),
              onPressed: () => Navigator.pop(context),
            ),
            title: const Text(
              "Payment",
              style: TextStyle(
                color: Colors.purple,
                fontWeight: FontWeight.bold,
              ),
            ),
            centerTitle: true,
          ),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset(
                    'assets/home screen/court.jpg',
                    height: 180,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      courtName,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: Colors.purple,
                      ),
                    ),
                    const Text('Welcome to JNL futsal', style: TextStyle(fontSize: 14)),
                    const SizedBox(height: 8),
                    Text(getFormattedBookingTime(), style: const TextStyle(fontSize: 13)),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text("Booking Status: Pending"),
                        Chip(
                          label: Text("Rs. ${paymentAmount.toStringAsFixed(0)}",
                              style: const TextStyle(color: Colors.white)),
                          backgroundColor: Colors.purple,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("Total Amount\n${(paymentAmount * 10).toStringAsFixed(0)}"),
                        Text("Deposit Amount\n${paymentAmount.toStringAsFixed(0)}"),
                        Text("Remaining Amount\n${(paymentAmount * 9).toStringAsFixed(0)}"),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("Booking\nQR system"),
                        Text("Capacity\n10"),
                        Text("Total hours\n1 hrs"),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: TextField(
                  controller: _remarksController,
                  decoration: const InputDecoration(
                    labelText: "Remarks:",
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: ElevatedButton(
                  onPressed: openQRPopup,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.purple,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: const Text(
                    "Confirm Booking",
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ),

        if (showQR)
          _buildModal(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(
                  'assets/home screen/qrcode.png',
                  width: 100,
                  height: 100,
                  fit: BoxFit.contain,
                ),
                const SizedBox(height: 8),
                const Text(
                  "Scan Qr for Deposit amount 100",
                  style: TextStyle(fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 20),
                const Text(
                  "Send your Screenshot here",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                // --- Updated image upload section ---
                GestureDetector(
                  onTap: _pickImage, // Call the image picker method
                  child: Container(
                    height: 120,
                    width: double.infinity,
                    margin: const EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey),
                    ),
                    child: _selectedImage != null
                        ? ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.file(
                        _selectedImage!,
                        fit: BoxFit.cover,
                      ),
                    )
                        : const Center(
                      child: Text(
                        "Click here to upload",
                        style: TextStyle(color: Colors.grey),
                      ),
                    ),
                  ),
                ),
                // --- End of updated image upload section ---
                const SizedBox(height: 16),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8.0),
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'Promo code',
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(horizontal: 12),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: _isLoading ? null : _bookFutsal,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.purple,
                    padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                    "Book",
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
          ),

        if (showConfirmation)
          _buildModal(
            child: const Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.check_circle, color: Colors.purple, size: 60),
                SizedBox(height: 8),
                Text("Check status in notification bar"),
                Text("It takes 2 minutes for conformation", style: TextStyle(fontSize: 12)),
                SizedBox(height: 16),
                Text("Summary:", style: TextStyle(fontWeight: FontWeight.bold)),
                SizedBox(height: 6),
                Text("Amount Deposited: 100"),
                Text("Payment Method: Bank Transfer"),
                Text("Transaction ID: ......"),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildModal({required Widget child}) {
    return GestureDetector(
      onTap: () => setState(() {
        showQR = false;
        showConfirmation = false;
      }),
      child: Container(
        color: Colors.black.withOpacity(0.4),
        child: Center(
          child: Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 24),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Stack(
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: child,
                  ),
                  Positioned(
                    right: 0,
                    top: 0,
                    child: IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () {
                        setState(() {
                          showQR = false;
                          showConfirmation = false;
                        });
                      },
                    ),
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}