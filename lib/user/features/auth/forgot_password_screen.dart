import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'auth_provider.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  int _currentStep = 0; // 0 = Email, 1 = OTP, 2 = New Password
  
  final _emailController = TextEditingController();
  final _otpController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isLoading = false;
  String? _resetToken;

  @override
  void dispose() {
    _emailController.dispose();
    _otpController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.green),
    );
  }

  Future<void> _requestOtp() async {
    final email = _emailController.text.trim();
    if (email.isEmpty) {
      _showError("Please enter your email.");
      return;
    }

    setState(() => _isLoading = true);
    final success = await ref.read(authProvider.notifier).requestOtp(email);
    setState(() => _isLoading = false);

    if (success) {
      _showSuccess("OTP sent to your email.");
      setState(() => _currentStep = 1);
    } else {
      _showError("Failed to request OTP. Please try again.");
    }
  }

  Future<void> _verifyOtp() async {
    final email = _emailController.text.trim();
    final otp = _otpController.text.trim();
    if (otp.isEmpty) {
      _showError("Please enter the OTP.");
      return;
    }

    setState(() => _isLoading = true);
    final token = await ref.read(authProvider.notifier).verifyOtp(email, otp);
    setState(() => _isLoading = false);

    if (token != null) {
      _resetToken = token;
      setState(() => _currentStep = 2);
    } else {
      _showError("Invalid or expired OTP. Please try again.");
    }
  }

  Future<void> _resetPassword() async {
    final password = _passwordController.text.trim();
    if (password.length < 8) {
      _showError("Password must be at least 8 characters long.");
      return;
    }
    if (_resetToken == null) return;

    setState(() => _isLoading = true);
    final success = await ref.read(authProvider.notifier).resetPassword(_resetToken!, password);
    setState(() => _isLoading = false);

    if (success) {
      _showSuccess("Password reset successfully. You can now log in.");
      Navigator.pop(context);
    } else {
      _showError("Failed to reset password. Please try again.");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.black),
          onPressed: () {
            if (_currentStep > 0) {
              setState(() => _currentStep--);
            } else {
              Navigator.pop(context);
            }
          },
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 16),
              Text(
                _currentStep == 0
                    ? "Forgot Password"
                    : _currentStep == 1
                        ? "Enter OTP"
                        : "Reset Password",
                style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                _currentStep == 0
                    ? "Enter your email address to receive an OTP."
                    : _currentStep == 1
                        ? "Enter the OTP sent to ${_emailController.text}"
                        : "Enter your new password (min. 8 characters).",
                style: const TextStyle(fontSize: 14, color: Colors.grey),
              ),
              const SizedBox(height: 32),

              // Step 0: Email Input
              if (_currentStep == 0)
                TextField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    labelText: "Email Address",
                    filled: true,
                    fillColor: Colors.grey.shade100,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

              // Step 1: OTP Input
              if (_currentStep == 1)
                TextField(
                  controller: _otpController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: "OTP Code",
                    filled: true,
                    fillColor: Colors.grey.shade100,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

              // Step 2: New Password Input
              if (_currentStep == 2)
                TextField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: "New Password",
                    filled: true,
                    fillColor: Colors.grey.shade100,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

              const SizedBox(height: 32),

              ElevatedButton(
                onPressed: _isLoading
                    ? null
                    : () {
                        if (_currentStep == 0) {
                          _requestOtp();
                        } else if (_currentStep == 1) {
                          _verifyOtp();
                        } else if (_currentStep == 2) {
                          _resetPassword();
                        }
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                      )
                    : Text(
                        _currentStep == 0
                            ? "Request OTP"
                            : _currentStep == 1
                                ? "Verify OTP"
                                : "Reset Password",
                        style: const TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.bold),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
