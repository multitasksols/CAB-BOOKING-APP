class TripHistoryModel {
  final String id;
  final String tripId;
  final String passengerName;
  final String passengerPhone;
  final double passengerRating;
  final String pickupAddress;
  final String destinationAddress;
  final String fare;
  final String distance;
  final String status; // PENDING, ASSIGNED, EN_ROUTE, ARRIVED, IN_TRANSIT, COMPLETED, CANCELLED
  final String date;   // Today, Yesterday, or YYYY-MM-DD
  final String time;   // e.g. 10:45 AM
  final double pickupLat;
  final double pickupLng;
  final double dropLat;
  final double dropLng;

  TripHistoryModel({
    required this.id,
    required this.tripId,
    this.passengerName = 'Passenger',
    this.passengerPhone = '+92 300 1234567',
    this.passengerRating = 4.8,
    required this.pickupAddress,
    required this.destinationAddress,
    required this.fare,
    required this.distance,
    required this.status,
    required this.date,
    required this.time,
    this.pickupLat = 31.5204,
    this.pickupLng = 74.3587,
    this.dropLat = 31.4804,
    this.dropLng = 74.3215,
  });

  factory TripHistoryModel.fromJson(Map<String, dynamic> json) {
    final double rawFare = double.tryParse(json['fare']?.toString() ?? json['fare_estimate']?.toString() ?? '0') ?? 0.0;
    final String fareStr = json['fare']?.toString() ?? json['fare_estimate']?.toString() ?? '';
    final String parsedFare = (fareStr.startsWith('AUD') || fareStr.startsWith('A\$') || fareStr.startsWith('\$'))
        ? fareStr
        : 'AUD ${rawFare % 1 == 0 ? rawFare.toInt() : rawFare.toStringAsFixed(2)}';

    final rawDate =
        json['created_at'] ??
        json['updated_at'] ??
        json['scheduled_time'] ??
        json['timestamp'] ??
        json['date'] ??
        json['time'] ??
        '';

    final parsedDate = DateTime.tryParse(rawDate.toString());
    final displayTime = parsedDate != null
        ? _formatTime(parsedDate)
        : (json['time']?.toString() ?? '12:00 PM');

    final displayDateGroup = parsedDate != null
        ? _formatDateGroup(parsedDate)
        : (json['date']?.toString() ?? 'Today');

    return TripHistoryModel(
      id: json['id']?.toString() ?? '',
      tripId: json['trip_id'] ?? json['id']?.toString() ?? '#TRP',
      passengerName: json['passenger_name'] ?? json['user']?['name'] ?? 'Passenger',
      passengerPhone: json['passenger_phone'] ?? json['user']?['phone'] ?? '+61 400 000 000',
      passengerRating: double.tryParse(json['passenger_rating']?.toString() ?? json['user']?['rating']?.toString() ?? '4.8') ?? 4.8,
      pickupAddress: json['pickup_address'] ?? json['pickup'] ?? 'Pickup Address',
      destinationAddress: json['dropoff_address'] ?? json['destination_address'] ?? json['destination'] ?? 'Drop Address',
      fare: parsedFare,
      distance: json['distance']?.toString() ?? '8.0 km',
      status: json['status']?.toString().toUpperCase() ?? 'PENDING',
      date: displayDateGroup,
      time: displayTime,
      pickupLat: double.tryParse(json['pickup_lat']?.toString() ?? json['pickup_latitude']?.toString() ?? '-33.8688') ?? -33.8688,
      pickupLng: double.tryParse(json['pickup_lng']?.toString() ?? json['pickup_longitude']?.toString() ?? '151.2093') ?? 151.2093,
      dropLat: double.tryParse(json['dropoff_lat']?.toString() ?? json['drop_lat']?.toString() ?? json['destination_latitude']?.toString() ?? '-33.8568') ?? -33.8568,
      dropLng: double.tryParse(json['dropoff_lng']?.toString() ?? json['drop_lng']?.toString() ?? json['destination_longitude']?.toString() ?? '151.2153') ?? 151.2153,
    );
  }

  static String _formatTime(DateTime dt) {
    final hour = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final minute = dt.minute.toString().padLeft(2, '0');
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $period';
  }

  static String _formatDateGroup(DateTime dt) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dtDay = DateTime(dt.year, dt.month, dt.day);

    final diff = today.difference(dtDay).inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    return '${dt.day}/${dt.month}/${dt.year}';
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'trip_id': tripId,
      'passenger_name': passengerName,
      'passenger_phone': passengerPhone,
      'passenger_rating': passengerRating,
      'pickup_address': pickupAddress,
      'destination_address': destinationAddress,
      'fare': fare,
      'distance': distance,
      'status': status,
      'date': date,
      'time': time,
      'pickup_lat': pickupLat,
      'pickup_lng': pickupLng,
      'drop_lat': dropLat,
      'drop_lng': dropLng,
    };
  }
}
