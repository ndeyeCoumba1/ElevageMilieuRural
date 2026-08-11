import '../../data/models/animal/animal_model.dart';

abstract class AnimalRepository {
  Future<void> ajouterAnimal(AnimalModel animal);
  Future<List<AnimalModel>> obtenirAnimauxParFerme(String idFerme);
  Future<List<AnimalModel>> obtenirAnimauxNonSynchronises();
  Future<void> marquerAnimalSynchronise(String idAnimal);
  Future<void> mettreAJourStatusSante(String idAnimal, String nouveauStatut); // <--- CORRIGÉ : ajout de nouveauStatut
}