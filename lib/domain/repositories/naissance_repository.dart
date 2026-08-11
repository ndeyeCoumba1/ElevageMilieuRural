import '../../data/models/naissance/naissance_model.dart';

abstract class NaissanceRepository {
  Future<void> ajouterNaissance(NaissanceModel naissance);
  Future<List<NaissanceModel>> obtenirNaissancesParFerme(String idFerme);
  Future<List<NaissanceModel>> obtenirNaissancesNonSynchronisees();
  Future<void> marquerNaissanceSynchronisee(String idNaissance);
}