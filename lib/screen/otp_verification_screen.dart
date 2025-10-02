import 'package:flutter/material.dart';
import 'reset_password_screen.dart';

class OTPVerificationScreen extends StatelessWidget {
  const OTPVerificationScreen({super.key});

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
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Text(
              "Verify with OTP to change password sent to 95******2",
              style: TextStyle(fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(
                6,
                    (index) => const SizedBox(
                  width: 40,
                  child: TextField(
                    maxLength: 1,
                    textAlign: TextAlign.center,
                    decoration: InputDecoration(counterText: ''),
                    keyboardType: TextInputType.number,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text("🔄 Auto fetching OTP..."),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(context, MaterialPageRoute(
                    builder: (context) => const ResetPasswordScreen(),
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
            const SizedBox(height: 10),
            const Text("Didn't receive it? Retry in 00:60"),
          ],
        ),
      ),
    );
  }
}
