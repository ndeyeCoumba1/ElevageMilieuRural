import '../../data/models/users/user_model.dart';

abstract class UserRepository {
  Future<void> sauvegarderUtilisateurLocal(UserModel user);
  Future<UserModel?> obtenirUtilisateurParTelephone(String telephone);
}