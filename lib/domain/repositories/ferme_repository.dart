import '../../data/models/ferme/ferme_model.dart';

//c'est un contrat abstrait(Interface). il liste les methodes sans les coder.

abstract class FermeRepository {
  Future<void> ajouterFerme(FermeModel ferme);
  Future<List<FermeModel>> obtenirToutesLesFermes();
  Future<List<FermeModel>> obtenirFermesParEleveur(String idEleveur);
  Future<List<FermeModel>> obtenirFermesNonSynchronisees();
  Future<void> marquerFermeSynchronisee(String idFerme);
}