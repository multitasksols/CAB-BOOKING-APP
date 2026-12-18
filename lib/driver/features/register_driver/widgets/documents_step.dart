import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/driver_register_provider.dart';
import 'next_button.dart';
import 'section_title.dart';
import 'upload_image_card.dart';

class DocumentsStep extends ConsumerWidget {
  const DocumentsStep({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(driverRegisterProvider);
    final notifier = ref.read(driverRegisterProvider.notifier);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionTitle(
            title: "Upload Documents",
            subtitle: "Upload clear photos of the following documents.",
          ),

          const SizedBox(height: 25),

          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 0.82,
            children: [
              UploadImageCard(
                title: "Profile Photo",
                image: state.profileImage,
                onTap: () async {
                  // TODO
                  // notifier.setProfileImage(file);
                },
              ),

              UploadImageCard(
                title: "Driving License",
                image: state.licenseImage,
                onTap: () async {
                  // notifier.setLicenseImage(file);
                },
              ),

              UploadImageCard(
                title: "CNIC Front",
                image: state.cnicFrontImage,
                onTap: () async {
                  // notifier.setCnicFront(file);
                },
              ),

              UploadImageCard(
                title: "CNIC Back",
                image: state.cnicBackImage,
                onTap: () async {
                  // notifier.setCnicBack(file);
                },
              ),

              UploadImageCard(
                title: "Vehicle Registration",
                image: state.vehicleRegistrationImage,
                onTap: () async {
                  // notifier.setVehicleRegistration(file);
                },
              ),

              Container(
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Center(
                  child: Text(
                    "More documents\n(if required)",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.grey,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 30),

          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFFD8A37).withOpacity(.08),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline, color: Color(0xFFFD8A37)),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    "Make sure every document is clearly visible. "
                    "Blurred or cropped images may delay your approval.",
                    style: TextStyle(fontSize: 13),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 35),

          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: notifier.previousStep,
                  icon: const Icon(Icons.arrow_back_ios_new_rounded),
                  label: const Text("Back"),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(55),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 15),

              Expanded(
                child: NextButton(text: "Review", onPressed: notifier.nextStep),
              ),
            ],
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
