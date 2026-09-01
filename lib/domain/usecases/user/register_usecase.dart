import '../../repositories/user_repository.dart';
import '../../../data/models/users/user_model.dart';

class RegisterUseCase {
  final UserRepository _repository;

  RegisterUseCase(this._repository);

  Future<void> call(UserModel user) {
    return _repository.sauvegarderUtilisateurLocal(user);
  }
}
