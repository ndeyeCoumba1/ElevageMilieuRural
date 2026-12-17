import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import '../../../data/datasources/remote/sync_service.dart';
import '../../../data/models/users/user_model.dart';

/// Gère l'état de la synchronisation dans toute l'application.
/// Injecté dans main.dart, accessible via context.read<SyncProvider>().
class SyncProvider extends ChangeNotifier {
  final SyncService _service = SyncService();
  StreamSubscription<ConnectivityResult>? _connectivitySub;

  bool _enCours = false;
  SyncResult? _dernierResultat;
  DateTime? _derniereSyncReussie;

  bool get enCours => _enCours;
  SyncResult? get dernierResultat => _dernierResultat;
  DateTime? get derniereSyncReussie => _derniereSyncReussie;

  bool get estConnecte => _estConnecte;
  bool _estConnecte = false;

  SyncProvider() {
    _verifierConnectivite();
    _connectivitySub = Connectivity().onConnectivityChanged.listen((result) {
      final connecte = result != ConnectivityResult.none;
      if (connecte != _estConnecte) {
        _estConnecte = connecte;
        notifyListeners();
      }
    });
  }

  @override
  void dispose() {
    _connectivitySub?.cancel();
    super.dispose();
  }

  Future<void> _verifierConnectivite() async {
    _estConnecte = await _service.estConnecte();
    notifyListeners();
  }

  /// Lance une synchronisation (push + pull).
  Future<SyncResult> synchroniser({UserModel? currentUser}) async {
    if (_enCours) return const SyncResult(erreur: 'Synchronisation déjà en cours');

    _enCours = true;
    notifyListeners();

    final result = await _service.synchroniser(currentUser: currentUser);
    _dernierResultat = result;
    if (result.estSucces) {
      _derniereSyncReussie = DateTime.now();
    }

    _enCours = false;
    notifyListeners();

    return result;
  }

  /// Message court à afficher dans l'UI.
  String get messageStatut {
    if (_enCours) return 'Synchronisation en cours…';
    if (_dernierResultat == null) {
      return _estConnecte ? 'Prêt à synchroniser' : 'Mode hors-ligne actif';
    }
    if (!_dernierResultat!.estSucces) return '⚠ ${_dernierResultat!.erreur}';
    return '✓ ${_dernierResultat!.envoyes} envoyés · ${_dernierResultat!.recus} reçus';
  }
}
