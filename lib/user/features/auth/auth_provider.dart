// lib/user/features/auth/auth_provider.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cab_booking/user/features/notifications/services/firebase_messaging_service.dart';

enum AuthStatus { checking, unauthenticated, authenticated }

class AuthState {
  final AuthStatus status;
  final String? token;
  final String? refreshToken;
  final String? userId;
  final String? userName;
  final String? userPhone;
  final String? userEmail;
  final String? userRole;
  final String? errorMessage;

  AuthState({
    this.status = AuthStatus.checking,
    this.token,
    this.refreshToken,
    this.userId,
    this.userName,
    this.userPhone,
    this.userEmail,
    this.userRole,
    this.errorMessage,
  });

  AuthState copyWith({
    AuthStatus? status,
    String? token,
    String? refreshToken,
    String? userId,
    String? userName,
    String? userPhone,
    String? userEmail,
    String? userRole,
    String? errorMessage,
  }) {
    return AuthState(
      status: status ?? this.status,
      token: token ?? this.token,
      refreshToken: refreshToken ?? this.refreshToken,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      userPhone: userPhone ?? this.userPhone,
      userEmail: userEmail ?? this.userEmail,
      userRole: userRole ?? this.userRole,
      errorMessage: errorMessage,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  static const String _tokenKey = 'auth_token';
  static const String _refreshTokenKey = 'auth_refresh_token';
  static const String _userIdKey = 'auth_user_id';
  static const String _userNameKey = 'auth_user_name';
  static const String _userPhoneKey = 'auth_user_phone';
  static const String _userEmailKey = 'auth_user_email';
  static const String _userRoleKey = 'auth_user_role';

  // Needed so we can go through firebaseMessagingServiceProvider instead of
  // the bare FirebaseMessagingService.instance singleton. Calling the
  // singleton directly skips the provider's attachRef(ref) step entirely,
  // which is why FCM tokens were never reaching the backend and foreground
  // pushes never updated the UI — the service's internal `_ref` stayed
  // null for the whole app lifetime.
  final Ref _ref;

  AuthNotifier(this._ref) : super(AuthState()) {
    checkSavedToken();
  }

  final Dio _dio = Dio(
    BaseOptions(
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ),
  );

  Future<void> checkSavedToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedToken = prefs.getString(_tokenKey);
      final savedRefreshToken = prefs.getString(_refreshTokenKey);
      final savedUserId = prefs.getString(_userIdKey);
      final savedUserName = prefs.getString(_userNameKey);
      final savedUserPhone = prefs.getString(_userPhoneKey);
      final savedUserEmail = prefs.getString(_userEmailKey);
      final savedUserRole = prefs.getString(_userRoleKey);

      if (savedToken != null && savedToken.isNotEmpty) {
        debugPrint('✅ Restored saved auth token from disk');
        state = AuthState(
          status: AuthStatus.authenticated,
          token: savedToken,
          refreshToken: savedRefreshToken,
          userId: savedUserId,
          userName: savedUserName,
          userPhone: savedUserPhone,
          userEmail: savedUserEmail,
          userRole: savedUserRole,
        );

        // The user was already logged in from a previous app launch —
        // still need to (re)register this device's FCM token and attach
        // the foreground listener, since setupInteractions() only runs
        // from register()/login() otherwise.
        _registerPushNotifications(savedToken);
      } else {
        state = AuthState(status: AuthStatus.unauthenticated);
      }
    } catch (e) {
      debugPrint('❌ Error reading saved token: $e');
      state = AuthState(status: AuthStatus.unauthenticated);
    }
  }

  /// Routes through firebaseMessagingServiceProvider (NOT
  /// FirebaseMessagingService.instance directly) so the provider's
  /// attachRef(ref) actually runs and the service's internal `_ref` is
  /// non-null. Without this indirection, token registration and the
  /// foreground onMessage listener silently no-op forever.
  void _registerPushNotifications(String authToken) {
    unawaited(
      _ref.read(firebaseMessagingServiceProvider).setupInteractions(authToken),
    );
  }

  Future<void> _saveSession({
    required String token,
    String? refreshToken,
    String? userId,
    String? userName,
    String? userPhone,
    String? userEmail,
    String? userRole,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
    if (refreshToken != null) {
      await prefs.setString(_refreshTokenKey, refreshToken);
    }
    if (userId != null) await prefs.setString(_userIdKey, userId);
    if (userName != null) await prefs.setString(_userNameKey, userName);
    if (userPhone != null) await prefs.setString(_userPhoneKey, userPhone);
    if (userEmail != null) await prefs.setString(_userEmailKey, userEmail);
    if (userRole != null) await prefs.setString(_userRoleKey, userRole);
  }

  Future<void> _clearTokens() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_refreshTokenKey);
    await prefs.remove(_userIdKey);
    await prefs.remove(_userNameKey);
    await prefs.remove(_userPhoneKey);
    await prefs.remove(_userEmailKey);
    await prefs.remove(_userRoleKey);
  }

  /// Pulls id/full_name/phone_number/email/role out of the `user` object that
  /// login, register, and refresh all return.
  Map<String, String?> _extractUser(dynamic data) {
    if (data is! Map) return {};
    final user = data['user'];
    if (user is! Map) return {};
    return {
      'id': user['id']?.toString(),
      'name': user['full_name']?.toString() ?? user['name']?.toString(),
      'phone': user['phone_number']?.toString() ?? user['phone']?.toString(),
      'email': user['email']?.toString(),
      'role': user['role']?.toString(),
    };
  }

  /// Tries every common location/key the backend might use for the auth
  /// token so a 200 response always transitions the app to authenticated.
  String? _extractToken(dynamic data) {
    if (data is! Map) return null;

    const candidates = [
      'token',
      'accessToken',
      'access_token',
      'authToken',
      'jwt',
      'idToken',
    ];

    for (final key in candidates) {
      final value = data[key];
      if (value is String && value.isNotEmpty) return value;
    }

    // Some backends nest the token under a `data` or `result` wrapper.
    for (final wrapperKey in ['data', 'result', 'session', 'auth']) {
      final wrapper = data[wrapperKey];
      if (wrapper is Map) {
        for (final key in candidates) {
          final value = wrapper[key];
          if (value is String && value.isNotEmpty) return value;
        }
      }
    }

    return null;
  }

  String? _extractRefreshToken(dynamic data) {
    if (data is! Map) return null;
    const candidates = ['refreshToken', 'refresh_token', 'refresh'];
    for (final key in candidates) {
      final value = data[key];
      if (value is String && value.isNotEmpty) return value;
    }
    final wrapper = data['data'];
    if (wrapper is Map) {
      for (final key in candidates) {
        final value = wrapper[key];
        if (value is String && value.isNotEmpty) return value;
      }
    }
    return null;
  }

  Future<bool> register(
    String fullName,
    String email,
    String phoneNumber,
    String password,
  ) async {
    state = state.copyWith(errorMessage: null);

    try {
      debugPrint(
        '📤 [register] request: full_name=$fullName email=$email phone=$phoneNumber',
      );
      final response = await _dio.post(
        'https://sydneysilvertaxicabs.com.au/api/auth/register',
        data: {
          'full_name': fullName,
          'name': fullName,
          'email': email,
          'phone_number': phoneNumber,
          'phone': phoneNumber,
          'password': password,
          'role': 'PASSENGER',
        },
      );

      debugPrint(
        '📥 [register] status=${response.statusCode} body=${response.data}',
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        String? token;
        String? refreshToken;

        if (data is Map) {
          token = _extractToken(data);
          refreshToken = _extractRefreshToken(data);
        } else if (data is List && data.isNotEmpty) {
          token = _extractToken(data[0]);
          refreshToken = _extractRefreshToken(data[0]);
        }

        debugPrint('🔑 [register] tokenExtracted=${token != null}');

        if (token != null) {
          final userInfo = _extractUser(data);
          await _saveSession(
            token: token,
            refreshToken: refreshToken,
            userId: userInfo['id'],
            userName: userInfo['name'],
            userPhone: userInfo['phone'],
            userEmail: userInfo['email'],
            userRole: userInfo['role'],
          );
          state = AuthState(
            status: AuthStatus.authenticated,
            token: token,
            refreshToken: refreshToken,
            userId: userInfo['id'],
            userName: userInfo['name'],
            userPhone: userInfo['phone'],
            userEmail: userInfo['email'],
            userRole: userInfo['role'],
          );
          // Register this device's FCM token with the backend for push.
          _registerPushNotifications(token);
          return true;
        }
      }

      state = state.copyWith(
        status: AuthStatus.unauthenticated,
        errorMessage: 'Invalid registration response',
      );
      return false;
    } catch (e) {
      debugPrint('❌ [register] failed: $e');
      if (e is DioException) {
        debugPrint(
          '❌ [register] status=${e.response?.statusCode} body=${e.response?.data}',
        );
      }
      state = state.copyWith(
        status: AuthStatus.unauthenticated,
        errorMessage: _extractErrorMessage(e, fallback: 'Registration failed'),
      );
      return false;
    }
  }

  Future<bool> login(String email, String password, {String? expectedRole}) async {
    state = state.copyWith(errorMessage: null);

    try {
      debugPrint('📤 [login] request: identifier=$email expectedRole=$expectedRole');
      final response = await _dio.post(
        'https://sydneysilvertaxicabs.com.au/api/auth/login',
        data: {'identifier': email, 'password': password},
      );

      debugPrint(
        '📥 [login] status=${response.statusCode} body=${response.data}',
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        String? token;
        String? refreshToken;

        if (data is Map) {
          token = _extractToken(data);
          refreshToken = _extractRefreshToken(data);
        } else if (data is List && data.isNotEmpty) {
          token = _extractToken(data[0]);
          refreshToken = _extractRefreshToken(data[0]);
        }

        debugPrint('🔑 [login] tokenExtracted=${token != null}');

        if (token != null) {
          final userInfo = _extractUser(data);
          final returnedRole = userInfo['role']?.toUpperCase();

          if (expectedRole != null) {
            final target = expectedRole.toUpperCase();
            final actual = (returnedRole ?? '').toUpperCase();
            bool isCompatible = true;
            if (target == 'DRIVER') {
              isCompatible = actual == 'DRIVER' || actual == 'CAPTAIN';
            } else {
              isCompatible = actual != 'DRIVER' && actual != 'CAPTAIN';
            }

            if (!isCompatible) {
              const msg = 'Incorrect email or password.';
              debugPrint('🛑 Role Mismatch! Expected $target but backend returned $actual.');
              state = state.copyWith(
                status: AuthStatus.unauthenticated,
                errorMessage: msg,
              );
              return false;
            }
          }

          await _saveSession(
            token: token,
            refreshToken: refreshToken,
            userId: userInfo['id'],
            userName: userInfo['name'],
            userPhone: userInfo['phone'],
            userEmail: userInfo['email'],
            userRole: userInfo['role'],
          );
          state = AuthState(
            status: AuthStatus.authenticated,
            token: token,
            refreshToken: refreshToken,
            userId: userInfo['id'],
            userName: userInfo['name'],
            userPhone: userInfo['phone'],
            userEmail: userInfo['email'],
            userRole: userInfo['role'],
          );
          // Register this device's FCM token with the backend for push.
          _registerPushNotifications(token);
          return true;
        }
      }

      state = state.copyWith(
        status: AuthStatus.unauthenticated,
        errorMessage: 'Invalid response format',
      );
      return false;
    } catch (e) {
      debugPrint('=== LOGIN FAILURE ===');
      if (e is DioException) {
        debugPrint('Status Code: ${e.response?.statusCode}');
        debugPrint('Server Raw Body: ${e.response?.data}');
      }
      state = state.copyWith(
        status: AuthStatus.unauthenticated,
        errorMessage: _extractErrorMessage(e, fallback: 'Login failed'),
      );
      return false;
    }
  }

  Future<bool> refreshSession() async {
    final currentRefreshToken = state.refreshToken;
    if (currentRefreshToken == null || currentRefreshToken.isEmpty) {
      debugPrint('❌ No refresh token available — cannot refresh session.');
      return false;
    }

    try {
      final response = await _dio.post(
        'https://sydneysilvertaxicabs.com.au/api/auth/refresh',
        data: {'refreshToken': currentRefreshToken},
      );

      if (response.statusCode == 200 && response.data is Map) {
        final data = response.data as Map<String, dynamic>;
        final newToken = data['token'] as String?;
        final newRefreshToken = data['refreshToken'] as String?;

        if (newToken != null) {
          final userInfo = _extractUser(data);
          await _saveSession(
            token: newToken,
            refreshToken: newRefreshToken,
            userId: userInfo['id'] ?? state.userId,
            userName: userInfo['name'] ?? state.userName,
            userPhone: userInfo['phone'] ?? state.userPhone,
            userEmail: userInfo['email'] ?? state.userEmail,
          );
          state = state.copyWith(
            status: AuthStatus.authenticated,
            token: newToken,
            refreshToken: newRefreshToken ?? currentRefreshToken,
            userId: userInfo['id'] ?? state.userId,
            userName: userInfo['name'] ?? state.userName,
            userPhone: userInfo['phone'] ?? state.userPhone,
            userEmail: userInfo['email'] ?? state.userEmail,
          );
          debugPrint('✅ Session refreshed successfully.');
          return true;
        }
      }

      debugPrint('❌ Refresh response missing token.');
      return false;
    } catch (e) {
      if (e is DioException) {
        debugPrint(
          '❌ Refresh call failed: ${e.response?.statusCode} — ${e.response?.data}',
        );
      } else {
        debugPrint('❌ Refresh call failed: $e');
      }
      return false;
    }
  }

  Future<void> logout() async {
    try {
      await _ref.read(firebaseMessagingServiceProvider).unregisterToken();
    } catch (e) {
      debugPrint('⚠️ Error unregistering FCM token on logout: $e');
    }
    await _clearTokens();
    state = AuthState(status: AuthStatus.unauthenticated);
  }

  /// Calls the backend to change the signed-in user's password.
  /// Returns true when the server accepts the change.
  Future<bool> requestOtp(String email) async {
    try {
      final response = await _dio.post(
        'https://sydneysilvertaxicabs.com.au/api/auth/forgot-password',
        data: {'email': email},
      );
      return response.statusCode == 200;
    } catch (e) {
      debugPrint('❌ [requestOtp] Failed: $e');
      return false;
    }
  }

  Future<String?> verifyOtp(String email, String otp) async {
    try {
      final response = await _dio.post(
        'https://sydneysilvertaxicabs.com.au/api/auth/verify-reset-otp',
        data: {'email': email, 'otp': otp},
      );
      if (response.statusCode == 200) {
        final data = response.data;
        if (data is Map && data['resetToken'] != null) {
          return data['resetToken'] as String;
        }
      }
      return null;
    } catch (e) {
      debugPrint('❌ [verifyOtp] Failed: $e');
      return null;
    }
  }

  Future<bool> resetPassword(String resetToken, String newPassword) async {
    try {
      final response = await _dio.post(
        'https://sydneysilvertaxicabs.com.au/api/auth/reset-password',
        data: {
          'resetToken': resetToken,
          'newPassword': newPassword,
        },
      );
      return response.statusCode == 200;
    } catch (e) {
      debugPrint('❌ [resetPassword] Failed: $e');
      return false;
    }
  }

  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final token = state.token;
    if (token == null || token.isEmpty) return false;

    try {
      final response = await _dio.post(
        'https://sydneysilvertaxicabs.com.au/api/auth/change-password',
        data: {'currentPassword': currentPassword, 'newPassword': newPassword},
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      debugPrint('❌ Change password failed: $e');
      return false;
    }
  }

  /// Calls the backend to permanently delete the signed-in user's account.
  /// Returns true when the server confirms deletion.
  Future<bool> deleteAccount() async {
    final token = state.token;
    if (token == null || token.isEmpty) return false;

    try {
      final response = await _dio.delete(
        'https://sydneysilvertaxicabs.com.au/api/auth/delete-account',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      return response.statusCode == 200 ||
          response.statusCode == 201 ||
          response.statusCode == 204;
    } catch (e) {
      debugPrint('❌ Delete account failed: $e');
      return false;
    }
  }

  String _extractErrorMessage(Object e, {required String fallback}) {
    if (e is DioException) {
      final data = e.response?.data;
      if (data is Map) {
        final details = data['details'];
        if (details is List && details.isNotEmpty && details[0] is Map) {
          final firstDetail = details[0] as Map;
          if (firstDetail['message'] != null) {
            return firstDetail['message'].toString();
          }
        }
        if (data['error'] != null) return data['error'].toString();
        if (data['message'] != null) return data['message'].toString();
      } else if (data is List && data.isNotEmpty) {
        return data[0].toString();
      } else if (data != null) {
        return data.toString();
      }
      return e.message ?? 'Network error';
    }
    return e.toString();
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref);
});
