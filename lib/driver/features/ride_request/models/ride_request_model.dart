class RideRequestModel {
  final String bookingId;
  final String passengerName;
  final String passengerPhone;
  final double passengerRating;
  final String passengerImage;
  final String pickupAddress;
  final String dropAddress;
  final double fare;
  final String paymentMethod;
  final double distanceKm;
  final double pickupLat;
  final double pickupLng;
  final double dropLat;
  final double dropLng;
  final String status;
  final int timeoutSeconds;

  const RideRequestModel({
    required this.bookingId,
    required this.passengerName,
    required this.passengerPhone,
    required this.passengerRating,
    required this.passengerImage,
    required this.pickupAddress,
    required this.dropAddress,
    required this.fare,
    required this.paymentMethod,
    required this.distanceKm,
    required this.pickupLat,
    required this.pickupLng,
    required this.dropLat,
    required this.dropLng,
    this.status = "PENDING",
    this.timeoutSeconds = 15,
  });

  factory RideRequestModel.fromJson(Map<String, dynamic> json) {
    return RideRequestModel(
      bookingId: json['id']?.toString() ?? json['booking_id']?.toString() ?? '',
      passengerName: json['passenger_name'] ?? json['user']?['name'] ?? 'Passenger',
      passengerPhone: json['passenger_phone'] ?? json['user']?['phone'] ?? '',
      passengerRating: double.tryParse(json['passenger_rating']?.toString() ?? json['user']?['rating']?.toString() ?? '4.8') ?? 4.8,
      passengerImage: json['passenger_image'] ?? json['user']?['profile_image'] ?? '',
      pickupAddress: json['pickup_address'] ?? json['pickup_location'] ?? 'Pickup Location',
      dropAddress: json['dropoff_address'] ?? json['drop_address'] ?? json['destination_address'] ?? 'Destination',
      fare: double.tryParse(json['fare']?.toString() ?? '0') ?? 0.0,
      paymentMethod: json['payment_method'] ?? 'Cash',
      distanceKm: double.tryParse(json['distance']?.toString() ?? '0') ?? 0.0,
      pickupLat: double.tryParse(json['pickup_lat']?.toString() ?? json['pickup_latitude']?.toString() ?? '31.5204') ?? 31.5204,
      pickupLng: double.tryParse(json['pickup_lng']?.toString() ?? json['pickup_longitude']?.toString() ?? '74.3587') ?? 74.3587,
      dropLat: double.tryParse(json['dropoff_lat']?.toString() ?? json['drop_lat']?.toString() ?? json['destination_latitude']?.toString() ?? '31.4804') ?? 31.4804,
      dropLng: double.tryParse(json['dropoff_lng']?.toString() ?? json['drop_lng']?.toString() ?? json['destination_longitude']?.toString() ?? '74.3215') ?? 74.3215,
      status: json['status'] ?? 'PENDING',
      timeoutSeconds: json['timeout_seconds'] ?? 15,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': bookingId,
      'passenger_name': passengerName,
      'passenger_phone': passengerPhone,
      'passenger_rating': passengerRating,
      'passenger_image': passengerImage,
      'pickup_address': pickupAddress,
      'dropoff_address': dropAddress,
      'fare': fare,
      'payment_method': paymentMethod,
      'distance': distanceKm,
      'pickup_lat': pickupLat,
      'pickup_lng': pickupLng,
      'drop_lat': dropLat,
      'drop_lng': dropLng,
      'status': status,
      'timeout_seconds': timeoutSeconds,
    };
  }
}
