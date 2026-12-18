import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cab_booking/driver/features/profile/providers/driver_profile_provider.dart';

import 'providers/driver_register_provider.dart';
import 'widgets/documents_step.dart';
import 'widgets/personal_step.dart';
import 'widgets/review_step.dart';
import 'widgets/vehicle_step.dart';

class DriverRegisterScreen extends ConsumerStatefulWidget {
  const DriverRegisterScreen({super.key});

  @override
  ConsumerState<DriverRegisterScreen> createState() =>
      _DriverRegisterScreenState();
}

class _DriverRegisterScreenState extends ConsumerState<DriverRegisterScreen> {
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    final profile = ref.read(driverProfileProvider).profile;
    int resumeStep = 0;
    if (profile.registered) {
      if (profile.fullName.isEmpty ||
          profile.phone.isEmpty ||
          profile.email.isEmpty ||
          profile.cnic.isEmpty) {
        resumeStep = 0;
      } else if (profile.vehicleType.isEmpty ||
          profile.vehicleBrand.isEmpty ||
          profile.vehicleModel.isEmpty) {
        resumeStep = 1;
      } else {
        resumeStep = 2;
      }
    }
    _pageController = PageController(initialPage: resumeStep);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(driverRegisterProvider.notifier).resumeFromProfile(profile);
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(driverRegisterProvider);

    ref.listen<DriverRegisterState>(driverRegisterProvider, (previous, next) {
      _pageController.animateToPage(
        next.currentStep,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    });

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "Become a Driver",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Column(
        children: [
          const SizedBox(height: 10),

          _StepIndicator(currentStep: state.currentStep),

          const SizedBox(height: 20),

          Expanded(
            child: PageView(
              controller: _pageController,
              physics: const NeverScrollableScrollPhysics(),
              children: const [
                PersonalStep(),
                VehicleStep(),
                DocumentsStep(),
                ReviewStep(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StepIndicator extends StatelessWidget {
  final int currentStep;

  const _StepIndicator({required this.currentStep});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: List.generate(4, (index) {
          final active = index <= currentStep;

          return Expanded(
            child: Container(
              margin: EdgeInsets.only(right: index == 3 ? 0 : 8),
              height: 6,
              decoration: BoxDecoration(
                color: active ? const Color(0xFFFD8A37) : Colors.grey.shade300,
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          );
        }),
      ),
    );
  }
}
