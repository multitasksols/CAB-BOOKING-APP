class DriverProfileModel {
  // Personal
  final String id;
  final String fullName;
  final String phone;
  final String email;
  final String cnic;
  final String address;
  final String city;
  final String profileImage;

  // Vehicle
  final String vehicleType;
  final String vehicleBrand;
  final String vehicleModel;
  final String vehicleYear;
  final String vehicleColor;
  final String vehicleNumber;

  // Driver Stats
  final double rating;
  final int totalTrips;
  final double todayEarning;
  final double walletBalance;

  // Document Status
  final bool licenseVerified;
  final bool cnicVerified;
  final bool vehicleVerified;

  const DriverProfileModel({
    this.id = '',
    this.fullName = '',
    this.phone = '',
    this.email = '',
    this.cnic = '',
    this.address = '',
    this.city = '',
    this.profileImage = '',
    this.vehicleType = '',
    this.vehicleBrand = '',
    this.vehicleModel = '',
    this.vehicleYear = '',
    this.vehicleColor = '',
    this.vehicleNumber = '',
    this.rating = 0,
    this.totalTrips = 0,
    this.todayEarning = 0,
    this.walletBalance = 0,
    this.licenseVerified = false,
    this.cnicVerified = false,
    this.vehicleVerified = false,
  });

  DriverProfileModel copyWith({
    String? id,
    String? fullName,
    String? phone,
    String? email,
    String? cnic,
    String? address,
    String? city,
    String? profileImage,
    String? vehicleType,
    String? vehicleBrand,
    String? vehicleModel,
    String? vehicleYear,
    String? vehicleColor,
    String? vehicleNumber,
    double? rating,
    int? totalTrips,
    double? todayEarning,
    double? walletBalance,
    bool? licenseVerified,
    bool? cnicVerified,
    bool? vehicleVerified,
  }) {
    return DriverProfileModel(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      cnic: cnic ?? this.cnic,
      address: address ?? this.address,
      city: city ?? this.city,
      profileImage: profileImage ?? this.profileImage,
      vehicleType: vehicleType ?? this.vehicleType,
      vehicleBrand: vehicleBrand ?? this.vehicleBrand,
      vehicleModel: vehicleModel ?? this.vehicleModel,
      vehicleYear: vehicleYear ?? this.vehicleYear,
      vehicleColor: vehicleColor ?? this.vehicleColor,
      vehicleNumber: vehicleNumber ?? this.vehicleNumber,
      rating: rating ?? this.rating,
      totalTrips: totalTrips ?? this.totalTrips,
      todayEarning: todayEarning ?? this.todayEarning,
      walletBalance: walletBalance ?? this.walletBalance,
      licenseVerified: licenseVerified ?? this.licenseVerified,
      cnicVerified: cnicVerified ?? this.cnicVerified,
      vehicleVerified: vehicleVerified ?? this.vehicleVerified,
    );
  }

  factory DriverProfileModel.fromJson(Map<String, dynamic> json) {
    return DriverProfileModel(
      id: json["id"]?.toString() ?? "",
      fullName: json["full_name"] ?? "",
      phone: json["phone"] ?? "",
      email: json["email"] ?? "",
      cnic: json["cnic"] ?? "",
      address: json["address"] ?? "",
      city: json["city"] ?? "",
      profileImage: json["profile_image"] ?? "",
      vehicleType: json["vehicle_type"] ?? "",
      vehicleBrand: json["vehicle_brand"] ?? "",
      vehicleModel: json["vehicle_model"] ?? "",
      vehicleYear: json["vehicle_year"] ?? "",
      vehicleColor: json["vehicle_color"] ?? "",
      vehicleNumber: json["vehicle_number"] ?? "",
      rating: (json["rating"] ?? 0).toDouble(),
      totalTrips: json["total_trips"] ?? 0,
      todayEarning: (json["today_earning"] ?? 0).toDouble(),
      walletBalance: (json["wallet_balance"] ?? 0).toDouble(),
      licenseVerified: json["license_verified"] ?? false,
      cnicVerified: json["cnic_verified"] ?? false,
      vehicleVerified: json["vehicle_verified"] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "full_name": fullName,
      "phone": phone,
      "email": email,
      "cnic": cnic,
      "address": address,
      "city": city,
      "profile_image": profileImage,
      "vehicle_type": vehicleType,
      "vehicle_brand": vehicleBrand,
      "vehicle_model": vehicleModel,
      "vehicle_year": vehicleYear,
      "vehicle_color": vehicleColor,
      "vehicle_number": vehicleNumber,
      "rating": rating,
      "total_trips": totalTrips,
      "today_earning": todayEarning,
      "wallet_balance": walletBalance,
      "license_verified": licenseVerified,
      "cnic_verified": cnicVerified,
      "vehicle_verified": vehicleVerified,
    };
  }
}
