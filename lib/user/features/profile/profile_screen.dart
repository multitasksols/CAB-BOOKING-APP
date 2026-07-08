import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'profile_provider.dart';
import 'widgets/editable_profile_tile.dart';
import 'widgets/logout_button.dart';
import 'widgets/profile_avatar.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _emailController;
  late final TextEditingController _cityController;

  String? _editingField;
  bool _hasChanges = false;

  @override
  void initState() {
    super.initState();

    final profile = ref.read(profileProvider);

    _nameController = TextEditingController(text: profile.name);
    _phoneController = TextEditingController(text: profile.phone);
    _emailController = TextEditingController(text: profile.email);
    _cityController = TextEditingController(text: profile.city);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  void _edit(String field) {
    setState(() {
      _editingField = field;
      _hasChanges = true;
    });
  }

  void _save() {
    final notifier = ref.read(profileProvider.notifier);

    notifier.updateName(_nameController.text.trim());
    notifier.updatePhone(_phoneController.text.trim());
    notifier.updateEmail(_emailController.text.trim());
    notifier.updateCity(_cityController.text.trim());

    setState(() {
      _editingField = null;
      _hasChanges = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Profile updated successfully")),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileProvider);

    return Scaffold(
      backgroundColor: const Color(0xffF5F6FA),

      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Colors.black,
            size: 22,
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: const Text(
          "Profile",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
      ),

      body: SingleChildScrollView(
        child: Container(
          decoration: BoxDecoration(color: Colors.white),

          child: Column(
            children: [
              // const SizedBox(height: 20),
              Container(
                child: Column(
                  children: [
                    ProfileAvatar(image: profile.image, onEdit: () {}),

                    const SizedBox(height: 18),

                    Text(
                      profile.name,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              Container(
                margin: const EdgeInsets.fromLTRB(10, 0, 10, 0),
                padding: const EdgeInsets.fromLTRB(1, 1, 1, 1),
                decoration: BoxDecoration(
                  color: const Color.fromARGB(255, 242, 239, 239),
                  borderRadius: BorderRadius.circular(18),
                ),
                // margin: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    EditableProfileTile(
                      icon: Icons.person_outline,
                      controller: _nameController,
                      isEditing: _editingField == "name",
                      onEdit: () => _edit("name"),
                    ),

                    EditableProfileTile(
                      icon: Icons.phone_outlined,
                      controller: _phoneController,
                      isEditing: _editingField == "phone",
                      onEdit: () => _edit("phone"),
                    ),

                    EditableProfileTile(
                      icon: Icons.email_outlined,
                      controller: _emailController,
                      isEditing: _editingField == "email",
                      onEdit: () => _edit("email"),
                    ),

                    EditableProfileTile(
                      icon: Icons.location_city_outlined,
                      controller: _cityController,
                      isEditing: _editingField == "city",
                      onEdit: () => _edit("city"),
                    ),
                  ],
                ),
              ),

              if (_hasChanges) ...[
                const SizedBox(height: 24),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFFFD8A37),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      onPressed: _save,
                      child: const Text(
                        "Save Changes",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 24),
              LogoutButton(
                onTap: () {
                  ref.read(profileProvider.notifier).clearProfile();

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Logged out successfully.")),
                  );

                  // TODO:
                  // Navigate to Login Screen
                },
              ),

              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}
