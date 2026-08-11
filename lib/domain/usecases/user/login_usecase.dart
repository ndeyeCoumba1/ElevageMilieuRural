import '../../repositories/user_repository.dart';
import '../../../data/models/users/user_model.dart';

class LoginUseCase {
  final UserRepository _repository;

  LoginUseCase(this._repository);

  // Vérifie si l'utilisateur existe dans notre base SQLite locale
  // et si son mot de passe correspond.
  // (Plus tard, nous modifierons cette méthode pour se connecter en ligne via FastAPI
  // et enregistrer ensuite l'utilisateur dans SQLite si la connexion réussit).
  Future<UserModel?> call(String email, String password) async {
    final utilisateur = await _repository.obtenirUtilisateurParEmail(email);
    
    if (utilisateur != null && utilisateur.passwordHash == password) {
      return utilisateur;
    }
    return null; // Connexion échouée
  }
}