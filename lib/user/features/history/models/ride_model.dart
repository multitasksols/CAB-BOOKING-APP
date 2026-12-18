class RideModel {
  final int id;
  final String status;
  final String pickup;
  final String destination;
  final double fare;
  final String distance;
  final String date;
  final DateTime? createdAt;

  RideModel({
    required this.id,
    required this.status,
    required this.pickup,
    required this.destination,
    required this.fare,
    required this.distance,
    required this.date,
    this.createdAt,
  });

  factory RideModel.fromJson(Map<String, dynamic> json) {
    final pickupAddress =
        json['pickup_address'] ??
        json['pickup'] ??
        json['pickup_location'] ??
        '';
    final dropoffAddress =
        json['dropoff_address'] ??
        json['destination'] ??
        json['dropoff_location'] ??
        '';

    final fareValue = json['fare_estimate'] ?? json['fare'] ?? 0;
    final distanceValue =
        json['distance'] ?? json['distance_text'] ?? json['distance_km'] ?? '';

    final rawDate =
        json['created_at'] ??
        json['scheduled_time'] ??
        json['date'] ??
        json['timestamp'] ??
        '';

    final parsedDate = DateTime.tryParse(rawDate.toString());

    final displayDate = parsedDate != null
        ? _formatDisplayDate(parsedDate)
        : rawDate.toString();

    final rawId = json['id'] ?? json['_id'];
    final id = rawId is int
        ? rawId
        : int.tryParse(rawId?.toString() ?? '') ?? rawId.hashCode;

    return RideModel(
      id: id,
      status: json['status'] ?? 'REQUESTED',
      pickup: pickupAddress.toString(),
      destination: dropoffAddress.toString(),
      fare: double.tryParse(fareValue.toString()) ?? 0,
      distance: distanceValue.toString(),
      date: displayDate,
      createdAt: parsedDate,
    );
  }

  static String _formatDisplayDate(DateTime dateTime) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final rideDay = DateTime(dateTime.year, dateTime.month, dateTime.day);

    final difference = today.difference(rideDay).inDays;

    final time =
        '${dateTime.hour % 12 == 0 ? 12 : dateTime.hour % 12}:'
        '${dateTime.minute.toString().padLeft(2, '0')}'
        '${dateTime.hour >= 12 ? 'PM' : 'AM'}';

    if (difference == 0) return 'Today, $time';
    if (difference == 1) return 'Yesterday, $time';
    if (difference > 1 && difference < 7) {
      return '${_weekday(dateTime.weekday)}, $time';
    }

    return '${dateTime.day}/${dateTime.month}/${dateTime.year}, $time';
  }

  static String _weekday(int weekday) {
    const days = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    return days[weekday - 1];
  }
}
