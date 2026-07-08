import 'dart:io';

import 'package:flutter/material.dart';

class ProfileAvatar extends StatelessWidget {
  final String? image;
  final VoidCallback? onEdit;

  const ProfileAvatar({super.key, this.image, this.onEdit});

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          padding: const EdgeInsets.all(5),
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: Color(0xFFFD8A37),
          ),
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
            ),
            child: CircleAvatar(
              radius: 55,
              backgroundColor: const Color(0xFFF3F3F3),
              backgroundImage: _getImageProvider(),
              child: image == null || image!.isEmpty
                  ? const Icon(Icons.person, size: 60, color: Color(0xFFFD8A37))
                  : null,
            ),
          ),
        ),

        Positioned(
          right: 0,
          bottom: 0,
          child: Material(
            color: const Color(0xFFFD8A37),
            shape: const CircleBorder(),
            elevation: 4,
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onEdit,
              child: const Padding(
                padding: EdgeInsets.all(8),
                child: Icon(Icons.camera_alt, color: Colors.white, size: 18),
              ),
            ),
          ),
        ),
      ],
    );
  }

  ImageProvider? _getImageProvider() {
    if (image == null || image!.isEmpty) {
      return null;
    }

    if (image!.startsWith('http')) {
      return NetworkImage(image!);
    }

    return FileImage(File(image!));
  }
}
