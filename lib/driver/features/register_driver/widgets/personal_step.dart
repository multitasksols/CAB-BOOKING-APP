import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/driver_register_provider.dart';
import 'next_button.dart';
import 'section_title.dart';

class PersonalStep extends ConsumerWidget {
  const PersonalStep({super.key});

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
            title: "Personal Information",
            subtitle: "Please enter your personal details",
          ),

          const SizedBox(height: 25),

          /// Profile Image
          Center(
            child: Stack(
              children: [
                CircleAvatar(
                  radius: 55,
                  backgroundColor: Colors.grey.shade200,
                  backgroundImage: state.profileImage != null
                      ? FileImage(state.profileImage!)
                      : null,
                  child: state.profileImage == null
                      ? const Icon(
                          Icons.person,
                          size: 55,
                          color: Color(0xFFFD8A37),
                        )
                      : null,
                ),

                Positioned(
                  right: 0,
                  bottom: 0,
                  child: GestureDetector(
                    onTap: () {
                      // TODO Pick Profile Image
                    },
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                        color: Color(0xFFFD8A37),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.camera_alt,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 30),

          _buildField(
            label: "Full Name",
            icon: Icons.person_outline,
            initialValue: state.model.fullName,
            onChanged: notifier.updateFullName,
          ),

          const SizedBox(height: 16),

          _buildField(
            label: "Email",
            icon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
            initialValue: state.model.email,
            onChanged: notifier.updateEmail,
          ),

          const SizedBox(height: 16),

          _buildField(
            label: "Phone Number",
            icon: Icons.phone_outlined,
            keyboardType: TextInputType.phone,
            initialValue: state.model.phone,
            onChanged: notifier.updatePhone,
          ),

          const SizedBox(height: 16),

          _buildField(
            label: "CNIC",
            icon: Icons.badge_outlined,
            keyboardType: TextInputType.number,
            initialValue: state.model.cnic,
            onChanged: notifier.updateCnic,
          ),

          const SizedBox(height: 16),

          _buildField(
            label: "Date of Birth",
            icon: Icons.calendar_month_outlined,
            readOnly: true,
            initialValue: state.model.dateOfBirth,
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: DateTime(2000),
                firstDate: DateTime(1950),
                lastDate: DateTime.now(),
              );

              if (picked != null) {
                notifier.updateDob(
                  "${picked.day}/${picked.month}/${picked.year}",
                );
              }
            },
          ),

          const SizedBox(height: 16),

          _buildField(
            label: "Address",
            icon: Icons.home_outlined,
            initialValue: state.model.address,
            onChanged: notifier.updateAddress,
          ),

          const SizedBox(height: 16),

          _buildField(
            label: "City",
            icon: Icons.location_city_outlined,
            initialValue: state.model.city,
            onChanged: notifier.updateCity,
          ),

          const SizedBox(height: 30),

          NextButton(text: "Next", onPressed: notifier.nextStep),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildField({
    required String label,
    required IconData icon,
    String initialValue = '',
    TextInputType keyboardType = TextInputType.text,
    bool readOnly = false,
    ValueChanged<String>? onChanged,
    VoidCallback? onTap,
  }) {
    return TextFormField(
      initialValue: initialValue,
      keyboardType: keyboardType,
      readOnly: readOnly,
      onChanged: onChanged,
      onTap: onTap,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: const Color(0xFFFD8A37)),
        filled: true,
        fillColor: Colors.grey.shade100,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFFD8A37)),
        ),
      ),
    );
  }
}
