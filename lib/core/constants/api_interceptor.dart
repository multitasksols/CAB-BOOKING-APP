import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cab_booking/user/features/auth/auth_provider.dart'; // adjust path if needed

/// Endpoints that must NOT get a token attached, and must NEVER trigger a
/// refresh loop (since one of them IS the refresh call itself).
const List<String> _authFreeEndpoints = [
  '/auth/login',
  '/auth/register',
  '/auth/refresh',
];

class ApiInterceptor extends Interceptor {
  final Ref ref;
  final Dio retryDio; // separate Dio instance used only to retry requests

  // Ensures concurrent 401s from multiple in-flight requests only trigger
  // ONE refresh call; everyone else awaits the same in-flight result.
  Completer<bool>? _refreshCompleter;

  ApiInterceptor(this.ref, this.retryDio);

  bool _isAuthFree(String path) =>
      _authFreeEndpoints.any((p) => path.contains(p));

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.headers["Accept"] = "application/json";
    options.headers["Content-Type"] = "application/json";

    if (!_isAuthFree(options.path)) {
      final token = ref.read(authProvider).token;
      if (token != null && token.isNotEmpty) {
        options.headers["Authorization"] = "Bearer $token";
      }
    }

    super.onRequest(options, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    final statusCode = err.response?.statusCode;
    final path = err.requestOptions.path;
    final alreadyRetried =
        err.requestOptions.extra['retried_after_refresh'] == true;

    final shouldAttemptRefresh =
        !_isAuthFree(path) &&
        (statusCode == 401 || statusCode == 403) &&
        !alreadyRetried;

    if (shouldAttemptRefresh) {
      debugPrint('🔄 Got $statusCode on $path — attempting token refresh...');

      final refreshed = await _refreshTokenOnce();

      if (refreshed) {
        try {
          final newToken = ref.read(authProvider).token;
          final retryOptions = err.requestOptions;
          retryOptions.headers['Authorization'] = 'Bearer $newToken';
          retryOptions.extra['retried_after_refresh'] = true;

          final retryResponse = await retryDio.fetch(retryOptions);
          return handler.resolve(retryResponse);
        } catch (e) {
          debugPrint('❌ Retry after refresh failed: $e');
          return handler.next(err);
        }
      } else {
        debugPrint('❌ Refresh failed — logging out.');
        await ref.read(authProvider.notifier).logout();
      }
    }

    super.onError(err, handler);
  }


  /// Guards against multiple simultaneous 401s all trying to refresh at once.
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
