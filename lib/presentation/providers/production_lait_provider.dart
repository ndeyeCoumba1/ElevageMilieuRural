import 'package:flutter/material.dart';
import '../../../data/datasources/local/dao/production_lait_dao.dart';
import '../../../data/models/lait/production_lait_model.dart';

class ProductionLaitProvider extends ChangeNotifier {
  final ProductionLaitDao _dao = ProductionLaitDao();

  List<ProductionLaitModel> _traites = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<ProductionLaitModel> get traites => _traites;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  double get totalLitres =>
      _traites.fold(0.0, (sum, item) => sum + item.quantiteLitres);

  Future<void> chargerTraites(String farmId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _traites = await _dao.recupererParFerme(farmId);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = "Impossible de charger la production de lait.";
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> ajouterTraite(ProductionLaitModel traite) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _dao.insertProductionLait(traite);
      await chargerTraites(traite.farmId);
      return true;
    } catch (e) {
      _errorMessage = "Erreur lors de l'enregistrement de la traite.";
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
}
