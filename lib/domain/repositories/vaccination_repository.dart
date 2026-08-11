import '../../data/models/vaccination/vaccination_model.dart';

abstract class VaccinationRepository {
  Future<void> ajouterVaccination(VaccinationModel vaccination);
  Future<List<VaccinationModel>> obtenirVaccinationsParAnimal(String idAnimal);
  Future<List<VaccinationModel>> obtenirVaccinationsNonSynchronisees();
  Future<void> marquerVaccinationSynchronisee(String idVaccination);
}