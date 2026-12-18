import 'package:flutter/material.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Privacy Policy"),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 22),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: const SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Text(
          // Placeholder legal copy — replace with your actual reviewed
          // privacy policy before shipping.
          "Last updated: 2026\n\n"
          "This Privacy Policy describes how we collect, use, and protect your "
          "information when you use our ride-booking application.\n\n"
          "1. Information We Collect\n"
          "We collect information you provide directly, such as your name, phone "
          "number, and email, as well as location data needed to match you with "
          "drivers and calculate fares.\n\n"
          "2. How We Use Your Information\n"
          "Your information is used to provide and improve our services, process "
          "bookings, communicate with you about your rides, and ensure the safety "
          "of all users.\n\n"
          "3. Location Data\n"
          "We collect precise location data while you use the app to show nearby "
          "drivers, calculate routes and fares, and enable live tracking during "
          "an active ride.\n\n"
          "4. Sharing of Information\n"
          "We share limited information (such as your name, phone number, and "
          "pickup location) with the driver assigned to your ride. We do not "
          "sell your personal data to third parties.\n\n"
          "5. Data Security\n"
          "We take reasonable measures to protect your information from "
          "unauthorized access, alteration, or disclosure.\n\n"
          "6. Your Choices\n"
          "You can update your profile information at any time from the app. "
          "Contact support to request deletion of your account and associated data.\n\n"
          "7. Contact Us\n"
          "If you have questions about this policy, please contact our support team.",
          style: TextStyle(fontSize: 14, height: 1.6, color: Colors.black87),
        ),
      ),
    );
  }
}
