import 'package:dio/dio.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../models/user_model.dart';

abstract class AuthRemoteDataSource {
  /// Retourne (user, accessToken, refreshToken).
  Future<(UserModel, String, String)> login({required String username, required String password});
  Future<void> register({
    required String username,
    required String email,
    required String password,
    required String firstName,
    required String lastName,
  });
  Future<UserModel> me();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  const AuthRemoteDataSourceImpl(this._dio);
  final Dio _dio;

  @override
  Future<(UserModel, String, String)> login({required String username, required String password}) async {
    try {
      final Response<dynamic> response = await _dio.post<dynamic>(
        ApiConstants.login,
        data: {'username': username, 'password': password, 'expiresInMins': 60},
      );
      final Map<String, dynamic> data = response.data as Map<String, dynamic>;
      final UserModel user = UserModel.fromJson(data);
      return (user, data['accessToken'] as String, data['refreshToken'] as String);
    } on DioException catch (e) {
      if (e.response?.statusCode == 400 || e.response?.statusCode == 401) {
        throw const AuthException('Nom d\'utilisateur ou mot de passe incorrect.');
      }
      throw ServerException(e.message ?? 'Erreur serveur', statusCode: e.response?.statusCode);
    }
  }

  @override
  Future<void> register({
    required String username,
    required String email,
    required String password,
    required String firstName,
    required String lastName,
  }) async {
    try {
      // NB : DummyJSON simule la création (POST /users/add) sans persister
      // réellement ni renvoyer de JWT pour ce nouvel utilisateur — limitation
      // connue de cette API publique de test, documentée dans le README.
      await _dio.post<dynamic>(
        ApiConstants.register,
        data: {
          'username': username,
          'email': email,
          'password': password,
          'firstName': firstName,
          'lastName': lastName,
        },
      );
    } on DioException catch (e) {
      throw ServerException(e.message ?? 'Inscription impossible', statusCode: e.response?.statusCode);
    }
  }

  @override
  Future<UserModel> me() async {
    try {
      final Response<dynamic> response = await _dio.get<dynamic>(ApiConstants.me);
      return UserModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        throw const UnauthorizedException('Session expirée.');
      }
      throw ServerException(e.message ?? 'Erreur serveur', statusCode: e.response?.statusCode);
    }
  }
}
