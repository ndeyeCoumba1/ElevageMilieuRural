import 'package:flutter/material.dart';
import '../../../domain/usecases/user/login_usecase.dart';
import '../../../domain/usecases/user/register_usecase.dart';
import '../../../data/models/users/user_model.dart';
import '../../../data/datasources/remote/api_client.dart';

class AuthProvider extends ChangeNotifier {
  final LoginUseCase _loginUseCase;
  final RegisterUseCase _registerUseCase;

  UserModel? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  AuthProvider(this._loginUseCase, this._registerUseCase);

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Efface les anciens messages d'erreur lors du changement d'écran
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  Future<bool> login(String telephone, String codePin) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final user = await _loginUseCase(telephone, codePin);

      if (user != null) {
        _currentUser = user;
        // Tentative de connexion distante en arrière-plan (ne bloque pas le mode hors-ligne)
        try {
          final res = await ApiClient.login(telephone: telephone, pin: codePin);
          final token = res['access_token'] as String?;
          if (token != null) await ApiClient.saveToken(token);
        } catch (_) {
          // Hors-ligne ou compte non encore synchronisé : sera géré lors de la synchronisation
        }
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = "Numéro de téléphone ou code PIN incorrect.";
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = "Une erreur technique est survenue.";
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register(UserModel user) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _registerUseCase(user);
      _currentUser = user;
      // Tentative d'inscription distante si Internet est disponible
      try {
        final res = await ApiClient.register(
          id: user.id,
          nom: user.username,
          telephone: user.telephone,
          pin: user.passwordHash,
        );
        final token = res['access_token'] as String?;
        if (token != null) await ApiClient.saveToken(token);
      } catch (_) {
        // Hors-ligne : le compte sera créé sur le serveur à la première synchronisation
      }
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = "Une erreur est survenue lors de l'inscription.";
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  void logout() {
    _currentUser = null;
    _errorMessage = null;
    ApiClient.clearToken();
    notifyListeners();
  }
}