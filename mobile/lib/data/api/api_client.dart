import 'package:dio/dio.dart';

import '../../core/env.dart';
import 'token_storage.dart';

/// Thrown by [ApiClient] when a request fails after an attempted token
/// refresh (or refresh itself fails) — callers should treat this as "the
/// session is gone" and route back to login.
class UnauthenticatedException implements Exception {
  const UnauthenticatedException();
}

/// Thin wrapper around a friendly error message extracted from the
/// `{ error: { code, message } }` shape in API_CONTRACT.md.
class ApiException implements Exception {
  final String code;
  final String message;
  final int? statusCode;

  const ApiException({required this.code, required this.message, this.statusCode});

  @override
  String toString() => message;
}

/// Dio-based HTTP client wired to the MyRace backend. Attaches the bearer
/// access token to every request, and on a 401 attempts a single silent
/// refresh (via /auth/refresh) before retrying the original request once.
/// If the refresh also fails, tokens are cleared and [onSessionExpired] is
/// invoked so the app can route to the login screen.
class ApiClient {
  ApiClient({TokenStorage? storage, this.onSessionExpired})
      : tokenStorage = storage ?? TokenStorage() {
    dio = Dio(BaseOptions(
      baseUrl: Env.apiBaseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      headers: {'Content-Type': 'application/json'},
    ));

    // Separate, interceptor-free client used only for the refresh call
    // itself, so it never recurses into the 401 handler below.
    _refreshDio = Dio(BaseOptions(
      baseUrl: Env.apiBaseUrl,
      connectTimeout: const Duration(seconds: 15),
      headers: {'Content-Type': 'application/json'},
    ));

    dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        if (!_isAuthPath(options.path)) {
          final token = await tokenStorage.readAccessToken();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
        }
        handler.next(options);
      },
      onError: (error, handler) async {
        final status = error.response?.statusCode;
        final request = error.requestOptions;
        if (status == 401 && !_isAuthPath(request.path) && request.extra['retried'] != true) {
          final refreshed = await _tryRefresh();
          if (refreshed) {
            request.extra['retried'] = true;
            final token = await tokenStorage.readAccessToken();
            request.headers['Authorization'] = 'Bearer $token';
            try {
              final response = await dio.fetch(request);
              handler.resolve(response);
              return;
            } on DioException catch (e) {
              handler.next(e);
              return;
            }
          } else {
            await tokenStorage.clear();
            onSessionExpired?.call();
            handler.next(error);
            return;
          }
        }
        handler.next(error);
      },
    ));
  }

  late final Dio dio;
  late final Dio _refreshDio;
  final TokenStorage tokenStorage;
  final void Function()? onSessionExpired;

  Future<bool>? _refreshFuture;

  /// Public auth endpoints: no bearer token is attached, and a 401 from them
  /// never triggers a silent refresh. `/auth/me` is deliberately not listed —
  /// it requires the access token like any other authenticated endpoint.
  static const _publicAuthPaths = [
    '/auth/login',
    '/auth/register',
    '/auth/refresh',
    '/auth/logout',
  ];

  bool _isAuthPath(String path) => _publicAuthPaths.any(path.endsWith);

  /// Ensures only one refresh call happens at a time even if several
  /// requests 401 concurrently.
  Future<bool> _tryRefresh() {
    _refreshFuture ??= _refreshInternal().whenComplete(() => _refreshFuture = null);
    return _refreshFuture!;
  }

  Future<bool> _refreshInternal() async {
    final refreshToken = await tokenStorage.readRefreshToken();
    if (refreshToken == null) return false;
    try {
      final response = await _refreshDio.post(
        '/auth/refresh',
        data: {'refreshToken': refreshToken},
      );
      final data = response.data as Map<String, dynamic>;
      await tokenStorage.saveTokens(
        accessToken: data['accessToken'] as String,
        refreshToken: data['refreshToken'] as String,
      );
      return true;
    } on DioException {
      return false;
    }
  }

  /// Converts a caught [DioException] (or anything else) into a friendly
  /// [ApiException], falling back to a generic message when the backend
  /// didn't send the expected error envelope.
  static ApiException toApiException(Object error) {
    if (error is DioException) {
      final data = error.response?.data;
      if (data is Map && data['error'] is Map) {
        final err = data['error'] as Map;
        return ApiException(
          code: (err['code'] ?? 'UNKNOWN').toString(),
          message: (err['message'] ?? 'Something went wrong').toString(),
          statusCode: error.response?.statusCode,
        );
      }
      return ApiException(
        code: 'NETWORK_ERROR',
        message: switch (error.type) {
          DioExceptionType.connectionTimeout ||
          DioExceptionType.receiveTimeout ||
          DioExceptionType.sendTimeout =>
            'The connection timed out reaching ${Env.apiBaseUrl}. '
                'Check that the backend is running and reachable.',
          DioExceptionType.connectionError =>
            'Could not reach the server at ${Env.apiBaseUrl}. '
                'Is the backend running? (cd backend && npm run dev)',
          _ => error.message ?? 'Something went wrong',
        },
        statusCode: error.response?.statusCode,
      );
    }
    return ApiException(code: 'UNKNOWN', message: error.toString());
  }
}
