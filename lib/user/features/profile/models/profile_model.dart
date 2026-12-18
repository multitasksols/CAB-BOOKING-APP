class ProfileModel {
  final String id;
  final String name;
  final String phone;
  final String email;
  final String city;
  final String? image;

  const ProfileModel({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
    required this.city,
    this.image,
  });

  ProfileModel copyWith({
    String? id,
    String? name,
    String? phone,
    String? email,
    String? city,
    String? image,
  }) {
    return ProfileModel(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      city: city ?? this.city,
      image: image ?? this.image,
    );
  }

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    return ProfileModel(
      id: json['id']?.toString() ?? '',
      name: json['full_name'] ?? json['name'] ?? '',
      phone: json['phone_number'] ?? json['phone'] ?? '',
      email: json['email'] ?? '',
      city: json['city'] ?? '',
      image: json['profile_image_url'] ?? json['image'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'email': email,
      'city': city,
      'image': image,
    };
  }
}
