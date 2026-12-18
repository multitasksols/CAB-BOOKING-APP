import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import 'package:cab_booking/user/features/auth/auth_provider.dart';
import 'package:cab_booking/core/navigation/navigator_key.dart';
import 'package:cab_booking/role_selection_screen.dart';

const String kBaseUrl = 'https://sydneysilvertaxicabs.com.au';

/// Endpoints that must NOT have the interceptor attach a token or trigger
/// a refresh loop (public routes, or the refresh call itself).
const List<String> _authFreeEndpoints = [
  '/api/auth/login',
  '/api/auth/register',
  '/api/auth/refresh',
];

class ApiClient {
  final Ref ref;
  final Dio dio = Dio(BaseOptions(baseUrl: kBaseUrl));

  // Guards concurrent 401s from all triggering their own refresh call.
  Completer<bool>? _refreshCompleter;

  ApiClient(this.ref) {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final isAuthFree = _authFreeEndpoints.any(
            (path) => options.path.contains(path),
          );
          if (!isAuthFree) {
            final token = ref.read(authProvider).token;
            if (token != null && token.isNotEmpty) {
              options.headers['Authorization'] = 'Bearer $token';
            }
          }
          handler.next(options);
        },
        onError: (error, handler) async {
          final statusCode = error.response?.statusCode;
          final isAuthFree = _authFreeEndpoints.any(
            (path) => error.requestOptions.path.contains(path),
          );
          final alreadyRetried =
              error.requestOptions.extra['retried_after_refresh'] == true;

          if (!isAuthFree &&
              (statusCode == 401 || statusCode == 403) &&
              !alreadyRetried) {
            debugPrint('🔄 Got $statusCode — attempting token refresh...');

            final refreshed = await _refreshTokenOnce();

            if (refreshed) {
              try {
                final newToken = ref.read(authProvider).token;
                final retryOptions = error.requestOptions;
                retryOptions.headers['Authorization'] = 'Bearer $newToken';
                retryOptions.extra['retried_after_refresh'] = true;

                final retryResponse = await dio.fetch(retryOptions);
                return handler.resolve(retryResponse);
              } catch (e) {
                debugPrint('❌ Retry after refresh failed: $e');
                return handler.next(error);
              }
            } else {
              debugPrint('❌ Refresh failed — logging out.');
              await ref.read(authProvider.notifier).logout();
              final navState = navigatorKey.currentState;
              if (navState != null) {
                navState.pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const RoleSelectionScreen()),
                  (route) => false,
                );
              }
            }
          }

          handler.next(error);
        },
      ),
    );
  }

  /// Ensures only ONE refresh call happens even if several requests 401 at
  /// the same time — everyone else just awaits the same in-flight result.
  Future<bool> _refreshTokenOnce() async {
    if (_refreshCompleter != null) {
      return _refreshCompleter!.future;
    }

    _refreshCompleter = Completer<bool>();
    final success = await ref.read(authProvider.notifier).refreshSession();
    _refreshCompleter!.complete(success);
    _refreshCompleter = null;
    return success;
  }
}

final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient(ref);
});
