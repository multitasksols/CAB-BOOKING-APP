enum DriverRideStatus {
  accepted,   // ASSIGNED
  enRoute,    // EN_ROUTE
  arrived,    // ARRIVED
  inProgress, // IN_TRANSIT
  completed,  // COMPLETED
  cancelled,  // CANCELLED
}

extension DriverRideStatusExtension on DriverRideStatus {
  String get value {
    switch (this) {
      case DriverRideStatus.accepted:
        return 'ASSIGNED';
      case DriverRideStatus.enRoute:
        return 'EN_ROUTE';
      case DriverRideStatus.arrived:
        return 'ARRIVED';
      case DriverRideStatus.inProgress:
        return 'IN_TRANSIT';
      case DriverRideStatus.completed:
        return 'COMPLETED';
      case DriverRideStatus.cancelled:
        return 'CANCELLED';
    }
  }

  static DriverRideStatus fromString(String? status) {
    switch (status?.toUpperCase()) {
      case 'EN_ROUTE':
        return DriverRideStatus.enRoute;
      case 'ARRIVED':
        return DriverRideStatus.arrived;
      case 'IN_TRANSIT':
      case 'STARTED':
      case 'IN_PROGRESS':
        return DriverRideStatus.inProgress;
      case 'COMPLETED':
      case 'FINISHED':
        return DriverRideStatus.completed;
      case 'CANCELLED':
        return DriverRideStatus.cancelled;
      case 'ASSIGNED':
      case 'ACCEPTED':
      default:
        return DriverRideStatus.accepted;
    }
  }
}

class ActiveRideModel {
  final String bookingId;
  final String passengerName;
  final String passengerPhone;
  final double passengerRating;
  final String passengerImage;
  final String pickupAddress;
  final String dropAddress;
  final double fare;
  final String paymentMethod;
  final double pickupLat;
  final double pickupLng;
  final double dropLat;
  final double dropLng;
  final DriverRideStatus status;
  final String? otpCode;

  const ActiveRideModel({
    required this.bookingId,
    required this.passengerName,
    required this.passengerPhone,
    required this.passengerRating,
    required this.passengerImage,
    required this.pickupAddress,
    required this.dropAddress,
    required this.fare,
    required this.paymentMethod,
    required this.pickupLat,
    required this.pickupLng,
    required this.dropLat,
    required this.dropLng,
    this.status = DriverRideStatus.accepted,
    this.otpCode,
  });

  ActiveRideModel copyWith({
    String? bookingId,
    String? passengerName,
    String? passengerPhone,
    double? passengerRating,
    String? passengerImage,
    String? pickupAddress,
    String? dropAddress,
    double? fare,
    String? paymentMethod,
    double? pickupLat,
    double? pickupLng,
    double? dropLat,
    double? dropLng,
    DriverRideStatus? status,
    String? otpCode,
  }) {
    return ActiveRideModel(
      bookingId: bookingId ?? this.bookingId,
      passengerName: passengerName ?? this.passengerName,
      passengerPhone: passengerPhone ?? this.passengerPhone,
      passengerRating: passengerRating ?? this.passengerRating,
      passengerImage: passengerImage ?? this.passengerImage,
      pickupAddress: pickupAddress ?? this.pickupAddress,
      dropAddress: dropAddress ?? this.dropAddress,
      fare: fare ?? this.fare,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      pickupLat: pickupLat ?? this.pickupLat,
      pickupLng: pickupLng ?? this.pickupLng,
      dropLat: dropLat ?? this.dropLat,
      dropLng: dropLng ?? this.dropLng,
      status: status ?? this.status,
      otpCode: otpCode ?? this.otpCode,
    );
  }

  factory ActiveRideModel.fromJson(Map<String, dynamic> json) {
    return ActiveRideModel(
      bookingId: json['id']?.toString() ?? json['booking_id']?.toString() ?? '',
      passengerName: json['passenger_name'] ?? json['user']?['name'] ?? 'Passenger',
      passengerPhone: json['passenger_phone'] ?? json['user']?['phone'] ?? '',
      passengerRating: double.tryParse(json['passenger_rating']?.toString() ?? json['user']?['rating']?.toString() ?? '4.8') ?? 4.8,
      passengerImage: json['passenger_image'] ?? json['user']?['profile_image'] ?? '',
      pickupAddress: json['pickup_address'] ?? json['pickup_location'] ?? '',
      dropAddress: json['dropoff_address'] ?? json['drop_address'] ?? json['destination_address'] ?? '',
      fare: double.tryParse(json['fare']?.toString() ?? '0') ?? 0.0,
      paymentMethod: json['payment_method'] ?? 'Cash',
      pickupLat: double.tryParse(json['pickup_lat']?.toString() ?? json['pickup_latitude']?.toString() ?? '31.5204') ?? 31.5204,
      pickupLng: double.tryParse(json['pickup_lng']?.toString() ?? json['pickup_longitude']?.toString() ?? '74.3587') ?? 74.3587,
      dropLat: double.tryParse(json['dropoff_lat']?.toString() ?? json['drop_lat']?.toString() ?? json['destination_latitude']?.toString() ?? '31.4804') ?? 31.4804,
      dropLng: double.tryParse(json['dropoff_lng']?.toString() ?? json['drop_lng']?.toString() ?? json['destination_longitude']?.toString() ?? '74.3215') ?? 74.3215,
      status: DriverRideStatusExtension.fromString(json['status']?.toString()),
      otpCode: json['otp']?.toString(),
    );
  }
}
