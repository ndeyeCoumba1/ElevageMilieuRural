import 'package:flutter/material.dart';
import '../../../domain/usecases/vaccination/ajouter_vaccination_usecase.dart';
import '../../../domain/usecases/vaccination/obtenir_vaccinations_usecase.dart';
import '../../../data/models/vaccination/vaccination_model.dart';

class VaccinationProvider extends ChangeNotifier {
  final AjouterVaccinationUseCase _ajouterVaccinationUseCase;
  final ObtenirVaccinationsUseCase _obtenirVaccinationsUseCase;

  List<VaccinationModel> _vaccinations = [];
  bool _isLoading = false;
  String? _errorMessage;

  VaccinationProvider(
    this._ajouterVaccinationUseCase,
    this._obtenirVaccinationsUseCase,
  );

  List<VaccinationModel> get vaccinations => _vaccinations;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Charger les vaccinations d'un animal donné
  Future<void> chargerVaccinations(String animalId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _vaccinations = await _obtenirVaccinationsUseCase(animalId);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = "Impossible de charger le carnet de vaccination.";
      _isLoading = false;
      notifyListeners();
    }
  }

  // Enregistrer une nouvelle vaccination
  Future<bool> ajouterVaccination(VaccinationModel vaccination) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _ajouterVaccinationUseCase(vaccination);
      await chargerVaccinations(vaccination.idAnimal);
      return true;
    } catch (e) {
      _errorMessage = "Erreur lors de l'enregistrement du vaccin.";
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
}
