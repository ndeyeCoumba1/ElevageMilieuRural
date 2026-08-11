import '../datasources/local/dao/animal_dao.dart';
import '../models/animal/animal_model.dart';
import '../../domain/repositories/animal_repository.dart';

class AnimalRepositoryImpl implements AnimalRepository {
  final AnimalDao _animalDao = AnimalDao();

  @override
  Future<void> ajouterAnimal(AnimalModel animal) {
    return _animalDao.insertAnimal(animal);
  }

  @override
  Future<List<AnimalModel>> obtenirAnimauxParFerme(String idFerme) {
    return _animalDao.recupererAnimauxParFerme(idFerme);
  }

  @override
  Future<List<AnimalModel>> obtenirAnimauxNonSynchronises() {
    return _animalDao.recupererAnimauxNonSynchronises();
  }

  @override
  Future<void> marquerAnimalSynchronise(String idAnimal) { // Corrigé : renommé sans le mot "Comme"
    return _animalDao.marquerCommeSynchronise(idAnimal);
  }

  @override
  Future<void> mettreAJourStatusSante(String idAnimal, String nouveauStatut) { // Corrigé : méthode implémentée
    return _animalDao.mettreAJourStatutSante(idAnimal, nouveauStatut);
  }
}