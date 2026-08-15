import '../../../../core/utils/result.dart';
import '../entities/user.dart';
import '../repositories/auth_repository.dart';

/// Use case = une action métier unique, testable indépendamment de l'UI
/// et de l'implémentation réseau. Reçoit ses dépendances par injection.
class LoginUseCase {
  const LoginUseCase(this._repository);
  final AuthRepository _repository;

  Future<Result<User>> call({required String username, required String password}) {
    return _repository.login(username: username, password: password);
  }
}
