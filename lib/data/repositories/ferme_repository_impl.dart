import '../datasources/local/dao/ferme_dao.dart';
import '../../domain/repositories/ferme_repository.dart'; 
import '../models/ferme/ferme_model.dart';

//cette classe realise concretement le travail en appellant la base SQLite locale
class FermeRepositoryImpl implements FermeRepository {
  final FermeDao _fermeDao = FermeDao();

  @override
  Future<void> ajouterFerme(FermeModel ferme)  {
    return _fermeDao.insertFerme(ferme);
  }

  @override
  Future<List<FermeModel>> obtenirToutesLesFermes() {
    return  _fermeDao.recupererToutesLesFermes();
  }

  @override
  Future<List<FermeModel>> obtenirFermesParEleveur(String idEleveur){
    return _fermeDao.recupererFermesParEleveur(idEleveur);
  }

  @override
  Future<List<FermeModel>> obtenirFermesNonSynchronisees()  {
    return  _fermeDao.recupererFermesNonSynchronisees();
  }

  @override
  Future<void> marquerFermeSynchronisee(String idFerme) {
    return  _fermeDao.marquerFermeCommeSynchronisee(idFerme);

    
  }
}