import '../../repositories/user_repository.dart';
import '../../../data/models/users/user_model.dart';

class LoginUseCase {
  final UserRepository _repository;

  LoginUseCase(this._repository);

  Future<UserModel?> call(String telephone, String codePin) async {
    final utilisateur = await _repository.obtenirUtilisateurParTelephone(telephone);
    
    if (utilisateur != null && utilisateur.passwordHash == codePin) {
      return utilisateur;
    }
    return null;
  }
}