import 'package:flutter/material.dart';

class EditableProfileTile extends StatelessWidget {
  final IconData icon;
  final TextEditingController controller;
  final bool isEditing;
  final VoidCallback onEdit;

  const EditableProfileTile({
    super.key,
    required this.icon,
    required this.controller,
    required this.isEditing,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        // Reduced padding to decrease overall tile height
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            Icon(icon, color: const Color(0xFFFD8A37), size: 24),

            const SizedBox(width: 16),

            Expanded(
              child: isEditing
                  ? SizedBox(
                      height: 34,
                      child: TextField(
                        controller: controller,
                        autofocus: true,
                        maxLines: 1,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(vertical: 6),
                        ),
                      ),
                    )
                  : SizedBox(
                      height: 34,
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          controller.text,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
            ),

            IconButton(
              onPressed: onEdit,
              constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
              padding: EdgeInsets.zero,
              icon: Icon(
                isEditing ? Icons.check_circle : Icons.edit_outlined,
                color: const Color(0xFFFD8A37),
                size: 22,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
