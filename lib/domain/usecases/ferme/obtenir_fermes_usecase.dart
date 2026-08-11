import '../../repositories/ferme_repository.dart';
import '../../../data/models/ferme/ferme_model.dart';

class ObtenirFermesUseCase {
  final FermeRepository _repository;

  ObtenirFermesUseCase(this._repository);

  // Permet de récupérer soit toutes les fermes, soit uniquement celles d'un éleveur spécifique
  Future<List<FermeModel>> call({String? idEleveur}) {
    if (idEleveur != null) {
      return _repository.obtenirFermesParEleveur(idEleveur);
    }
    return _repository.obtenirToutesLesFermes();
  }
}