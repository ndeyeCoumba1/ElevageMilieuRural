import '../datasources/local/dao/user_dao.dart';
import '../models/users/user_model.dart';
import '../../domain/repositories/user_repository.dart';

class UserRepositoryImpl implements UserRepository {
  final UserDao _userDao = UserDao();

  @override
  Future<void> sauvegarderUtilisateurLocal(UserModel user) {
    return _userDao.insererUtilisateur(user);
  }

  @override
  Future<UserModel?> obtenirUtilisateurParTelephone(String telephone) {
    return _userDao.recupererParTelephone(telephone);
  }
}
