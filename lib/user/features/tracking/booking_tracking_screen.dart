import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import 'booking_tracking_provider.dart';
import 'package:cab_booking/user/features/chat/chat_screen.dart';

const Color kAccentOrange = Color(0xFFFD8A37);

class BookingTrackingScreen extends ConsumerStatefulWidget {
  final String bookingId;

  const BookingTrackingScreen({super.key, required this.bookingId});

  @override
  ConsumerState<BookingTrackingScreen> createState() =>
      _BookingTrackingScreenState();
}

class _BookingTrackingScreenState extends ConsumerState<BookingTrackingScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref
          .read(bookingTrackingProvider.notifier)
          .startTracking(widget.bookingId);
    });
  }

  @override
  void dispose() {
    ref.read(bookingTrackingProvider.notifier).stopTracking();
    super.dispose();
  }

  Future<void> _callDriver(String phone) async {
    final uri = Uri(scheme: 'tel', path: phone);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  /// Maps the real backend status string to a label + badge colors. Add
  /// more cases here as your backend introduces new statuses — anything
  /// not matched falls through to a neutral gray badge showing the raw
  /// status text instead of silently looking wrong.
  _StatusDisplay _statusDisplay(String status) {
    switch (status) {
      case 'ASSIGNED':
        return _StatusDisplay(
          label: "Driver assigned",
          badgeColor: Colors.blue.shade50,
          badgeTextColor: Colors.blue.shade700,
        );
      case 'ARRIVING':
        return _StatusDisplay(
          label: "Driver on the way",
          badgeColor: Colors.green.shade50,
          badgeTextColor: Colors.green.shade700,
        );
      case 'ARRIVED':
        return _StatusDisplay(
          label: "Driver has arrived",
          badgeColor: Colors.green.shade50,
          badgeTextColor: Colors.green.shade700,
        );
      case 'ONGOING':
      case 'IN_PROGRESS':
        return _StatusDisplay(
          label: "Trip in progress",
          badgeColor: Colors.orange.shade50,
          badgeTextColor: kAccentOrange,
        );
      default:
        return _StatusDisplay(
          label: status,
          badgeColor: Colors.grey.shade200,
          badgeTextColor: Colors.grey.shade700,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final trackingState = ref.watch(bookingTrackingProvider);
    final booking = trackingState.booking;

    // Drives everything off the real backend status string instead of a
    // hardcoded "assigned or not" boolean, so the UI actually reflects
    // driver-arriving / arrived / in-progress / completed / cancelled —
    // not just "Driver on the way" forever once a driver_id ever appears.
    final status = (booking?.status ?? 'REQUESTED').toUpperCase();

    // Stop polling once the ride has reached a terminal state.
    if (status == 'COMPLETED' || status == 'CANCELLED') {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(bookingTrackingProvider.notifier).stopTracking();
      });
    }

    final display = _statusDisplay(status);

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          "Your Ride",
          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold),
        ),
        automaticallyImplyLeading: false,
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
            child: const Text("Done", style: TextStyle(color: kAccentOrange)),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            const SizedBox(height: 40),
            if (status == 'REQUESTED') ...[
              const SizedBox(
                width: 64,
                height: 64,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  color: kAccentOrange,
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                "Searching for a driver...",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                "We'll notify you the moment a driver is assigned.",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey.shade600),
              ),
            ] else if (status == 'CANCELLED') ...[
              Icon(Icons.cancel_outlined, color: Colors.red.shade400, size: 56),
              const SizedBox(height: 16),
              const Text(
                "Ride cancelled",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ] else if (status == 'COMPLETED') ...[
              Icon(
                Icons.check_circle_outline,
                color: Colors.green.shade500,
                size: 56,
              ),
              const SizedBox(height: 16),
              const Text(
                "Trip completed",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ] else ...[
              // ASSIGNED, ARRIVING, ONGOING/IN_PROGRESS, or any other
              // in-flight status where a driver is attached.
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.06),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const CircleAvatar(
                          radius: 28,
                          backgroundColor: Color(0xFFFFF3E8),
                          child: Icon(
                            Icons.person,
                            color: kAccentOrange,
                            size: 30,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                booking?.driverName ?? "Driver",
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: display.badgeColor,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  display.label,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: display.badgeTextColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: booking?.driverPhone != null
                                ? () => _callDriver(booking!.driverPhone!)
                                : null,
                            icon: const Icon(Icons.call, size: 18),
                            label: const Text("Call"),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.black87,
                              side: BorderSide(color: Colors.grey.shade300),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => ChatScreen(
                                    bookingId: widget.bookingId,
                                    driverName: booking?.driverName ?? "Driver",
                                  ),
                                ),
                              );
                            },
                            icon: const Icon(
                              Icons.chat_bubble_outline,
                              size: 18,
                            ),
                            label: const Text("Chat"),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: kAccentOrange,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
            if (trackingState.errorMessage != null) ...[
              const SizedBox(height: 16),
              Text(
                trackingState.errorMessage!,
                style: const TextStyle(color: Colors.redAccent, fontSize: 13),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _StatusDisplay {
  final String label;
  final Color badgeColor;
  final Color badgeTextColor;

  _StatusDisplay({
    required this.label,
    required this.badgeColor,
    required this.badgeTextColor,
  });
}
