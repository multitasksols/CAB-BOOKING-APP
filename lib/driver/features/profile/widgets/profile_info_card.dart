import 'package:flutter/material.dart';

class ProfileInfoCard extends StatefulWidget {
  final bool isEditing;
  final VoidCallback onEdit;

  final String fullName;
  final String phone;
  final String email;
  final String cnic;
  final String address;
  final String city;

  final Function({
    String? fullName,
    String? phone,
    String? email,
    String? address,
    String? city,
  })
  onChanged;

  const ProfileInfoCard({
    super.key,
    required this.isEditing,
    required this.onEdit,
    required this.fullName,
    required this.phone,
    required this.email,
    required this.cnic,
    required this.address,
    required this.city,
    required this.onChanged,
  });

  @override
  State<ProfileInfoCard> createState() => _ProfileInfoCardState();
}

class _ProfileInfoCardState extends State<ProfileInfoCard> {
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _emailController;
  late final TextEditingController _addressController;
  late final TextEditingController _cityController;

  @override
  void initState() {
    super.initState();

    _nameController = TextEditingController(text: widget.fullName);
    _phoneController = TextEditingController(text: widget.phone);
    _emailController = TextEditingController(text: widget.email);
    _addressController = TextEditingController(text: widget.address);
    _cityController = TextEditingController(text: widget.city);
  }

  @override
  void didUpdateWidget(covariant ProfileInfoCard oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (!widget.isEditing) {
      _nameController.text = widget.fullName;
      _phoneController.text = widget.phone;
      _emailController.text = widget.email;
      _addressController.text = widget.address;
      _cityController.text = widget.city;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _cityController.dispose();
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
                    "Personal Information",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                ),
                IconButton(
                  onPressed: () {
                    if (widget.isEditing) {
                      widget.onChanged(
                        fullName: _nameController.text.trim(),
                        phone: _phoneController.text.trim(),
                        email: _emailController.text.trim(),
                        address: _addressController.text.trim(),
                        city: _cityController.text.trim(),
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
              icon: Icons.person_outline,
              label: "Full Name",
              controller: _nameController,
              value: widget.fullName,
            ),

            _buildField(
              icon: Icons.phone_outlined,
              label: "Phone",
              controller: _phoneController,
              value: widget.phone,
            ),

            _buildField(
              icon: Icons.email_outlined,
              label: "Email",
              controller: _emailController,
              value: widget.email,
            ),

            _buildField(
              icon: Icons.badge_outlined,
              label: "CNIC",
              controller: TextEditingController(text: widget.cnic),
              value: widget.cnic,
              enabled: false,
            ),

            _buildField(
              icon: Icons.location_on_outlined,
              label: "Address",
              controller: _addressController,
              value: widget.address,
            ),

            _buildField(
              icon: Icons.location_city_outlined,
              label: "City",
              controller: _cityController,
              value: widget.city,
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
            child: Icon(icon, size: 20, color: const Color(0xFFFD8A37)),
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
                      const SizedBox(height: 3),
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
