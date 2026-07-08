class DriverRegisterModel {
  // Personal Information
  final String fullName;
  final String email;
  final String phone;
  final String cnic;
  final String dateOfBirth;
  final String address;
  final String city;

  // Vehicle Information
  final String vehicleType;
  final String vehicleBrand;
  final String vehicleModel;
  final String vehicleYear;
  final String vehicleColor;
  final String vehicleNumber;

  const DriverRegisterModel({
    this.fullName = '',
    this.email = '',
    this.phone = '',
    this.cnic = '',
    this.dateOfBirth = '',
    this.address = '',
    this.city = '',
    this.vehicleType = '',
    this.vehicleBrand = '',
    this.vehicleModel = '',
    this.vehicleYear = '',
    this.vehicleColor = '',
    this.vehicleNumber = '',
  });

  DriverRegisterModel copyWith({
    String? fullName,
    String? email,
    String? phone,
    String? cnic,
    String? dateOfBirth,
    String? address,
    String? city,
    String? vehicleType,
    String? vehicleBrand,
    String? vehicleModel,
    String? vehicleYear,
    String? vehicleColor,
    String? vehicleNumber,
  }) {
    return DriverRegisterModel(
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      cnic: cnic ?? this.cnic,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      address: address ?? this.address,
      city: city ?? this.city,
      vehicleType: vehicleType ?? this.vehicleType,
      vehicleBrand: vehicleBrand ?? this.vehicleBrand,
      vehicleModel: vehicleModel ?? this.vehicleModel,
      vehicleYear: vehicleYear ?? this.vehicleYear,
      vehicleColor: vehicleColor ?? this.vehicleColor,
      vehicleNumber: vehicleNumber ?? this.vehicleNumber,
    );
  }

  factory DriverRegisterModel.fromJson(Map<String, dynamic> json) {
    return DriverRegisterModel(
      fullName: json['full_name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      cnic: json['cnic'] ?? '',
      dateOfBirth: json['date_of_birth'] ?? '',
      address: json['address'] ?? '',
      city: json['city'] ?? '',
      vehicleType: json['vehicle_type'] ?? '',
      vehicleBrand: json['vehicle_brand'] ?? '',
      vehicleModel: json['vehicle_model'] ?? '',
      vehicleYear: json['vehicle_year'] ?? '',
      vehicleColor: json['vehicle_color'] ?? '',
      vehicleNumber: json['vehicle_number'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "full_name": fullName,
      "email": email,
      "phone": phone,
      "cnic": cnic,
      "date_of_birth": dateOfBirth,
      "address": address,
      "city": city,
      "vehicle_type": vehicleType,
      "vehicle_brand": vehicleBrand,
      "vehicle_model": vehicleModel,
      "vehicle_year": vehicleYear,
      "vehicle_color": vehicleColor,
      "vehicle_number": vehicleNumber,
    };
  }

  bool get isPersonalInfoComplete =>
      fullName.isNotEmpty &&
      email.isNotEmpty &&
      phone.isNotEmpty &&
      cnic.isNotEmpty &&
      dateOfBirth.isNotEmpty &&
      address.isNotEmpty &&
      city.isNotEmpty;

  bool get isVehicleInfoComplete =>
      vehicleType.isNotEmpty &&
      vehicleBrand.isNotEmpty &&
      vehicleModel.isNotEmpty &&
      vehicleYear.isNotEmpty &&
      vehicleColor.isNotEmpty &&
      vehicleNumber.isNotEmpty;
}
