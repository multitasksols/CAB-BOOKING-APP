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
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFFFD8A37).withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: const Color(0xFFFD8A37), size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: isEditing
                ? SizedBox(
                    height: 36,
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
                    height: 36,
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
    );
  }
}
