import 'package:flutter/material.dart';
import 'otp_verification_screen.dart';

enum RecoveryMethod { email, phone }

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  RecoveryMethod _selectedMethod = RecoveryMethod.email;
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8EAEA),
      appBar: AppBar(
        title: const Text("Forgot Password", style: TextStyle(color: Colors.purple)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.purple),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Choose a recovery method:",
                style: TextStyle(fontWeight: FontWeight.bold)),
            ListTile(
              title: const Text('Email'),
              leading: Radio(
                value: RecoveryMethod.email,
                groupValue: _selectedMethod,
                activeColor: Colors.purple,
                onChanged: (RecoveryMethod? value) {
                  setState(() {
                    _selectedMethod = value!;
                  });
                },
              ),
            ),
            ListTile(
              title: const Text('Phone'),
              leading: Radio(
                value: RecoveryMethod.phone,
                groupValue: _selectedMethod,
                activeColor: Colors.purple,
                onChanged: (RecoveryMethod? value) {
                  setState(() {
                    _selectedMethod = value!;
                  });
                },
              ),
            ),
            const SizedBox(height: 16),
            if (_selectedMethod == RecoveryMethod.email)
              _inputField(Icons.email_outlined, "Email id", _emailController),
            if (_selectedMethod == RecoveryMethod.phone)
              _inputField(Icons.phone, "Phone Number", _phoneController),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(context, MaterialPageRoute(
                    builder: (context) => const OTPVerificationScreen(),
                  ));
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purple,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text("Submit", style: TextStyle(color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _inputField(IconData icon, String hint, TextEditingController controller) {
    return TextField(
      controller: controller,
      keyboardType: icon == Icons.phone ? TextInputType.phone : TextInputType.emailAddress,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, color: Colors.purple),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: Colors.purple),
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}
