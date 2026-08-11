import '../../repositories/vaccination_repository.dart';
import '../../../data/models/vaccination/vaccination_model.dart';

class ObtenirVaccinationsUseCase {
  final VaccinationRepository _repository;

  ObtenirVaccinationsUseCase(this._repository);

  Future<List<VaccinationModel>> call(String idAnimal) {
    return _repository.obtenirVaccinationsParAnimal(idAnimal);
  }
}