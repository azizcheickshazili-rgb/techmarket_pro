import 'package:dio/dio.dart';
import '../constants/api_constants.dart';
import '../storage/secure_storage_service.dart';
import 'auth_interceptor.dart';

/// Fournit une instance Dio unique, préconfigurée avec :
/// - base URL / timeouts,
/// - injection automatique du token + refresh transparent (AuthInterceptor),
/// - log des requêtes en mode debug.
class DioClient {
  factory DioClient(SecureStorageService secureStorage) {
    final Dio dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: ApiConstants.connectTimeout,
        receiveTimeout: ApiConstants.receiveTimeout,
        headers: {'Content-Type': 'application/json'},
      ),
    );
    dio.interceptors.add(AuthInterceptor(secureStorage, dio));
    dio.interceptors.add(
      LogInterceptor(requestBody: false, responseBody: false, error: true),
    );
    return DioClient._internal(dio);
  }

  DioClient._internal(this.dio);

  final Dio dio;
}
