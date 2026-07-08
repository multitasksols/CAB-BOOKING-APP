import '../models/driver_profile_model.dart';

class DriverProfileService {
  Future<DriverProfileModel> getProfile() async {
    // Simulate API delay
    await Future.delayed(const Duration(seconds: 1));

    return const DriverProfileModel(
      id: "1",

      // Personal
      fullName: "Muhammad Ali",
      phone: "+92 300 1234567",
      email: "muhammadali@gmail.com",
      cnic: "35202-1234567-1",
      address: "Johar Town",
      city: "Lahore",
      profileImage: "",

      // Vehicle
      vehicleType: "Car",
      vehicleBrand: "Toyota",
      vehicleModel: "Corolla Altis",
      vehicleYear: "2022",
      vehicleColor: "White",
      vehicleNumber: "LEA-1234",

      // Driver Stats
      rating: 4.9,
      totalTrips: 348,
      todayEarning: 4850,
      walletBalance: 18650,

      // Documents
      licenseVerified: true,
      cnicVerified: true,
      vehicleVerified: true,
    );
  }

  Future<bool> updateProfile(DriverProfileModel profile) async {
    await Future.delayed(const Duration(seconds: 1));

    return true;
  }

  Future<bool> uploadProfileImage(String imagePath) async {
    await Future.delayed(const Duration(seconds: 1));

    return true;
  }
}
