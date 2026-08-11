import '../../repositories/animal_repository.dart';
import '../../../data/models/animal/animal_model.dart';

class AjouterAnimalUseCase {
  final AnimalRepository _repository;

  AjouterAnimalUseCase(this._repository);

  Future<void> call(AnimalModel animal) {
    return _repository.ajouterAnimal(animal);
  }
}