import 'package:flutter/material.dart';

class DocumentsStatusCard extends StatelessWidget {
  final bool licenseVerified;
  final bool cnicVerified;
  final bool vehicleVerified;

  const DocumentsStatusCard({
    super.key,
    required this.licenseVerified,
    required this.cnicVerified,
    required this.vehicleVerified,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Verification Status",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),

            const SizedBox(height: 18),

            _statusTile("Driving License", licenseVerified),

            _statusTile("CNIC", cnicVerified),

            _statusTile("Vehicle Registration", vehicleVerified),
          ],
        ),
      ),
    );
  }

  Widget _statusTile(String title, bool verified) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        verified ? Icons.verified : Icons.pending_actions,
        color: verified ? Colors.green : Colors.orange,
      ),
      title: Text(title),
      trailing: Text(
        verified ? "Verified" : "Pending",
        style: TextStyle(
          color: verified ? Colors.green : Colors.orange,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
