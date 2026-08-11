import '../../repositories/naissance_repository.dart';
import '../../../data/models/naissance/naissance_model.dart';

class ObtenirNaissancesUseCase {
  final NaissanceRepository _repository;

  ObtenirNaissancesUseCase(this._repository);

  Future<List<NaissanceModel>> call(String idFerme) {
    return _repository.obtenirNaissancesParFerme(idFerme);
  }
}