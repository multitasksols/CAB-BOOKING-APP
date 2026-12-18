import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'models/ride_request_model.dart';
import 'providers/ride_request_provider.dart';
import '../active_ride/active_ride_screen.dart';
import '../profile/providers/driver_profile_provider.dart';

class NewRideRequestSheet extends ConsumerStatefulWidget {
  final VoidCallback onDecline;
  final RideRequestModel? requestModel;

  const NewRideRequestSheet({
    super.key,
    required this.onDecline,
    this.requestModel,
  });

  @override
  ConsumerState<NewRideRequestSheet> createState() => _NewRideRequestSheetState();
}

class _NewRideRequestSheetState extends ConsumerState<NewRideRequestSheet> {
  late int _secondsLeft;
  Timer? _timer;
  bool _isSubmitting = false;
  final Color _accentOrange = const Color(0xFFFD8A37);

  late final RideRequestModel _request;

  @override
  void initState() {
    super.initState();
    _request = widget.requestModel ??
        const RideRequestModel(
          bookingId: "TRP12345",
          passengerName: "Ali Raza",
          passengerPhone: "+92 300 9876543",
          passengerRating: 4.8,
          passengerImage: "",
          pickupAddress: "Main Boulevard, DHA Phase 6",
          dropAddress: "Liberty Market, Gulberg III",
          fare: 520.0,
          paymentMethod: "Cash",
          distanceKm: 8.6,
          pickupLat: 31.5204,
          pickupLng: 74.3587,
          dropLat: 31.4804,
          dropLng: 74.3215,
          timeoutSeconds: 15,
        );

    _secondsLeft = _request.timeoutSeconds;
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsLeft > 1) {
        setState(() {
          _secondsLeft--;
        });
      } else {
        _timer?.cancel();
        _handleDecline();
      }
    });
  }

  Future<void> _handleDecline() async {
    _timer?.cancel();
    await ref.read(rideRequestProvider.notifier).declineRide(_request.bookingId);
    widget.onDecline();
  }

  Future<void> _handleAccept() async {
    _timer?.cancel();
    setState(() {
      _isSubmitting = true;
    });

    final driverProfile = ref.read(driverProfileProvider).profile;
    final driverId = driverProfile.id.isNotEmpty ? driverProfile.id : null;

    final success = await ref.read(rideRequestProvider.notifier).acceptRide(_request.bookingId, driverId: driverId);

    if (!mounted) return;

    setState(() {
      _isSubmitting = false;
    });

    if (success || widget.requestModel == null) {
      // Navigate to ActiveRideScreen passing the ride details
      Navigator.pop(context); // Close bottom sheet
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ActiveRideScreen(
            bookingId: _request.bookingId,
            passengerName: _request.passengerName,
            passengerPhone: _request.passengerPhone,
            passengerRating: _request.passengerRating,
            pickupAddress: _request.pickupAddress,
            dropAddress: _request.dropAddress,
            fare: _request.fare,
            pickupLat: _request.pickupLat,
            pickupLng: _request.pickupLng,
            dropLat: _request.dropLat,
            dropLng: _request.dropLng,
          ),
        ),
      );
    } else {
      final error = ref.read(rideRequestProvider).error;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error ?? "Could not accept ride"),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "New Ride Request",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  "$_secondsLeft sec",
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: _accentOrange,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Pickup Row
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                margin: const EdgeInsets.only(top: 4),
                width: 10,
                height: 10,
                decoration: const BoxDecoration(
                  color: Colors.green,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Pickup",
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _request.pickupAddress,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      "${_request.distanceKm.toStringAsFixed(1)} km away",
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Drop Row
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                margin: const EdgeInsets.only(top: 4),
                width: 10,
                height: 10,
                decoration: const BoxDecoration(
                  color: Colors.redAccent,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Drop",
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _request.dropAddress,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Divider(height: 1),
          const SizedBox(height: 18),

          // Fare & Payment type Info
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Estimated Fare",
                    style: TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    "AUD ${_request.fare.toStringAsFixed(0)}",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: _accentOrange),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0F1F5),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Icon(Icons.payments_outlined, color: Colors.grey.shade700, size: 18),
                    const SizedBox(width: 6),
                    Text(
                      _request.paymentMethod,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Accept / Decline Buttons
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 52,
                  child: OutlinedButton(
                    onPressed: _isSubmitting ? null : _handleDecline,
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: Colors.grey.shade300),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(
                      "Decline",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: SizedBox(
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _isSubmitting ? null : _handleAccept,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _accentOrange,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: _isSubmitting
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                          )
                        : const Text(
                            "Accept",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
