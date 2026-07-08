import 'package:cab_booking/driver/features/home/driver_drawer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../user/features/home/widgets/map_view.dart';

import 'providers/driver_home_provider.dart';

import 'widgets/dashboard_header.dart';
import 'widgets/driver_info_card.dart';
import 'widgets/online_status_card.dart';
import 'widgets/stats_section.dart';
import 'widgets/quick_actions_section.dart';
import 'widgets/current_ride_section.dart';
import 'widgets/waiting_for_ride_section.dart';

class DriverHomeScreen extends ConsumerWidget {
  const DriverHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboard = ref.watch(driverDashboardProvider);
    final isOnline = ref.watch(driverOnlineProvider);

    return Scaffold(
      drawer: const DriverDrawer(),
      body: dashboard.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(e.toString())),
        data: (data) {
          return Stack(
            children: [
              /// MAP
              Positioned(
                left: 0,
                right: 0,
                top: 35,
                height: MediaQuery.of(context).size.height * .52,
                child: const MapView(mode: MapMode.home),
              ),

              /// DRIVER PANEL
              Positioned.fill(
                child: SafeArea(
                  top: false,
                  child: DraggableScrollableSheet(
                    expand: false,
                    initialChildSize: .48,
                    minChildSize: .48,
                    maxChildSize: .94,
                    snap: true,
                    snapSizes: const [.48, .94],
                    builder: (context, scrollController) {
                      return Container(
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(34),
                          ),
                        ),
                        child: Column(
                          children: [
                            /// Drag Handle (Stays fixed at the top of the sheet)
                            const SizedBox(height: 12),
                            Container(
                              width: 48,
                              height: 5,
                              decoration: BoxDecoration(
                                color: Colors.grey.shade300,
                                borderRadius: BorderRadius.circular(30),
                              ),
                            ),
                            const SizedBox(height: 12),

                            /// Scrollable Content Area
                            Expanded(
                              child: ListView(
                                controller: scrollController,
                                physics: const ClampingScrollPhysics(),
                                padding: const EdgeInsets.fromLTRB(
                                  15,
                                  0,
                                  15,
                                  30,
                                ),
                                children: [
                                  DashboardHeader(
                                    onMenuTap: () {
                                      Scaffold.of(context).openDrawer();
                                    },
                                    onNotificationTap: () {
                                      // TODO Notification Screen
                                    },
                                  ),
                                  const SizedBox(height: 20),
                                  DriverInfoCard(
                                    name: data.driver.name,
                                    vehicle:
                                        "${data.driver.vehicleName} • ${data.driver.vehicleNumber}",
                                    rating: data.driver.rating.toStringAsFixed(
                                      1,
                                    ),
                                    profileImage: data.driver.profileImage,
                                  ),
                                  const SizedBox(height: 18),
                                  OnlineStatusCard(
                                    isOnline: isOnline,
                                    onChanged: (_) {
                                      ref
                                          .read(driverOnlineProvider.notifier)
                                          .toggleStatus();
                                    },
                                  ),
                                  const SizedBox(height: 18),
                                  StatsSection(stats: data.stats),
                                  const SizedBox(height: 18),
                                  const QuickActionsSection(),
                                  const SizedBox(height: 20),

                                  /// Ride Status
                                  if (data.currentRide == null)
                                    WaitingForRideSection(isOnline: isOnline)
                                  else
                                    CurrentRideSection(ride: data.currentRide!),

                                  const SizedBox(height: 25),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
