class DriverDashboardModel {
  final DriverModel driver;
  final DashboardStats stats;
  final bool isOnline;
  final CurrentRide? currentRide;

  DriverDashboardModel({
    required this.driver,
    required this.stats,
    required this.isOnline,
    this.currentRide,
  });

  factory DriverDashboardModel.fromJson(Map<String, dynamic> json) {
    return DriverDashboardModel(
      driver: DriverModel.fromJson(json['driver'] ?? {}),
      stats: DashboardStats.fromJson(json['stats'] ?? {}),
      isOnline: json['is_online'] ?? false,
      currentRide: json['current_ride'] != null
          ? CurrentRide.fromJson(json['current_ride'])
          : null,
    );
  }
}

class DriverModel {
  final int id;
  final String name;
  final String phone;
  final String email;
  final String profileImage;
  final String vehicleName;
  final String vehicleNumber;
  final double rating;

  DriverModel({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
    required this.profileImage,
    required this.vehicleName,
    required this.vehicleNumber,
    required this.rating,
  });

  factory DriverModel.fromJson(Map<String, dynamic> json) {
    return DriverModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      phone: json['phone'] ?? '',
      email: json['email'] ?? '',
      profileImage: json['profile_image'] ?? '',
      vehicleName: json['vehicle_name'] ?? '',
      vehicleNumber: json['vehicle_number'] ?? '',
      rating: double.tryParse(json['rating'].toString()) ?? 0.0,
    );
  }
}

class DashboardStats {
  final int todayTrips;
  final int completedTrips;
  final double todayEarnings;
  final double walletBalance;

  DashboardStats({
    required this.todayTrips,
    required this.completedTrips,
    required this.todayEarnings,
    required this.walletBalance,
  });

  factory DashboardStats.fromJson(Map<String, dynamic> json) {
    return DashboardStats(
      todayTrips: json['today_trips'] ?? 0,
      completedTrips: json['completed_trips'] ?? 0,
      todayEarnings: double.tryParse(json['today_earnings'].toString()) ?? 0.0,
      walletBalance: double.tryParse(json['wallet_balance'].toString()) ?? 0.0,
    );
  }
}

class CurrentRide {
  final int rideId;
  final String passengerName;
  final String pickupAddress;
  final String destinationAddress;
  final double fare;
  final String status;

  CurrentRide({
    required this.rideId,
    required this.passengerName,
    required this.pickupAddress,
    required this.destinationAddress,
    required this.fare,
    required this.status,
  });

  factory CurrentRide.fromJson(Map<String, dynamic> json) {
    return CurrentRide(
      rideId: json['ride_id'] ?? 0,
      passengerName: json['passenger_name'] ?? '',
      pickupAddress: json['pickup_address'] ?? '',
      destinationAddress: json['destination_address'] ?? '',
      fare: double.tryParse(json['fare'].toString()) ?? 0.0,
      status: json['status'] ?? '',
    );
  }
}
