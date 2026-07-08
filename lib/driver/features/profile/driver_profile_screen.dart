import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'providers/driver_profile_provider.dart';
import 'widgets/documents_status_card.dart';
import 'widgets/driver_profile_header.dart';
import 'widgets/edit_profile_button.dart';
import 'widgets/profile_info_card.dart';
import 'widgets/stats_card.dart';
import 'widgets/vehicle_info_card.dart';

class DriverProfileScreen extends ConsumerStatefulWidget {
  const DriverProfileScreen({super.key});

  @override
  ConsumerState<DriverProfileScreen> createState() =>
      _DriverProfileScreenState();
}

class _DriverProfileScreenState extends ConsumerState<DriverProfileScreen> {
  @override
  void initState() {
    super.initState();

    Future.microtask(() {
      ref.read(driverProfileProvider.notifier).loadProfile();
    });
  }

  /// Displays an interface sheet at the bottom to pick between Gallery and Camera options
  void _showImageSourcePicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              vertical: 20.0,
              horizontal: 10.0,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  "Update Profile Photo",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _imageSourceTile(
                      icon: Icons.camera_alt_rounded,
                      label: "Camera",
                      onTap: () {
                        Navigator.pop(context);
                        // TODO: Connect image_picker here
                        // ref.read(driverProfileProvider.notifier).uploadFromCamera();
                      },
                    ),
                    _imageSourceTile(
                      icon: Icons.photo_library_rounded,
                      label: "Gallery",
                      onTap: () {
                        Navigator.pop(context);
                        // TODO: Connect image_picker here
                        // ref.read(driverProfileProvider.notifier).uploadFromGallery();
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _imageSourceTile({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: 110,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Column(
          children: [
            Icon(icon, size: 32, color: const Color(0xFFFD8A37)),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(driverProfileProvider);
    final profile = state.profile;

    return Scaffold(
      backgroundColor: const Color(0xffF7F8FA),
      appBar: AppBar(
        elevation: 0,
        centerTitle: true,
        scrolledUnderElevation: 0,
        backgroundColor: const Color(0xFFFD8A37),
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: Colors.white,
            size: 22,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Driver Profile",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: state.isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFFFD8A37)),
            )
          : RefreshIndicator(
              color: const Color(0xFFFD8A37),
              onRefresh: () async {
                await ref.read(driverProfileProvider.notifier).refresh();
              },
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  /// DRIVER PROFILE HEADER WITH IMAGE ACTION MODAL TRIGGER
                  DriverProfileHeader(
                    name: profile.fullName,
                    imageUrl: profile.profileImage,
                    rating: profile.rating,
                    onImageTap: () => _showImageSourcePicker(context),
                  ),

                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        /// DRIVER STATS
                        Row(
                          children: [
                            StatsCard(
                              icon: Icons.route,
                              title: "Trips",
                              value: profile.totalTrips.toString(),
                            ),
                            const SizedBox(width: 15),
                            StatsCard(
                              icon: Icons.currency_rupee,
                              title: "Today",
                              value:
                                  "Rs ${profile.todayEarning.toStringAsFixed(0)}",
                            ),
                          ],
                        ),
                        const SizedBox(height: 15),
                        Row(
                          children: [
                            StatsCard(
                              icon: Icons.account_balance_wallet,
                              title: "Wallet",
                              value:
                                  "Rs ${profile.walletBalance.toStringAsFixed(0)}",
                            ),
                            const SizedBox(width: 15),
                            StatsCard(
                              icon: Icons.star,
                              title: "Rating",
                              value: profile.rating.toStringAsFixed(1),
                            ),
                          ],
                        ),
                        const SizedBox(height: 25),

                        /// PERSONAL INFO
                        ProfileInfoCard(
                          isEditing: state.isPersonalEditing,
                          onEdit: () async {
                            final notifier = ref.read(
                              driverProfileProvider.notifier,
                            );
                            if (state.isPersonalEditing) {
                              await notifier.savePersonal();
                            } else {
                              notifier.startPersonalEditing();
                            }
                          },
                          onChanged:
                              ({
                                String? fullName,
                                String? phone,
                                String? email,
                                String? address,
                                String? city,
                              }) {
                                ref
                                    .read(driverProfileProvider.notifier)
                                    .updatePersonalInfo(
                                      fullName: fullName,
                                      phone: phone,
                                      email: email,
                                      address: address,
                                      city: city,
                                    );
                              },
                          fullName: profile.fullName,
                          phone: profile.phone,
                          email: profile.email,
                          cnic: profile.cnic,
                          address: profile.address,
                          city: profile.city,
                        ),
                        const SizedBox(height: 20),

                        /// VEHICLE INFO
                        VehicleInfoCard(
                          isEditing: state.isVehicleEditing,
                          onEdit: () async {
                            final notifier = ref.read(
                              driverProfileProvider.notifier,
                            );
                            if (state.isVehicleEditing) {
                              await notifier.saveVehicle();
                            } else {
                              notifier.startVehicleEditing();
                            }
                          },
                          onChanged:
                              ({
                                String? vehicleType,
                                String? vehicleBrand,
                                String? vehicleModel,
                                String? vehicleYear,
                                String? vehicleColor,
                                String? vehicleNumber,
                              }) {
                                ref
                                    .read(driverProfileProvider.notifier)
                                    .updateVehicleInfo(
                                      vehicleType: vehicleType,
                                      vehicleBrand: vehicleBrand,
                                      vehicleModel: vehicleModel,
                                      vehicleYear: vehicleYear,
                                      vehicleColor: vehicleColor,
                                      vehicleNumber: vehicleNumber,
                                    );
                              },
                          type: profile.vehicleType,
                          brand: profile.vehicleBrand,
                          model: profile.vehicleModel,
                          year: profile.vehicleYear,
                          color: profile.vehicleColor,
                          number: profile.vehicleNumber,
                        ),
                        const SizedBox(height: 20),

                        /// DOCUMENT STATUS
                        DocumentsStatusCard(
                          licenseVerified: profile.licenseVerified,
                          cnicVerified: profile.cnicVerified,
                          vehicleVerified: profile.vehicleVerified,
                        ),
                        const SizedBox(height: 25),

                        /// EDIT BUTTON
                        EditProfileButton(
                          onPressed: () {
                            // TODO: Navigate to explicit edit subscreen view if necessary
                          },
                        ),
                        const SizedBox(height: 30),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
