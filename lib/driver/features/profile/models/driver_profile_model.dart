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

  // Registration Status Machine
  final bool registered;
  final bool profileCompleted;
  final String status; // NOT_REGISTERED, PROFILE_INCOMPLETE, PENDING, REJECTED, APPROVED, SUSPENDED, BLOCKED
  final String? rejectionReason;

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
    this.registered = false,
    this.profileCompleted = false,
    this.status = 'NOT_REGISTERED',
    this.rejectionReason,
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
    bool? registered,
    bool? profileCompleted,
    String? status,
    String? rejectionReason,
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
      registered: registered ?? this.registered,
      profileCompleted: profileCompleted ?? this.profileCompleted,
      status: status ?? this.status,
      rejectionReason: rejectionReason ?? this.rejectionReason,
    );
  }

  factory DriverProfileModel.fromJson(Map<String, dynamic> json) {
    return DriverProfileModel(
      id: json["id"]?.toString() ?? "",
      fullName: json["full_name"] ?? json["name"] ?? "",
      phone: json["phone_number"] ?? json["phone"] ?? "",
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
      rating: double.tryParse(json["rating"]?.toString() ?? "0") ?? 0.0,
      totalTrips: int.tryParse(json["total_trips"]?.toString() ?? "0") ?? (json["total_trips"] is int ? json["total_trips"] : 0),
      todayEarning: double.tryParse(json["today_earning"]?.toString() ?? "0") ?? 0.0,
      walletBalance: double.tryParse(json["wallet_balance"]?.toString() ?? "0") ?? 0.0,
      licenseVerified: json["license_verified"] ?? false,
      cnicVerified: json["cnic_verified"] ?? false,
      vehicleVerified: json["vehicle_verified"] ?? false,
      registered: json["registered"] ?? (json["id"] != null),
      profileCompleted: json["profile_completed"] ?? json["profile_complete"] ?? false,
      status: json["status"] ?? "NOT_REGISTERED",
      rejectionReason: json["rejection_reason"] ?? json["reason"],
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
      "registered": registered,
      "profile_completed": profileCompleted,
      "status": status,
      "rejection_reason": rejectionReason,
    };
  }
}
