import '../../../../core/utils/result.dart';
import '../repositories/auth_repository.dart';

class RegisterUseCase {
  const RegisterUseCase(this._repository);
  final AuthRepository _repository;

  Future<Result<void>> call({
    required String username,
    required String email,
    required String password,
    required String firstName,
    required String lastName,
  }) {
    return _repository.register(
      username: username,
      email: email,
      password: password,
      firstName: firstName,
      lastName: lastName,
    );
  }
}
