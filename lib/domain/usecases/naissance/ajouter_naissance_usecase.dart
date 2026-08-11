import '../../repositories/naissance_repository.dart';
import '../../../data/models/naissance/naissance_model.dart';

class AjouterNaissanceUseCase {
  final NaissanceRepository _repository;

  AjouterNaissanceUseCase(this._repository);

  Future<void> call(NaissanceModel naissance) {
    return _repository.ajouterNaissance(naissance);
  }
}