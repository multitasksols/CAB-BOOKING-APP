import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/driver_register_provider.dart';
import 'next_button.dart';
import 'section_title.dart';

class VehicleStep extends ConsumerWidget {
  const VehicleStep({super.key});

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
            title: "Vehicle Information",
            subtitle: "Enter your vehicle details",
          ),

          const SizedBox(height: 30),

          DropdownButtonFormField<String>(
            initialValue: state.model.vehicleType.isEmpty
                ? null
                : state.model.vehicleType,
            decoration: _decoration("Vehicle Type", Icons.local_taxi_outlined),
            items: const [
              DropdownMenuItem(value: "Car", child: Text("Car")),
              DropdownMenuItem(value: "Bike", child: Text("Bike")),
              DropdownMenuItem(value: "Rickshaw", child: Text("Rickshaw")),
              DropdownMenuItem(value: "Van", child: Text("Van")),
            ],
            onChanged: (value) {
              if (value != null) {
                notifier.updateVehicleType(value);
              }
            },
          ),

          const SizedBox(height: 16),

          _field(
            initialValue: state.model.vehicleBrand,
            label: "Vehicle Brand",
            icon: Icons.directions_car_outlined,
            onChanged: notifier.updateVehicleBrand,
          ),

          const SizedBox(height: 16),

          _field(
            initialValue: state.model.vehicleModel,
            label: "Vehicle Model",
            icon: Icons.car_rental_outlined,
            onChanged: notifier.updateVehicleModel,
          ),

          const SizedBox(height: 16),

          _field(
            initialValue: state.model.vehicleYear,
            label: "Vehicle Year",
            keyboardType: TextInputType.number,
            icon: Icons.calendar_today_outlined,
            onChanged: notifier.updateVehicleYear,
          ),

          const SizedBox(height: 16),

          _field(
            initialValue: state.model.vehicleColor,
            label: "Vehicle Color",
            icon: Icons.palette_outlined,
            onChanged: notifier.updateVehicleColor,
          ),

          const SizedBox(height: 16),

          _field(
            initialValue: state.model.vehicleNumber,
            label: "Number Plate",
            icon: Icons.confirmation_number_outlined,
            onChanged: notifier.updateVehicleNumber,
          ),

          const SizedBox(height: 35),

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
                child: NextButton(text: "Next", onPressed: notifier.nextStep),
              ),
            ],
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _field({
    required String label,
    required IconData icon,
    String initialValue = '',
    TextInputType keyboardType = TextInputType.text,
    ValueChanged<String>? onChanged,
  }) {
    return TextFormField(
      initialValue: initialValue,
      keyboardType: keyboardType,
      onChanged: onChanged,
      decoration: _decoration(label, icon),
    );
  }

  InputDecoration _decoration(String label, IconData icon) {
    return InputDecoration(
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
    );
  }
}
