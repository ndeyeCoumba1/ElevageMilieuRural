import '../datasources/local/dao/naissance_dao.dart';
import '../models/naissance/naissance_model.dart';
import '../../domain/repositories/naissance_repository.dart';

class NaissanceRepositoryImpl implements NaissanceRepository {
  final NaissanceDao _naissanceDao = NaissanceDao();

  @override
  Future<void> ajouterNaissance(NaissanceModel naissance) {
    return _naissanceDao.insertNaissance(naissance);
  }

  @override
  Future<List<NaissanceModel>> obtenirNaissancesParFerme(String idFerme) {
    return _naissanceDao.recupererNaissancesParFerme(idFerme);
  }

  @override
  Future<List<NaissanceModel>> obtenirNaissancesNonSynchronisees() {
    return _naissanceDao.recupererNaissancesNonSynchronisees();
  }

  @override
  Future<void> marquerNaissanceSynchronisee(String idNaissance) {
    return _naissanceDao.marquerCommeSynchronise(idNaissance);
  }
}