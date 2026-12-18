import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import 'profile_provider.dart';
import 'widgets/editable_profile_tile.dart';
import 'widgets/logout_button.dart';
import 'widgets/profile_avatar.dart';
import 'package:cab_booking/user/features/auth/auth_provider.dart';
import 'package:cab_booking/app.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _emailController;
  late TextEditingController _cityController;
  late TextEditingController _passwordController;

  final ImagePicker _picker = ImagePicker();
  String? _selectedLocalImagePath;

  String? _editingField;
  bool _hasChanges = false;

  @override
  void initState() {
    super.initState();
    final profile = ref.read(profileProvider).profile;
    _nameController = TextEditingController(text: profile.name);
    _phoneController = TextEditingController(text: profile.phone);
    _emailController = TextEditingController(text: profile.email);
    _cityController = TextEditingController(text: profile.city);
    _passwordController = TextEditingController();

    // Fetch the real profile from the backend and sync the controllers
    // once the data arrives (only if the user isn't mid-edit).
    ref.read(profileProvider.notifier).fetchProfile().then((_) {
      if (!mounted || _editingField != null) return;
      final p = ref.read(profileProvider).profile;
      _nameController.text = p.name;
      _phoneController.text = p.phone;
      _emailController.text = p.email;
      _cityController.text = p.city;
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _cityController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );
      if (image != null) {
        setState(() {
          _selectedLocalImagePath = image.path;
          _hasChanges = true;
        });
      }
    } catch (e) {
      debugPrint("⚠️ Failed to pick image: $e");
    }
  }

  void _edit(String field) {
    setState(() {
      if (_editingField == field) {
        _editingField = null;
      } else {
        _editingField = field;
        _hasChanges = true;
      }
    });
  }

  Future<void> _save() async {
    final notifier = ref.read(profileProvider.notifier);
    
    final success = await notifier.saveProfileOnServer(
      newFullName: _nameController.text.trim(),
      newPassword: _passwordController.text.isNotEmpty ? _passwordController.text : null,
      localImagePath: _selectedLocalImagePath,
    );

    if (mounted) {
      if (success) {
        setState(() {
          _editingField = null;
          _hasChanges = false;
          _selectedLocalImagePath = null;
          _passwordController.clear();
        });

        // Trigger a fresh fetch from the server to guarantee UI alignment
        ref.read(profileProvider.notifier).fetchProfile();

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Profile updated on server successfully!"),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
      } else {
        final error = ref.read(profileProvider).error;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error ?? "Failed to save profile changes."),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _handleLogout() async {
    await ref.read(authProvider.notifier).logout();

    if (!mounted) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text("Logged out successfully.")));

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const MainGate()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final profileState = ref.watch(profileProvider);
    final profile = profileState.profile;

    return Scaffold(
      backgroundColor: const Color(0xffF5F6FA),
      appBar: AppBar(
        backgroundColor: const Color(0xffF5F6FA),
        surfaceTintColor: const Color(0xffF5F6FA),
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Colors.black,
            size: 22,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Profile",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          children: [
            const SizedBox(height: 12),
            if (profileState.isLoading)
              const Padding(
                padding: EdgeInsets.only(bottom: 12),
                child: LinearProgressIndicator(
                  color: Color(0xFFFD8A37),
                  backgroundColor: Color(0x22FD8A37),
                ),
              ),
            if (profileState.error != null)
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.red.shade200),
                ),
                child: Row(
                  children: [
                    Icon(Icons.error_outline, color: Colors.red.shade700),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        profileState.error!,
                        style: TextStyle(color: Colors.red.shade700),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.refresh),
                      onPressed: () =>
                          ref.read(profileProvider.notifier).fetchProfile(),
                    ),
                  ],
                ),
              ),
            // Profile card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFFFD8A37), Color(0xFFF6A45B)],
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFFD8A37).withOpacity(0.25),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                children: [
                  ProfileAvatar(
                    image: _selectedLocalImagePath ?? profile.image,
                    onEdit: _pickImage,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    profile.name.isNotEmpty ? profile.name : "Guest",
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      profile.email.isNotEmpty
                          ? profile.email
                          : "No email added",
                      style: const TextStyle(fontSize: 13, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            // Account details card
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                children: [
                  EditableProfileTile(
                    icon: Icons.person_outline,
                    controller: _nameController,
                    isEditing: _editingField == "name",
                    onEdit: () => _edit("name"),
                  ),
                  const Divider(height: 1, indent: 56, endIndent: 16),
                  EditableProfileTile(
                    icon: Icons.phone_outlined,
                    controller: _phoneController,
                    isEditing: _editingField == "phone",
                    onEdit: () => _edit("phone"),
                  ),
                  const Divider(height: 1, indent: 56, endIndent: 16),
                  EditableProfileTile(
                    icon: Icons.email_outlined,
                    controller: _emailController,
                    isEditing: _editingField == "email",
                    onEdit: () => _edit("email"),
                  ),
                  const Divider(height: 1, indent: 56, endIndent: 16),
                  EditableProfileTile(
                    icon: Icons.location_city_outlined,
                    controller: _cityController,
                    isEditing: _editingField == "city",
                    onEdit: () => _edit("city"),
                  ),
                  const Divider(height: 1, indent: 56, endIndent: 16),
                  Padding(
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
                          child: const Icon(Icons.lock_outline_rounded, color: Color(0xFFFD8A37), size: 20),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _editingField == "password"
                              ? SizedBox(
                                  height: 36,
                                  child: TextField(
                                    controller: _passwordController,
                                    autofocus: true,
                                    maxLines: 1,
                                    obscureText: true,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                    ),
                                    decoration: const InputDecoration(
                                      border: InputBorder.none,
                                      isDense: true,
                                      hintText: "Enter new password",
                                      contentPadding: EdgeInsets.symmetric(vertical: 6),
                                    ),
                                  ),
                                )
                              : const SizedBox(
                                  height: 36,
                                  child: Align(
                                    alignment: Alignment.centerLeft,
                                    child: Text(
                                      "••••••••",
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ),
                        ),
                        IconButton(
                          onPressed: () => _edit("password"),
                          constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                          padding: EdgeInsets.zero,
                          icon: Icon(
                            _editingField == "password" ? Icons.check_circle : Icons.edit_outlined,
                            color: const Color(0xFFFD8A37),
                            size: 22,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (_hasChanges) ...[
              const SizedBox(height: 24),
              SizedBox(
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
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 24),
            LogoutButton(onTap: _handleLogout),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}
