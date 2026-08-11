import '../datasources/local/dao/vaccination_dao.dart';
import '../models/vaccination/vaccination_model.dart';
import '../../domain/repositories/vaccination_repository.dart';

class VaccinationRepositoryImpl implements VaccinationRepository {
  final VaccinationDao _vaccinationDao = VaccinationDao();

  @override
  Future<void> ajouterVaccination(VaccinationModel vaccination) {
    return _vaccinationDao.insertVaccination(vaccination);
  }

  @override
  Future<List<VaccinationModel>> obtenirVaccinationsParAnimal(String idAnimal) {
    return _vaccinationDao.recupererVaccinationsParAnimal(idAnimal);
  }

  @override
  Future<List<VaccinationModel>> obtenirVaccinationsNonSynchronisees() {
    return _vaccinationDao.recupererVaccinationsNonSynchronisees();
  }

  @override
  Future<void> marquerVaccinationSynchronisee(String idVaccination) {
    return _vaccinationDao.marquerCommeSynchronise(idVaccination);
  }
}