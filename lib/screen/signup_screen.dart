import 'package:flutter/material.dart';
import '../services/firebase_service.dart';
import '../services/user_session.dart';
import '../services/api_service.dart';

class FutsalSignupScreen extends StatefulWidget {
  const FutsalSignupScreen({super.key});

  @override
  State<FutsalSignupScreen> createState() => _FutsalSignupScreenState();
}

class _FutsalSignupScreenState extends State<FutsalSignupScreen> {
  final _formKey = GlobalKey<FormState>();

  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _locationController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _isLoading = false;
  bool _obscureNewPassword = true;
  bool _obscureConfirmPassword = true;

  Future<void> _signUp() async {
    if (!_formKey.currentState!.validate()) return;

    if (_passwordController.text != _confirmPasswordController.text) {
      _snack('Passwords do not match', true);
      return;
    }

    setState(() => _isLoading = true);

    try {
      final phone = _phoneController.text.replaceAll(RegExp(r'[^0-9]'), '');
      print('🔄 Starting registration for: ${_usernameController.text.trim()}');
      print('📞 Phone: $phone');
      print('📧 Email: ${_emailController.text.trim()}');
      
      final resp = await ApiService.register(
        username: _usernameController.text.trim(),
        email: _emailController.text.trim(),
        phone: phone,
        location: _locationController.text.trim(),
        password: _passwordController.text,
      );
      
      print('✅ Registration successful: $resp');
      
      final message = resp['message'] ?? 'Registration successful';
      final userId = resp['userId'] ?? 1;
      UserSession.setUser(userId: userId, phone: phone, email: _emailController.text.trim(), name: _usernameController.text.trim());
      if (FirebaseService.isInitialized) {
        await FirebaseService.sendTokenToBackend(userId: UserSession.currentUserId, userPhone: UserSession.currentUserPhone, userEmail: UserSession.currentUserEmail ?? '');
      }
      _snack(message, false);
      if (!mounted) return;
  // Previously navigated to verification screen; now return to login after success
  Navigator.pop(context); // go back to login
    } catch (e) {
      print('❌ Registration error: $e');
      var msg = e.toString();
      if (msg.startsWith('Exception: ')) msg = msg.substring(11);
      if (msg.contains('TimeoutException')) {
        msg = 'Connection timeout. Please check your internet connection and try again.';
      } else if (msg.contains('SocketException')) {
        msg = 'Cannot connect to server. Please try again later.';
      }
      _snack(msg, true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _snack(String text, bool error) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(text),
        backgroundColor: error ? Colors.red : Colors.green,
      ),
    );
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _locationController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Widget _buildTextField(
    IconData icon,
    String hint,
    TextEditingController controller,
    String? Function(String?) validator,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFF9FAFB),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: const Color(0xFFE5E7EB),
            width: 1,
          ),
        ),
        child: TextFormField(
          controller: controller,
          validator: validator,
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 14,
            color: Color(0xFF111827),
            fontWeight: FontWeight.w500,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(
              fontFamily: 'Poppins',
              color: Color(0xFF9CA3AF),
              fontSize: 14,
              fontWeight: FontWeight.w400,
            ),
            prefixIcon: Icon(
              icon,
              color: const Color(0xFF7C3AED),
              size: 20,
            ),
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPasswordField(
    IconData icon,
    String hint,
    TextEditingController controller,
    bool obscure,
    VoidCallback toggleVisibility,
    String? Function(String?) validator,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFF9FAFB),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: const Color(0xFFE5E7EB),
            width: 1,
          ),
        ),
        child: TextFormField(
          controller: controller,
          obscureText: obscure,
          validator: validator,
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 14,
            color: Color(0xFF111827),
            fontWeight: FontWeight.w500,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(
              fontFamily: 'Poppins',
              color: Color(0xFF9CA3AF),
              fontSize: 14,
              fontWeight: FontWeight.w400,
            ),
            prefixIcon: Icon(
              icon,
              color: const Color(0xFF7C3AED),
              size: 20,
            ),
            suffixIcon: IconButton(
              icon: Icon(
                obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                color: const Color(0xFF9CA3AF),
                size: 20,
              ),
              onPressed: toggleVisibility,
            ),
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Back button
                Container(
                  height: 40,
                  width: 40,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3F4F6),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(
                      Icons.arrow_back_ios_new,
                      color: Color(0xFF374151),
                      size: 18,
                    ),
                  ),
                ),
                
                const SizedBox(height: 32),
                
                // Logo
                Center(
                  child: Container(
                    height: 100,
                    width: 100,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      color: const Color.fromARGB(0, 248, 250, 252),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Image.asset(
                        'assets/branding/logos.png',
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return const Icon(
                            Icons.sports_soccer,
                            color: Color(0xFFEC4899),
                            size: 70,
                          );
                        },
                      ),
                    ),
                  ),
                ),
                
                const SizedBox(height: 52),
                
                // Welcome text
                const Text(
                  'Create Account',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF111827),
                    letterSpacing: -0.5,
                  ),
                ),
                
                const SizedBox(height: 8),
                
                const Text(
                  'Join us and start booking your favorite courts',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 16,
                    color: Color(0xFF6B7280),
                    fontWeight: FontWeight.w400,
                  ),
                ),
                
                const SizedBox(height: 32),
                
                // Form
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      _buildTextField(
                        Icons.person_outline,
                        'Username',
                        _usernameController,
                        (val) => val == null || val.isEmpty ? 'Username is required' : null,
                      ),
                      
                      _buildTextField(
                        Icons.email_outlined,
                        'Email address',
                        _emailController,
                        (val) => val == null || !val.contains('@') ? 'Enter a valid email' : null,
                      ),
                      
                      _buildTextField(
                        Icons.phone_outlined,
                        'Phone number',
                        _phoneController,
                        (val) => val == null || val.isEmpty ? 'Phone number is required' : null,
                      ),
                      
                      _buildTextField(
                        Icons.location_on_outlined,
                        'Location',
                        _locationController,
                        (val) => val == null || val.isEmpty ? 'Location is required' : null,
                      ),
                      
                      _buildPasswordField(
                        Icons.lock_outline,
                        'Password',
                        _passwordController,
                        _obscureNewPassword,
                        () => setState(() => _obscureNewPassword = !_obscureNewPassword),
                        (val) => val == null || val.length < 6 ? 'Password must be at least 6 characters' : null,
                      ),
                      
                      _buildPasswordField(
                        Icons.lock_outline,
                        'Confirm Password',
                        _confirmPasswordController,
                        _obscureConfirmPassword,
                        () => setState(() => _obscureConfirmPassword = !_obscureConfirmPassword),
                        (val) => val == null || val.isEmpty ? 'Please confirm your password' : null,
                      ),
                      
                      const SizedBox(height: 24),
                      
                      // Sign Up button
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _signUp,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFEC4899),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shadowColor: Colors.transparent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            disabledBackgroundColor: const Color(0xFFD1D5DB),
                          ),
                          child: _isLoading
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Text(
                                  'Create Account',
                                  style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                        ),
                      ),
                      
                      const SizedBox(height: 24),
                      
                      // Sign in link
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text(
                            'Already have an account? ',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              color: Color(0xFF6B7280),
                              fontSize: 14,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                          GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: const Text(
                              'Sign In',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                color: Color(0xFF7C3AED),
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}