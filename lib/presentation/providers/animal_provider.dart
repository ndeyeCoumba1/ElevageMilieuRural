import 'package:flutter/material.dart';
import '../../../data/datasources/local/dao/animal_dao.dart';
import '../../../domain/usecases/animal/ajouter_animal_usecase.dart';
import '../../../domain/usecases/animal/obtenir_animaux_usecase.dart';
import '../../../domain/usecases/animal/mettre_a_jour_status_sante_usecase.dart';
import '../../../data/models/animal/animal_model.dart';

class AnimalProvider extends ChangeNotifier {
  final AjouterAnimalUseCase _ajouterAnimalUseCase;
  final ObtenirAnimauxUseCase _obtenirAnimauxUseCase;
  final MettreAJourStatusSanteUseCase _mettreAJourStatusSanteUseCase;
  final AnimalDao _animalDao = AnimalDao();

  List<AnimalModel> _animaux = [];
  bool _isLoading = false;
  String? _errorMessage;

  AnimalProvider(
    this._ajouterAnimalUseCase,
    this._obtenirAnimauxUseCase,
    this._mettreAJourStatusSanteUseCase,
  );

  List<AnimalModel> get animaux => _animaux;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Charger les animaux d'une ferme donnée
  Future<void> chargerAnimaux(String farmId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _animaux = await _obtenirAnimauxUseCase(farmId);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = "Impossible de charger les animaux.";
      _isLoading = false;
      notifyListeners();
    }
  }

  // Enregistrer un nouvel animal
  Future<bool> ajouterAnimal(AnimalModel animal) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _ajouterAnimalUseCase(animal);
      // Recharger la liste locale de la ferme
      await chargerAnimaux(animal.farmId);
      return true;
    } catch (e) {
      _errorMessage = "Erreur lors de l'enregistrement de l'animal.";
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Mettre à jour le statut de santé
  Future<bool> mettreAJourSante(String animalId, String farmId, String nouveauStatut) async {
    try {
      await _mettreAJourStatusSanteUseCase(animalId, nouveauStatut);
      await chargerAnimaux(farmId);
      return true;
    } catch (e) {
      _errorMessage = "Impossible de mettre à jour le statut de santé.";
      notifyListeners();
      return false;
    }
  }

  // Mettre à jour le poids d'un animal
  Future<bool> mettreAJourPoids(String animalId, String farmId, double nouveauPoids) async {
    try {
      await _animalDao.mettreAJourPoids(animalId, nouveauPoids);
      await chargerAnimaux(farmId);
      return true;
    } catch (e) {
      _errorMessage = "Impossible de mettre à jour le poids de l'animal.";
      notifyListeners();
      return false;
    }
  }
}
