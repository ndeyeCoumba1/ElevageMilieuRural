import '../../repositories/vaccination_repository.dart';
import '../../../data/models/vaccination/vaccination_model.dart';

class AjouterVaccinationUseCase {
  final VaccinationRepository _repository;

  AjouterVaccinationUseCase(this._repository);

  Future<void> call(VaccinationModel vaccination) {
    return _repository.ajouterVaccination(vaccination);
  }
}