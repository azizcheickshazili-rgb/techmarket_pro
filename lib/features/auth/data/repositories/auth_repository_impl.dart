import 'package:fpdart/fpdart.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_datasource.dart';
import '../datasources/auth_remote_datasource.dart';
import '../models/user_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl({
    required AuthRemoteDataSource remote,
    required AuthLocalDataSource local,
    required NetworkInfo networkInfo,
  })  : _remote = remote,
        _local = local,
        _networkInfo = networkInfo;

  final AuthRemoteDataSource _remote;
  final AuthLocalDataSource _local;
  final NetworkInfo _networkInfo;

  @override
  Future<Result<User>> login({required String username, required String password}) async {
    if (!await _networkInfo.isConnected) {
      return const Left(NetworkFailure('Connexion internet requise pour se connecter.'));
    }
    try {
      final (UserModel user, String access, String refresh) =
          await _remote.login(username: username, password: password);
      await _local.saveTokens(accessToken: access, refreshToken: refresh);
      await _local.cacheUser(user);
      return Right(user);
    } on AuthException catch (e) {
      return Left(AuthFailure(e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure('Connexion impossible: $e'));
    }
  }

  @override
  Future<Result<void>> register({
    required String username,
    required String email,
    required String password,
    required String firstName,
    required String lastName,
  }) async {
    if (!await _networkInfo.isConnected) {
      return const Left(NetworkFailure('Connexion internet requise pour s\'inscrire.'));
    }
    try {
      await _remote.register(
        username: username,
        email: email,
        password: password,
        firstName: firstName,
        lastName: lastName,
      );
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure('Inscription impossible: $e'));
    }
  }

  @override
  Future<Result<void>> logout() async {
    try {
      await _local.clearSession();
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure('Déconnexion impossible: $e'));
    }
  }

  @override
  Future<Result<User>> currentUser() async {
    if (await _networkInfo.isConnected) {
      try {
        final UserModel user = await _remote.me();
        await _local.cacheUser(user);
        return Right(user);
      } on UnauthorizedException catch (e) {
        return Left(UnauthorizedFailure(e.message));
      } on ServerException catch (e) {
        return Left(ServerFailure(e.message));
      } catch (_) {
        // Repli sur le cache si l'appel réseau échoue pour une autre raison.
      }
    }
    final UserModel? cached = await _local.getCachedUser();
    if (cached != null) return Right(cached);
    return const Left(CacheFailure('Aucun profil en cache.'));
  }

  @override
  Future<bool> isLoggedIn() => _local.hasValidSession();
}
