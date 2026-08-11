import '../../repositories/animal_repository.dart';

class MettreAJourStatusSanteUseCase {
  final AnimalRepository _repository;

  MettreAJourStatusSanteUseCase(this._repository);

  Future<void> call(String idAnimal, String nouveauStatut) {
    return _repository.mettreAJourStatusSante(idAnimal, nouveauStatut);
  }
}