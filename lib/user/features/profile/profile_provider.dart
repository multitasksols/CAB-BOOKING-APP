import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'models/profile_model.dart';

final profileProvider = StateNotifierProvider<ProfileNotifier, ProfileModel>((
  ref,
) {
  return ProfileNotifier();
});

class ProfileNotifier extends StateNotifier<ProfileModel> {
  ProfileNotifier()
    : super(
        const ProfileModel(
          id: "1",
          name: "Muhammad Ali",
          phone: "+92 300 1234567",
          email: "ali@example.com",
          city: "Lahore",
          image: null,
        ),
      );

  void updateName(String value) {
    state = state.copyWith(name: value);
  }

  void updatePhone(String value) {
    state = state.copyWith(phone: value);
  }

  void updateEmail(String value) {
    state = state.copyWith(email: value);
  }

  void updateCity(String value) {
    state = state.copyWith(city: value);
  }

  void updateImage(String? value) {
    state = state.copyWith(image: value);
  }

  void updateProfile(ProfileModel profile) {
    state = profile;
  }

  void clearProfile() {
    state = const ProfileModel(
      id: "",
      name: "",
      phone: "",
      email: "",
      city: "",
      image: null,
    );
  }
}
