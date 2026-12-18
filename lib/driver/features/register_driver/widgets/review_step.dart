import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/driver_register_provider.dart';
import 'next_button.dart';
import 'section_title.dart';

class ReviewStep extends ConsumerWidget {
  const ReviewStep({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(driverRegisterProvider);
    final notifier = ref.read(driverRegisterProvider.notifier);

    final model = state.model;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionTitle(
            title: "Review & Submit",
            subtitle: "Verify your information before submitting.",
          ),

          const SizedBox(height: 25),

          _sectionTitle("Personal Information"),

          _tile("Full Name", model.fullName),
          _tile("Email", model.email),
          _tile("Phone", model.phone),
          _tile("CNIC", model.cnic),
          _tile("Date of Birth", model.dateOfBirth),
          _tile("Address", model.address),
          _tile("City", model.city),

          const SizedBox(height: 25),

          _sectionTitle("Vehicle Information"),

          _tile("Vehicle Type", model.vehicleType),
          _tile("Brand", model.vehicleBrand),
          _tile("Model", model.vehicleModel),
          _tile("Year", model.vehicleYear),
          _tile("Color", model.vehicleColor),
          _tile("Number Plate", model.vehicleNumber),

          const SizedBox(height: 25),

          _sectionTitle("Uploaded Documents"),

          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _imagePreview("Profile", state.profileImage),
              _imagePreview("License", state.licenseImage),
              _imagePreview("CNIC Front", state.cnicFrontImage),
              _imagePreview("CNIC Back", state.cnicBackImage),
              _imagePreview("Registration", state.vehicleRegistrationImage),
            ],
          ),

          const SizedBox(height: 30),

          CheckboxListTile(
            value: true,
            onChanged: (_) {},
            activeColor: const Color(0xFFFD8A37),
            contentPadding: EdgeInsets.zero,
            title: const Text("I confirm that all information is correct."),
          ),

          const SizedBox(height: 20),

          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: notifier.previousStep,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(55),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text("Back"),
                ),
              ),

              const SizedBox(width: 15),

              Expanded(
                child: NextButton(
                  text: "Submit",
                  loading: state.isLoading,
                  onPressed: () async {
                    final success = await notifier.submitRegistration();
                    if (context.mounted) {
                      if (success) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("Registration submitted successfully!"),
                            backgroundColor: Colors.green,
                          ),
                        );
                        if (Navigator.of(context).canPop()) {
                          Navigator.of(context).pop();
                        }
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("Failed to submit registration. Please try again."),
                            backgroundColor: Colors.redAccent,
                          ),
                        );
                      }
                    }
                  },
                ),
              ),
            ],
          ),

          const SizedBox(height: 25),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _tile(String title, String value) {
    return Card(
      elevation: 0,
      color: Colors.grey.shade100,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: ListTile(
        dense: true,
        title: Text(title),
        subtitle: Text(value.isEmpty ? "-" : value),
      ),
    );
  }

  Widget _imagePreview(String title, dynamic image) {
    return SizedBox(
      width: 100,
      child: Column(
        children: [
          Container(
            height: 90,
            width: 90,
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(14),
              image: image != null
                  ? DecorationImage(image: FileImage(image), fit: BoxFit.cover)
                  : null,
            ),
            child: image == null
                ? const Icon(Icons.image, color: Colors.grey)
                : null,
          ),
          const SizedBox(height: 8),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12),
          ),
        ],
      ),
    );
  }
}
