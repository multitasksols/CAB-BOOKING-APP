import 'package:flutter/material.dart';

class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Terms & Conditions"),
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
          // terms before shipping.
          "Last updated: 2026\n\n"
          "By using this application, you agree to the following terms and "
          "conditions.\n\n"
          "1. Acceptance of Terms\n"
          "By creating an account and booking rides through this app, you agree "
          "to be bound by these terms.\n\n"
          "2. Eligibility\n"
          "You must be at least 18 years old, or the legal age of majority in "
          "your jurisdiction, to use this service.\n\n"
          "3. Booking & Fares\n"
          "Estimated fares are calculated based on distance and time and may "
          "vary from the final fare due to traffic, route changes, or waiting "
          "time. Payment is due upon completion of the ride.\n\n"
          "4. Cancellations\n"
          "You may cancel a booking before a driver arrives. Repeated "
          "cancellations after driver assignment may result in a cancellation "
          "fee or account review.\n\n"
          "5. Conduct\n"
          "Users and drivers are expected to treat each other with respect. "
          "Abusive behavior, fraud, or violation of local laws may result in "
          "account suspension.\n\n"
          "6. Limitation of Liability\n"
          "We act as an intermediary connecting riders and drivers and are not "
          "liable for the conduct of independent drivers, except as required "
          "by applicable law.\n\n"
          "7. Changes to These Terms\n"
          "We may update these terms from time to time. Continued use of the "
          "app after changes constitutes acceptance of the revised terms.\n\n"
          "8. Contact Us\n"
          "For questions about these terms, please contact our support team.",
          style: TextStyle(fontSize: 14, height: 1.6, color: Colors.black87),
        ),
      ),
    );
  }
}
