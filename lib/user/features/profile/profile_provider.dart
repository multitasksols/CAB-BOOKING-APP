import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';

import 'models/profile_model.dart';
import 'package:cab_booking/user/features/auth/auth_provider.dart'; // adjust path if needed
import 'package:cab_booking/user/features/auth/network/api_client.dart';

final profileProvider = StateNotifierProvider<ProfileNotifier, ProfileState>((
  ref,
) {
  // Only rebuild ProfileNotifier when these specific identity fields
  // change — NOT on every token refresh (which would otherwise wipe out
  // any in-progress local edits every ~15 minutes).
  final identity = ref.watch(
    authProvider.select(
      (auth) => (
        id: auth.userId,
        name: auth.userName,
        phone: auth.userPhone,
        email: auth.userEmail,
      ),
    ),
  );

  return ProfileNotifier(ref.read(apiClientProvider).dio)..seedFromAuth(
    ProfileModel(
      id: identity.id ?? '',
      name: identity.name ?? '',
      phone: identity.phone ?? '',
      email: identity.email ?? '',
      city: '', // not returned by the backend yet — stays local-only for now
      image: null,
    ),
  );
});

class ProfileState {
  final ProfileModel profile;
  final bool isLoading;
  final String? error;

  const ProfileState({
    required this.profile,
    this.isLoading = false,
    this.error,
  });

  ProfileState copyWith({
    ProfileModel? profile,
    bool? isLoading,
    String? error,
  }) {
    return ProfileState(
      profile: profile ?? this.profile,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class ProfileNotifier extends StateNotifier<ProfileState> {
  final Dio _dio;

  ProfileNotifier(this._dio)
    : super(
        const ProfileState(
          profile: ProfileModel(
            id: '',
            name: '',
            phone: '',
            email: '',
            city: '',
            image: null,
          ),
        ),
      );

  /// Seeds the initial values from the auth token (used at construction)
  /// so the UI has something to show before the network call finishes.
  void seedFromAuth(ProfileModel profile) {
    if (!mounted) return;
    state = state.copyWith(profile: profile);
  }

  Future<void> fetchProfile() async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      debugPrint('📤 [profile] GET /api/auth/profile');
      final response = await _dio.get('/api/auth/profile');

      debugPrint(
        '📥 [profile] status=${response.statusCode} body=${response.data}',
      );

      if (response.statusCode == 200 && response.data is Map) {
        final profile = ProfileModel.fromJson(response.data);
        state = state.copyWith(profile: profile, isLoading: false);
      } else {
        state = state.copyWith(
          isLoading: false,
          error: 'Could not load profile',
        );
      }
    } on DioException catch (e) {
      debugPrint(
        '❌ [profile] failed: ${e.response?.statusCode} — ${e.response?.data}',
      );
      state = state.copyWith(
        isLoading: false,
        error: e.response?.data?.toString() ?? e.message,
      );
    } catch (e) {
      debugPrint('❌ [profile] failed: $e');
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void updateName(String value) {
    state = state.copyWith(profile: state.profile.copyWith(name: value));
  }

  void updatePhone(String value) {
    state = state.copyWith(profile: state.profile.copyWith(phone: value));
  }

  void updateEmail(String value) {
    state = state.copyWith(profile: state.profile.copyWith(email: value));
  }

  void updateCity(String value) {
    state = state.copyWith(profile: state.profile.copyWith(city: value));
  }

  void updateImage(String? value) {
    state = state.copyWith(profile: state.profile.copyWith(image: value));
  }

  void updateProfile(ProfileModel profile) {
    state = state.copyWith(profile: profile);
  }

  Future<bool> saveProfileOnServer({
    String? newFullName,
    String? newPassword,
    String? localImagePath,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final Map<String, dynamic> dataMap = {};
      if (newFullName != null && newFullName.isNotEmpty) {
        dataMap['full_name'] = newFullName;
      }
      if (newPassword != null && newPassword.isNotEmpty) {
        dataMap['password'] = newPassword;
      }
      if (localImagePath != null && localImagePath.isNotEmpty) {
        dataMap['profile_image'] = await MultipartFile.fromFile(
          localImagePath,
          filename: localImagePath.split('/').last,
        );
      }

      final formData = FormData.fromMap(dataMap);

      debugPrint('📤 [profile] PUT /api/auth/profile');
      final response = await _dio.put(
        '/api/auth/profile',
        data: formData,
        options: Options(contentType: 'multipart/form-data'),
      );

      debugPrint(
        '📥 [profile] PUT status=${response.statusCode} body=${response.data}',
      );

      if (response.statusCode == 200 && response.data is Map) {
        final rawUser = response.data['user'];
        if (rawUser != null) {
          final profile = ProfileModel.fromJson(rawUser);
          state = state.copyWith(profile: profile, isLoading: false);
          return true;
        }
      }
      state = state.copyWith(isLoading: false, error: 'Failed to update profile');
      return false;
    } on DioException catch (e) {
      debugPrint(
        '❌ [profile] PUT failed: ${e.response?.statusCode} — ${e.response?.data}',
      );
      state = state.copyWith(
        isLoading: false,
        error: e.response?.data?.toString() ?? e.message,
      );
      return false;
    } catch (e) {
      debugPrint('❌ [profile] PUT failed: $e');
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  void clearProfile() {
    state = const ProfileState(
      profile: ProfileModel(
        id: "",
        name: "",
        phone: "",
        email: "",
        city: "",
        image: null,
      ),
    );
  }
}
