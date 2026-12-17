import 'package:flutter/material.dart';
import '../../../domain/usecases/naissance/ajouter_naissance_usecase.dart';
import '../../../domain/usecases/naissance/obtenir_naissances_usecase.dart';
import '../../../data/models/naissance/naissance_model.dart';

class NaissanceProvider extends ChangeNotifier {
  final AjouterNaissanceUseCase _ajouterNaissanceUseCase;
  final ObtenirNaissancesUseCase _obtenirNaissancesUseCase;

  List<NaissanceModel> _naissances = [];
  bool _isLoading = false;
  String? _errorMessage;

  NaissanceProvider(
    this._ajouterNaissanceUseCase,
    this._obtenirNaissancesUseCase,
  );

  List<NaissanceModel> get naissances => _naissances;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Charger les naissances d'une ferme donnée
  Future<void> chargerNaissances(String farmId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _naissances = await _obtenirNaissancesUseCase(farmId);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = "Impossible de charger les naissances.";
      _isLoading = false;
      notifyListeners();
    }
  }

  // Enregistrer une nouvelle naissance
  Future<bool> ajouterNaissance(NaissanceModel naissance) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _ajouterNaissanceUseCase(naissance);
      await chargerNaissances(naissance.farmId);
      return true;
    } catch (e) {
      _errorMessage = "Erreur lors de l'enregistrement de la naissance.";
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
}
