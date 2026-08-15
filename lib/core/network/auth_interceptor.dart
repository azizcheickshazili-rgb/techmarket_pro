import 'package:dio/dio.dart';
import '../constants/api_constants.dart';
import '../storage/secure_storage_service.dart';

/// Intercepteur Dio responsable de :
///  1. Injecter automatiquement le Bearer token sur chaque requête sortante.
///  2. Détecter un 401 (token expiré), tenter un refresh via /auth/refresh,
///     puis rejouer la requête originale de façon transparente.
///  3. Si le refresh échoue lui-même, propager l'erreur pour forcer un
///     retour à l'écran de login (voir authStateProvider).
class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._secureStorage, this._dio);

  final SecureStorageService _secureStorage;
  final Dio _dio;

  bool _isRefreshing = false;

  @override
  Future<void> onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    final String? token = await _secureStorage.accessToken;
    if (token != null && !options.path.contains(ApiConstants.login)) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    final bool isUnauthorized = err.response?.statusCode == 401;
    final bool isAuthEndpoint = err.requestOptions.path.contains(ApiConstants.login) ||
        err.requestOptions.path.contains(ApiConstants.refreshToken);

    if (isUnauthorized && !isAuthEndpoint && !_isRefreshing) {
      _isRefreshing = true;
      try {
        final String? refreshToken = await _secureStorage.refreshToken;
        if (refreshToken == null) {
          _isRefreshing = false;
          return handler.next(err);
        }

        final Response<dynamic> refreshResponse = await _dio.post<dynamic>(
          ApiConstants.refreshToken,
          data: {'refreshToken': refreshToken, 'expiresInMins': 60},
        );

        final String newAccess = refreshResponse.data['accessToken'] as String;
        final String newRefresh = refreshResponse.data['refreshToken'] as String;
        await _secureStorage.saveTokens(accessToken: newAccess, refreshToken: newRefresh);

        // Rejoue la requête originale avec le nouveau token.
        final RequestOptions retryOptions = err.requestOptions;
        retryOptions.headers['Authorization'] = 'Bearer $newAccess';
        final Response<dynamic> retryResponse = await _dio.fetch<dynamic>(retryOptions);

        _isRefreshing = false;
        return handler.resolve(retryResponse);
      } catch (_) {
        _isRefreshing = false;
        await _secureStorage.clear();
        return handler.next(err);
      }
    }

    handler.next(err);
  }
}
