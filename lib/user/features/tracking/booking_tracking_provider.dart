import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cab_booking/core/constants/dio_client.dart';

class BookingSummary {
  final String id;
  final String status;
  final String? serviceType;
  final String? driverId;
  final String? driverName;
  final String? driverPhone;
  final double? driverLat;
  final double? driverLng;
  final Map<String, dynamic> raw;

  const BookingSummary({
    required this.id,
    required this.status,
    this.serviceType,
    this.driverId,
    this.driverName,
    this.driverPhone,
    this.driverLat,
    this.driverLng,
    required this.raw,
  });

  factory BookingSummary.fromJson(Map<String, dynamic> json) {
    final rawData = json['data'] is Map ? Map<String, dynamic>.from(json['data'] as Map) : json;
    final driverObj = rawData['driver'] is Map ? Map<String, dynamic>.from(rawData['driver'] as Map) : null;

    final dLat = double.tryParse(
      (rawData['driver_lat'] ?? rawData['driver_latitude'] ?? driverObj?['lat'] ?? driverObj?['latitude'])?.toString() ?? '',
    );
    final dLng = double.tryParse(
      (rawData['driver_lng'] ?? rawData['driver_longitude'] ?? driverObj?['lng'] ?? driverObj?['longitude'])?.toString() ?? '',
    );

    return BookingSummary(
      id: (rawData['id'] ?? rawData['_id'] ?? '').toString(),
      status: (rawData['status'] ?? 'REQUESTED').toString().toUpperCase(),
      serviceType: rawData['service_type']?.toString(),
      driverId: (rawData['driver_id'] ?? driverObj?['id'] ?? '').toString(),
      driverName: (rawData['driver_name'] ?? driverObj?['name'] ?? rawData['driver']?['name'] ?? 'Driver').toString(),
      driverPhone: (rawData['driver_phone'] ?? driverObj?['phone'] ?? rawData['driver']?['phone'] ?? '').toString(),
      driverLat: dLat,
      driverLng: dLng,
      raw: rawData,
    );
  }

  bool get isAssigned =>
      status == 'ASSIGNED' ||
      status == 'EN_ROUTE' ||
      status == 'ARRIVED' ||
      status == 'IN_PROGRESS' ||
      status == 'ACCEPTED' ||
      (driverId != null && driverId!.isNotEmpty);
}

class BookingTrackingState {
  final BookingSummary? booking;
  final bool isLoading;
  final String? errorMessage;

  const BookingTrackingState({
    this.booking,
    this.isLoading = false,
    this.errorMessage,
  });

  BookingTrackingState copyWith({
    BookingSummary? booking,
    bool? isLoading,
    String? errorMessage,
  }) {
    return BookingTrackingState(
      booking: booking ?? this.booking,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }
}

class BookingTrackingNotifier extends Notifier<BookingTrackingState> {
  Timer? _pollTimer;
  String? _trackedBookingId;

  Dio get _dio => ref.read(dioProvider);

  @override
  BookingTrackingState build() {
    ref.onDispose(() {
      _pollTimer?.cancel();
    });
    return const BookingTrackingState();
  }

  /// Starts polling every 2 seconds for immediate real-time ride & driver status updates
  void startTracking(String bookingId) {
    _trackedBookingId = bookingId;
    _pollTimer?.cancel();

    // Fetch immediately, then poll rapidly on a 2-second interval for instant status changes
    _fetchOnce();
    _pollTimer = Timer.periodic(
      const Duration(seconds: 2),
      (_) => _fetchOnce(),
    );
  }

  void stopTracking() {
    _pollTimer?.cancel();
    _pollTimer = null;
    _trackedBookingId = null;
  }

  Future<void> refreshNow() async {
    await _fetchOnce();
  }

  Future<void> _fetchOnce() async {
    if (_trackedBookingId == null) return;

    try {
      // 1. Fast-path: try single booking endpoint GET /bookings/:id first
      try {
        final response = await _dio.get('/bookings/$_trackedBookingId');
        if (_trackedBookingId == null) return;

        if (response.statusCode == 200 && response.data != null) {
          final summary = BookingSummary.fromJson(
            Map<String, dynamic>.from(response.data is Map ? response.data as Map : {'data': response.data}),
          );
          debugPrint('⚡ Fast-path booking status update: ${summary.status}');
          state = state.copyWith(booking: summary, isLoading: false);
          return;
        }
      } catch (_) {
        // Fallback to /bookings/my if single booking endpoint returns 404 or differs
      }

      // 2. Fallback: query GET /bookings/my
      final response = await _dio.get('/bookings/my');
      if (_trackedBookingId == null) return;

      if (response.statusCode == 200) {
        final dynamic rawData = response.data is Map ? response.data['data'] : response.data;
        if (rawData is List) {
          final match = rawData.firstWhere(
            (item) =>
                (item['id'] ?? item['_id'])?.toString() == _trackedBookingId,
            orElse: () => null,
          );

          if (match != null) {
            final summary = BookingSummary.fromJson(
              Map<String, dynamic>.from(match as Map),
            );
            debugPrint('🔄 List booking status update: ${summary.status}');
            state = state.copyWith(booking: summary, isLoading: false);
          } else {
            state = state.copyWith(isLoading: false);
          }
        }
      }
    } on DioException catch (e) {
      if (_trackedBookingId == null) return;
      debugPrint('⚠️ Dio error updating status: ${e.message}');
    } catch (e) {
      if (_trackedBookingId == null) return;
      debugPrint('⚠️ Error updating status: $e');
    }
  }
}

final bookingTrackingProvider =
    NotifierProvider<BookingTrackingNotifier, BookingTrackingState>(
      BookingTrackingNotifier.new,
    );
