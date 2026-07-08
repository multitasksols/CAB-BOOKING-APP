import 'package:flutter/material.dart';

class VehicleInfoCard extends StatefulWidget {
  final bool isEditing;
  final VoidCallback onEdit;

  final String type;
  final String brand;
  final String model;
  final String year;
  final String color;
  final String number;

  final void Function({
    String? vehicleType,
    String? vehicleBrand,
    String? vehicleModel,
    String? vehicleYear,
    String? vehicleColor,
    String? vehicleNumber,
  })
  onChanged;

  const VehicleInfoCard({
    super.key,
    required this.isEditing,
    required this.onEdit,
    required this.type,
    required this.brand,
    required this.model,
    required this.year,
    required this.color,
    required this.number,
    required this.onChanged,
  });

  @override
  State<VehicleInfoCard> createState() => _VehicleInfoCardState();
}

class _VehicleInfoCardState extends State<VehicleInfoCard> {
  late final TextEditingController _typeController;
  late final TextEditingController _brandController;
  late final TextEditingController _modelController;
  late final TextEditingController _yearController;
  late final TextEditingController _colorController;
  late final TextEditingController _numberController;

  @override
  void initState() {
    super.initState();

    _typeController = TextEditingController(text: widget.type);
    _brandController = TextEditingController(text: widget.brand);
    _modelController = TextEditingController(text: widget.model);
    _yearController = TextEditingController(text: widget.year);
    _colorController = TextEditingController(text: widget.color);
    _numberController = TextEditingController(text: widget.number);
  }

  @override
  void didUpdateWidget(covariant VehicleInfoCard oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (!widget.isEditing) {
      _typeController.text = widget.type;
      _brandController.text = widget.brand;
      _modelController.text = widget.model;
      _yearController.text = widget.year;
      _colorController.text = widget.color;
      _numberController.text = widget.number;
    }
  }

  @override
  void dispose() {
    _typeController.dispose();
    _brandController.dispose();
    _modelController.dispose();
    _yearController.dispose();
    _colorController.dispose();
    _numberController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    "Vehicle Information",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                IconButton(
                  onPressed: () {
                    if (widget.isEditing) {
                      widget.onChanged(
                        vehicleType: _typeController.text.trim(),
                        vehicleBrand: _brandController.text.trim(),
                        vehicleModel: _modelController.text.trim(),
                        vehicleYear: _yearController.text.trim(),
                        vehicleColor: _colorController.text.trim(),
                        vehicleNumber: _numberController.text.trim(),
                      );
                    }

                    widget.onEdit();
                  },
                  icon: Icon(
                    widget.isEditing ? Icons.check_circle : Icons.edit_outlined,
                    color: const Color(0xFFFD8A37),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 15),

            _buildField(
              icon: Icons.local_taxi,
              label: "Vehicle Type",
              controller: _typeController,
              value: widget.type,
            ),

            _buildField(
              icon: Icons.directions_car,
              label: "Brand",
              controller: _brandController,
              value: widget.brand,
            ),

            _buildField(
              icon: Icons.car_rental,
              label: "Model",
              controller: _modelController,
              value: widget.model,
            ),

            _buildField(
              icon: Icons.calendar_month,
              label: "Year",
              controller: _yearController,
              value: widget.year,
            ),

            _buildField(
              icon: Icons.palette_outlined,
              label: "Color",
              controller: _colorController,
              value: widget.color,
            ),

            _buildField(
              icon: Icons.confirmation_number,
              label: "Vehicle Number",
              controller: _numberController,
              value: widget.number,
              enabled: false,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildField({
    required IconData icon,
    required String label,
    required TextEditingController controller,
    required String value,
    bool enabled = true,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: const Color(0xFFFD8A37).withOpacity(.1),
            child: Icon(icon, color: const Color(0xFFFD8A37), size: 20),
          ),

          const SizedBox(width: 15),

          Expanded(
            child: widget.isEditing && enabled
                ? TextFormField(
                    controller: controller,
                    decoration: InputDecoration(
                      labelText: label,
                      isDense: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        value,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
