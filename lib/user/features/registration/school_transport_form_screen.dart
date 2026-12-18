import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';

import 'registration_service.dart';
import 'package:cab_booking/user/features/auth/auth_provider.dart';
import 'package:cab_booking/user/features/location/location_search_screen.dart';

/// School Transport enrollment form. Submits a registration record to the
/// Admin dashboard for approval — it does NOT create an immediate ride.
class SchoolTransportFormScreen extends ConsumerStatefulWidget {
  const SchoolTransportFormScreen({super.key});

  @override
  ConsumerState<SchoolTransportFormScreen> createState() =>
      _SchoolTransportFormScreenState();
}

class _SchoolTransportFormScreenState
    extends ConsumerState<SchoolTransportFormScreen> {
  final _formKey = GlobalKey<FormState>();

  final _studentNameController = TextEditingController();
  final _parentNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  String? _studentAge;
  final _schoolNameController = TextEditingController();
  final _pickupController = TextEditingController();
  final _dropoffController = TextEditingController();
  final _instructionsController = TextEditingController();

  String _restraintType = 'BOOSTER';
  bool _termPassRequested = false;
  bool _isSubmitting = false;

  static const List<String> _restraintOptions = [
    'NONE',
    'REAR',
    'FORWARD',
    'BOOSTER',
  ];

  @override
  void initState() {
    super.initState();
    // Pre-fill the email from the logged-in user profile
    final authState = ref.read(authProvider);
    if (authState.userEmail != null) {
      _emailController.text = authState.userEmail!;
    }
  }

  @override
  void dispose() {
    _studentNameController.dispose();
    _parentNameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _schoolNameController.dispose();
    _pickupController.dispose();
    _dropoffController.dispose();
    _instructionsController.dispose();
    super.dispose();
  }

  InputDecoration _decoration(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 15),
      prefixIcon: Icon(icon, color: Colors.black87, size: 20),
      filled: true,
      fillColor: Colors.grey.shade50,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade200, width: 1),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade200, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.black87, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.redAccent, width: 1),
      ),
    );
  }

  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: Colors.grey.shade800,
          letterSpacing: 0.8,
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    // Log whether the user is authenticated when submitting — an orphaned
    // (unauthenticated) registration may be why it doesn't show on the backend.
    final token = ref.read(authProvider).token;
    debugPrint(
      '🔐 [registration] auth token present: ${token != null && token.isNotEmpty}',
    );

    try {
      final service = ref.read(registrationServiceProvider);
      final result = await service.submitRegistration(
        type: 'SCHOOL_TRANSPORT',
        passengerName: _studentNameController.text.trim(),
        phone: _phoneController.text.trim(),
        email: _emailController.text.trim(),
        details: {
          'parentName': _parentNameController.text.trim(),
          'studentAge': _studentAge ?? '',
          'schoolName': _schoolNameController.text.trim(),
          'pickupAddress': _pickupController.text.trim(),
          'dropoffAddress': _dropoffController.text.trim(),
          'restraintType': _restraintType,
          'termPassRequested': _termPassRequested,
          'specialInstructions': _instructionsController.text.trim(),
        },
      );

      // Log the backend response for a successful School Transport registration.
      debugPrint('School Transport registration submitted successfully.');
      debugPrint('Backend response: $result');

      if (!mounted) return;

      // IMPORTANT: pop only the DIALOG here, using the dialog's own context
      // (captured below via the builder), and using the ROOT navigator
      // (showDialog defaults to useRootNavigator: true, so the dismiss
      // must target that same navigator). We deliberately do NOT also pop
      // the form screen inside this same synchronous callback — firing two
      // Navigator.pop() calls back-to-back (dialog + screen) in one event
      // handler is what was crashing the app, since the second pop fires
      // while the Navigator is still mid-transaction from the first one.
      //
      // Instead, we let `await showDialog(...)` below actually resolve
      // (which happens once the dialog is popped), and only THEN — as a
      // separate, later operation — pop the form screen itself. That gives
      // the Navigator a full turn to settle between the two pops.
      BuildContext? dialogContext;

      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        useRootNavigator: true,
        builder: (ctx) {
          dialogContext = ctx;
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            icon: const Icon(
              Icons.verified_user_rounded,
              size: 56,
              color: Color(0xFFFD8A37),
            ),
            title: const Text(
              "We're Verifying Your Details",
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
              textAlign: TextAlign.center,
            ),
            content: const Text(
              "We are verifying your details. After verification, we will send you a notification.",
              style: TextStyle(
                fontSize: 15,
                color: Colors.black87,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            actionsAlignment: MainAxisAlignment.center,
            actions: [
              ElevatedButton(
                onPressed: () {
                  final navigator = Navigator.of(ctx, rootNavigator: true);
                  if (navigator.canPop()) {
                    navigator.pop();
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFD8A37),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 28,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  "OK",
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          );
        },
      );

      // The dialog has now fully closed (the await above only resolves
      // once its route is popped). Only now — as a separate operation —
      // pop the form screen itself, returning to whatever screen launched
      // it (Home).
      if (!mounted) return;
      Navigator.of(context).pop();
    } on DioException catch (e) {
      if (!mounted) return;
      final data = e.response?.data;
      String message = 'Could not reach the server. Check your connection.';
      if (data is Map) {
        if (data['error'] != null) {
          message = data['error'].toString();
        } else if (data['message'] != null) {
          message = data['message'].toString();
        }
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.redAccent),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not reach the server. Check your connection.'),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: Colors.black87,
            size: 18,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "School Transport Enrollment",
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 18,
            letterSpacing: -0.5,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            physics: _isSubmitting
                ? const NeverScrollableScrollPhysics()
                : const BouncingScrollPhysics(),
            padding: const EdgeInsets.all(24.0),
            children: [
              _label("STUDENT NAME"),
              TextFormField(
                controller: _studentNameController,
                textCapitalization: TextCapitalization.words,
                decoration: _decoration("e.g. Timmy Smith", Icons.child_care),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 20),
              _label("PARENT NAME"),
              TextFormField(
                controller: _parentNameController,
                textCapitalization: TextCapitalization.words,
                decoration: _decoration(
                  "e.g. John Smith",
                  Icons.person_outline,
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 20),
              _label("PARENT PHONE"),
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: _decoration(
                  "e.g. +61400000000",
                  Icons.phone_android_outlined,
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Required';
                  if (v.trim().length < 7) return 'Enter a valid phone';
                  return null;
                },
              ),
              const SizedBox(height: 20),
              _label("PARENT EMAIL (AUTO-FETCHED)"),
              TextFormField(
                controller: _emailController,
                readOnly: true,
                style: TextStyle(color: Colors.grey.shade600),
                keyboardType: TextInputType.emailAddress,
                decoration: _decoration(
                  "e.g. parent@example.com",
                  Icons.email_outlined,
                ).copyWith(
                  fillColor: Colors.grey.shade200, // Make it look disabled
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Required';
                  if (!v.trim().contains('@')) return 'Enter a valid email';
                  return null;
                },
              ),
              const SizedBox(height: 20),
              _label("STUDENT AGE"),
              DropdownButtonFormField<String>(
                value: _studentAge,
                decoration: _decoration("Choose age", Icons.cake_outlined),
                items: List.generate(15, (index) => (index + 4).toString())
                    .map((age) => DropdownMenuItem(value: age, child: Text("$age Years")))
                    .toList(),
                onChanged: (v) => setState(() => _studentAge = v),
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 20),
              _label("SCHOOL NAME"),
              TextFormField(
                controller: _schoolNameController,
                textCapitalization: TextCapitalization.words,
                decoration: _decoration(
                  "e.g. Melbourne Primary School",
                  Icons.school_outlined,
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 20),
              _label("PICKUP ADDRESS"),
              TextFormField(
                controller: _pickupController,
                decoration: _decoration(
                  "e.g. 123 Home St, Suburb VIC",
                  Icons.trip_origin,
                ).copyWith(
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.map, color: Color(0xFFFD8A37)),
                    onPressed: () async {
                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const LocationSearchScreen(
                            isPickup: true,
                            serviceIndex: 0,
                            serviceName: 'SCHOOL_TRANSPORT',
                            serviceSubtitle: 'Pickup Location',
                            isSelectionOnly: true,
                          ),
                        ),
                      );
                      if (result != null && result is String) {
                        setState(() => _pickupController.text = result);
                      }
                    },
                  ),
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 20),
              _label("DROP-OFF ADDRESS"),
              TextFormField(
                controller: _dropoffController,
                decoration: _decoration(
                  "e.g. 456 School Rd, Suburb VIC",
                  Icons.flag_outlined,
                ).copyWith(
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.map, color: Color(0xFFFD8A37)),
                    onPressed: () async {
                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const LocationSearchScreen(
                            isPickup: false,
                            serviceIndex: 0,
                            serviceName: 'SCHOOL_TRANSPORT',
                            serviceSubtitle: 'Drop-off Location',
                            isSelectionOnly: true,
                          ),
                        ),
                      );
                      if (result != null && result is String) {
                        setState(() => _dropoffController.text = result);
                      }
                    },
                  ),
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 20),
              _label("CHILD RESTRAINT TYPE"),
              DropdownButtonFormField<String>(
                initialValue: _restraintType,
                decoration: _decoration("Select restraint", Icons.car_crash),
                items: _restraintOptions
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (v) => setState(() => _restraintType = v!),
              ),
              const SizedBox(height: 20),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: _termPassRequested,
                activeColor: const Color(0xFFFD8A37),
                title: const Text(
                  "Term pass requested",
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
                ),
                onChanged: (v) =>
                    setState(() => _termPassRequested = v ?? false),
              ),
              const SizedBox(height: 8),
              _label("SPECIAL INSTRUCTIONS"),
              TextFormField(
                controller: _instructionsController,
                maxLines: 3,
                decoration: _decoration(
                  "e.g. Please wait at the gate.",
                  Icons.notes_outlined,
                ),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFD8A37),
                    disabledBackgroundColor: const Color(
                      0xFFFD8A37,
                    ).withOpacity(0.6),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isSubmitting
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          "Submit Enrollment",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}
