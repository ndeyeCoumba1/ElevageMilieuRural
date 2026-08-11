import '../../repositories/animal_repository.dart';
import '../../../data/models/animal/animal_model.dart';

class ObtenirAnimauxUseCase {
  final AnimalRepository _repository;

  ObtenirAnimauxUseCase(this._repository);

  Future<List<AnimalModel>> call(String idFerme) {
    return _repository.obtenirAnimauxParFerme(idFerme);
  }
}