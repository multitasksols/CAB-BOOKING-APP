import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'providers/trip_history_provider.dart';
import 'models/trip_history_model.dart';
import '../active_ride/active_ride_screen.dart';

class TripHistoryScreen extends ConsumerStatefulWidget {
  const TripHistoryScreen({super.key});

  @override
  ConsumerState<TripHistoryScreen> createState() => _TripHistoryScreenState();
}

class _TripHistoryScreenState extends ConsumerState<TripHistoryScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final Color _accentOrange = const Color(0xFFFD8A37);

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        title: const Text(
          "My Trips",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Orange Pill Custom TabBar
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Container(
              height: 46,
              decoration: BoxDecoration(
                color: const Color(0xFFF0F1F5),
                borderRadius: BorderRadius.circular(24),
              ),
              child: TabBar(
                controller: _tabController,
                indicatorSize: TabBarIndicatorSize.tab,
                dividerColor: Colors.transparent,
                indicator: BoxDecoration(
                  color: _accentOrange,
                  borderRadius: BorderRadius.circular(24),
                ),
                labelColor: Colors.white,
                unselectedLabelColor: Colors.grey.shade600,
                labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13),
                tabs: const [
                  Tab(text: "All"),
                  Tab(text: "Pending"),
                  Tab(text: "Completed"),
                ],
              ),
            ),
          ),

          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildTripsList(filterStatus: null),
                _buildTripsList(filterStatus: 'pending'),
                _buildTripsList(filterStatus: 'completed'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTripsList({String? filterStatus}) {
    final historyAsync = ref.watch(tripHistoryProvider);

    return historyAsync.when(
      loading: () => const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFFD8A37)),
        ),
      ),
      error: (err, stack) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline_rounded, color: Colors.redAccent, size: 60),
              const SizedBox(height: 16),
              Text(
                err.toString(),
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.black54),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () => ref.invalidate(tripHistoryProvider),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _accentOrange,
                  foregroundColor: Colors.white,
                ),
                child: const Text("Retry"),
              ),
            ],
          ),
        ),
      ),
      data: (trips) {
        final filteredTrips = trips.where((trip) {
          final s = trip.status.toLowerCase();
          if (s == 'cancelled') return false;
          
          if (filterStatus == null || filterStatus == 'all') return true;
          if (filterStatus == 'pending') {
            return s == 'pending' || s == 'assigned' || s == 'en_route' || s == 'in_transit';
          }
          return s == filterStatus;
        }).toList();

        if (filteredTrips.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  filterStatus == 'cancelled' ? Icons.cancel_presentation_rounded : Icons.directions_car_filled_rounded,
                  size: 64,
                  color: Colors.grey.shade400,
                ),
                const SizedBox(height: 16),
                Text(
                  filterStatus == 'cancelled'
                      ? "No cancelled trips"
                      : filterStatus == 'pending'
                          ? "No pending trips"
                          : filterStatus == 'completed'
                              ? "No completed trips"
                              : "No trips found",
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.grey),
                ),
              ],
            ),
          );
        }

        final Map<String, List<TripHistoryModel>> groupedTrips = {};
        for (final trip in filteredTrips) {
          groupedTrips.putIfAbsent(trip.date, () => []).add(trip);
        }

        final orderedDates = groupedTrips.keys.toList();
        orderedDates.sort((a, b) {
          if (a == 'Today') return -1;
          if (b == 'Today') return 1;
          if (a == 'Yesterday') return -1;
          if (b == 'Yesterday') return 1;
          return b.compareTo(a);
        });

        return RefreshIndicator(
          onRefresh: () async => ref.invalidate(tripHistoryProvider),
          color: _accentOrange,
          child: ListView.builder(
            padding: const EdgeInsets.only(left: 20.0, right: 20.0, top: 20.0, bottom: 100.0),
            itemCount: orderedDates.length,
            itemBuilder: (context, index) {
              final dateGroup = orderedDates[index];
              final dateTrips = groupedTrips[dateGroup]!;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    dateGroup,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...dateTrips.map((trip) {
                    return _buildTripCard(trip);
                  }),
                  const SizedBox(height: 16),
                ],
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildTripCard(TripHistoryModel trip) {
    final s = trip.status.toLowerCase();
    final isCancelled = s == 'cancelled';
    final isCompleted = s == 'completed';
    final isPending = s == 'pending';
    final isAssignedOrActive = s == 'assigned' || s == 'en_route' || s == 'in_transit';

    final String statusText;
    final Color statusColor;
    final Color statusBgColor;

    if (isCancelled) {
      statusText = 'CANCELLED';
      statusColor = Colors.red;
      statusBgColor = const Color(0xFFFFEBEE);
    } else if (isPending) {
      statusText = 'PENDING';
      statusColor = const Color(0xFFE65100);
      statusBgColor = const Color(0xFFFFF3E0);
    } else if (isAssignedOrActive) {
      statusText = s == 'assigned' ? 'ASSIGNED' : s == 'en_route' ? 'EN ROUTE' : 'IN TRANSIT';
      statusColor = Colors.blue.shade700;
      statusBgColor = const Color(0xFFE3F2FD);
    } else {
      statusText = 'COMPLETED';
      statusColor = Colors.green;
      statusBgColor = const Color(0xFFE2F6EA);
    }

    final String fare = trip.fare;

    return GestureDetector(
      onTap: () {
        if (!isCompleted && !isCancelled) {
          final rawFare = double.tryParse(fare.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0.0;
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ActiveRideScreen(
                bookingId: trip.id.isNotEmpty ? trip.id : trip.tripId,
                passengerName: trip.passengerName,
                passengerPhone: trip.passengerPhone,
                passengerRating: trip.passengerRating,
                pickupAddress: trip.pickupAddress,
                dropAddress: trip.destinationAddress,
                fare: rawFare > 0 ? rawFare : 45.50,
                pickupLat: trip.pickupLat,
                pickupLng: trip.pickupLng,
                dropLat: trip.dropLat,
                dropLng: trip.dropLng,
              ),
            ),
          );
        }
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Header: Passenger Name & Status Badge
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: _accentOrange.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.person_rounded, color: _accentOrange, size: 18),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    trip.passengerName,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusBgColor,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    statusText,
                    style: TextStyle(
                      fontSize: 11,
                      color: statusColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Divider(height: 1, color: Colors.grey.shade100),
            const SizedBox(height: 12),

            // Middle Section: Pickup Address & Dropoff Address
            Row(
              children: [
                const Icon(Icons.circle, color: Colors.green, size: 12),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    trip.pickupAddress,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: Colors.black87,
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(left: 5, top: 4, bottom: 4),
              child: Container(
                width: 2,
                height: 12,
                color: Colors.grey.shade300,
              ),
            ),
            Row(
              children: [
                const Icon(Icons.location_on, color: Color(0xFFFD8A37), size: 14),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    trip.destinationAddress,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: Colors.black87,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Divider(height: 1, color: Colors.grey.shade100),
            const SizedBox(height: 10),

            // Bottom Footer: Date/Time & Fare
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.access_time_rounded, size: 14, color: Colors.grey.shade500),
                    const SizedBox(width: 4),
                    Text(
                      trip.time,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
                Text(
                  fare,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFFD8A37),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
