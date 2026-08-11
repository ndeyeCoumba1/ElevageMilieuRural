import '../../repositories/ferme_repository.dart';
import '../../../data/models/ferme/ferme_model.dart';

class AjouterFermeUseCase {
  final FermeRepository _repository;

  AjouterFermeUseCase(this._repository);

  // En Dart, utiliser la méthode 'call' permet de rendre la classe "appelable" directement 
  // comme s'il s'agissait d'une fonction (ex: ajouterFerme(maFerme)).
  Future<void> call(FermeModel ferme) {
    return _repository.ajouterFerme(ferme);
  }
}