import 'package:flutter/material.dart';
import '../../../data/datasources/local/dao/ferme_dao.dart';
import '../../../domain/usecases/ferme/ajouter_ferme_usecase.dart';
import '../../../domain/usecases/ferme/obtenir_fermes_usecase.dart';
import '../../../data/models/ferme/ferme_model.dart';

class FermeProvider extends ChangeNotifier {
  final AjouterFermeUseCase _ajouterFermeUseCase;
  final ObtenirFermesUseCase _obtenirFermesUseCase;
  final FermeDao _fermeDao = FermeDao();

  List<FermeModel> _fermes = [];
  bool _isLoading = false;
  String? _errorMessage;

  FermeProvider(this._ajouterFermeUseCase, this._obtenirFermesUseCase);

  List<FermeModel> get fermes => _fermes;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Charger les fermes d'un éleveur spécifique
  Future<void> chargerFermes(String idEleveur) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _fermes = await _obtenirFermesUseCase(idEleveur: idEleveur);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = "Impossible de charger les fermes.";
      _isLoading = false;
      notifyListeners();
    }
  }

  // Ajouter une nouvelle ferme
  Future<bool> ajouterFerme(FermeModel ferme) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _ajouterFermeUseCase(ferme);
      // Recharger la liste locale après l'ajout (utilisant farmerId)
      await chargerFermes(ferme.farmerId);
      return true;
    } catch (e) {
      _errorMessage = "Erreur lors de l'enregistrement de la ferme.";
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Activer ou désactiver la traite de lait sur une ferme existante
  Future<bool> mettreAJourProduitLait(
    String farmId,
    String farmerId,
    bool produitLait,
  ) async {
    try {
      await _fermeDao.mettreAJourProduitLait(farmId, produitLait);
      await chargerFermes(farmerId);
      return true;
    } catch (e) {
      _errorMessage = "Impossible de modifier l'option production laitière.";
      notifyListeners();
      return false;
    }
  }
}
