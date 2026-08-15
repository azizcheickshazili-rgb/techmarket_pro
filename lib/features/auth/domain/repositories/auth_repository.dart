import '../../../../core/utils/result.dart';
import '../entities/user.dart';

abstract class AuthRepository {
  Future<Result<User>> login({required String username, required String password});
  Future<Result<void>> register({
    required String username,
    required String email,
    required String password,
    required String firstName,
    required String lastName,
  });
  Future<Result<void>> logout();
  Future<Result<User>> currentUser();
  Future<bool> isLoggedIn();
}
