import 'package:fpdart/fpdart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:techmarket_pro/core/error/exceptions.dart';
import 'package:techmarket_pro/core/error/failures.dart';
import 'package:techmarket_pro/core/network/network_info.dart';
import 'package:techmarket_pro/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:techmarket_pro/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:techmarket_pro/features/auth/data/models/user_model.dart';
import 'package:techmarket_pro/features/auth/data/repositories/auth_repository_impl.dart';

class MockAuthRemoteDataSource extends Mock implements AuthRemoteDataSource {}

class MockAuthLocalDataSource extends Mock implements AuthLocalDataSource {}

class MockNetworkInfo extends Mock implements NetworkInfo {}

void main() {
  late AuthRepositoryImpl repository;
  late MockAuthRemoteDataSource remote;
  late MockAuthLocalDataSource local;
  late MockNetworkInfo networkInfo;

  const UserModel tUser = UserModel(
    id: 1,
    username: 'emilys',
    email: 'emily@example.com',
    firstName: 'Emily',
    lastName: 'Smith',
  );

  setUpAll(() {
    // Requis par mocktail dès qu'on utilise any() sur un paramètre de type
    // non primitif (ici UserModel dans local.cacheUser(any())).
    registerFallbackValue(tUser);
  });

  setUp(() {
    remote = MockAuthRemoteDataSource();
    local = MockAuthLocalDataSource();
    networkInfo = MockNetworkInfo();
    repository = AuthRepositoryImpl(remote: remote, local: local, networkInfo: networkInfo);
  });

  group('login', () {
    test('retourne l\'utilisateur (Right) et sauvegarde les tokens en cas de succès', () async {
      when(() => networkInfo.isConnected).thenAnswer((_) async => true);
      when(() => remote.login(username: 'emilys', password: 'emilyspass'))
          .thenAnswer((_) async => (tUser, 'access123', 'refresh123'));
      when(() => local.saveTokens(accessToken: any(named: 'accessToken'), refreshToken: any(named: 'refreshToken')))
          .thenAnswer((_) async {});
      when(() => local.cacheUser(any())).thenAnswer((_) async {});

      final result = await repository.login(username: 'emilys', password: 'emilyspass');

      result.match(
        (failure) => fail('devait retourner Right(user), a retourné Left(${failure.message})'),
        (user) => expect(user, tUser),
      );
      verify(() => local.saveTokens(accessToken: 'access123', refreshToken: 'refresh123')).called(1);
    });

    test('retourne AuthFailure (Left) sur identifiants invalides', () async {
      when(() => networkInfo.isConnected).thenAnswer((_) async => true);
      when(() => remote.login(username: any(named: 'username'), password: any(named: 'password')))
          .thenThrow(const AuthException('Identifiants invalides'));

      final result = await repository.login(username: 'x', password: 'y');

      result.match(
        (failure) => expect(failure, isA<AuthFailure>()),
        (_) => fail('devait retourner un Left(AuthFailure)'),
      );
    });

    test('retourne NetworkFailure (Left) sans appeler l\'API si hors-ligne', () async {
      when(() => networkInfo.isConnected).thenAnswer((_) async => false);

      final result = await repository.login(username: 'emilys', password: 'emilyspass');

      result.match(
        (failure) => expect(failure, isA<NetworkFailure>()),
        (_) => fail('devait retourner un Left(NetworkFailure)'),
      );
      verifyNever(() => remote.login(username: any(named: 'username'), password: any(named: 'password')));
    });
  });

  group('logout', () {
    test('efface la session locale et retourne Right(null)', () async {
      when(() => local.clearSession()).thenAnswer((_) async {});

      final result = await repository.logout();

      expect(result, const Right<Failure, void>(null));
      verify(() => local.clearSession()).called(1);
    });
  });
}
