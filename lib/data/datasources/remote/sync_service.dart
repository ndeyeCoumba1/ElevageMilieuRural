import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../data/datasources/local/dao/ferme_dao.dart';
import '../../../data/datasources/local/dao/animal_dao.dart';
import '../../../data/datasources/local/dao/vaccination_dao.dart';
import '../../../data/datasources/local/dao/naissance_dao.dart';
import '../../../data/datasources/local/dao/production_lait_dao.dart';
import '../../../data/datasources/remote/api_client.dart';
import '../../../data/models/users/user_model.dart';
import '../../../data/models/ferme/ferme_model.dart';
import '../../../data/models/animal/animal_model.dart';
import '../../../data/models/vaccination/vaccination_model.dart';
import '../../../data/models/naissance/naissance_model.dart';
import '../../../data/models/lait/production_lait_model.dart';

/// Résultat d'une synchronisation
class SyncResult {
  final int envoyes;      // enregistrements envoyés (push)
  final int recus;        // enregistrements reçus (pull)
  final String? erreur;   // null si succès

  const SyncResult({this.envoyes = 0, this.recus = 0, this.erreur});

  bool get estSucces => erreur == null;
}

/// Service de synchronisation bidirectionnelle.
/// Appelé automatiquement quand le réseau revient ou manuellement par l'utilisateur.
class SyncService {
  final FermeDao _fermeDao = FermeDao();
  final AnimalDao _animalDao = AnimalDao();
  final VaccinationDao _vaccinationDao = VaccinationDao();
  final NaissanceDao _naissanceDao = NaissanceDao();
  final ProductionLaitDao _laitDao = ProductionLaitDao();

  static const _cleDerniereSync = 'derniere_sync';

  // ------------------------------------------------
  // VÉRIFICATION DE LA CONNECTIVITÉ
  // ------------------------------------------------

  Future<bool> estConnecte() async {
    final result = await Connectivity().checkConnectivity();
    return result != ConnectivityResult.none;
  }

  // ------------------------------------------------
  // DERNIÈRE DATE DE SYNCHRONISATION
  // ------------------------------------------------

  Future<DateTime?> getDerniereSync() async {
    final prefs = await SharedPreferences.getInstance();
    final valeur = prefs.getString(_cleDerniereSync);
    return valeur != null ? DateTime.parse(valeur) : null;
  }

  Future<void> _sauvegarderDerniereSync(DateTime date) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_cleDerniereSync, date.toUtc().toIso8601String());
  }

  // ------------------------------------------------
  // AUTHENTIFICATION AUTO (pour comptes créés hors-ligne)
  // ------------------------------------------------

  Future<void> _assurerToken(UserModel? user) async {
    final existing = await ApiClient.getToken();
    if (existing != null || user == null) return;

    try {
      final res = await ApiClient.login(
        telephone: user.telephone,
        pin: user.passwordHash,
      );
      final token = res['access_token'] as String?;
      if (token != null) await ApiClient.saveToken(token);
    } on ApiException catch (e) {
      if (e.statusCode == 401) {
        // Compte créé hors-ligne pas encore présent sur le serveur : on l'inscrit
        final res = await ApiClient.register(
          id: user.id,
          nom: user.username,
          telephone: user.telephone,
          pin: user.passwordHash,
        );
        final token = res['access_token'] as String?;
        if (token != null) await ApiClient.saveToken(token);
      } else {
        rethrow;
      }
    }
  }

  // ------------------------------------------------
  // SYNCHRONISATION COMPLÈTE (push puis pull)
  // ------------------------------------------------

  Future<SyncResult> synchroniser({UserModel? currentUser}) async {
    // 1. Vérifier la connectivité
    if (!await estConnecte()) {
      return const SyncResult(erreur: 'Pas de connexion Internet');
    }

    try {
      // 2. S'assurer qu'un token JWT est présent (utile si inscrit hors-ligne)
      await _assurerToken(currentUser);

      // 3. PUSH : envoyer les données locales non synchronisées
      final pushResult = await _push();

      // 4. PULL : recevoir les nouveautés du serveur
      final recus = await _pull();

      return SyncResult(envoyes: pushResult, recus: recus);
    } on ApiException catch (e) {
      if (e.statusCode == 401) {
        await ApiClient.clearToken();
        return const SyncResult(erreur: 'Session expirée. Réessayez ou reconnectez-vous.');
      }
      return SyncResult(erreur: 'Erreur serveur (${e.statusCode})');
    } catch (_) {
      final baseUrl = await ApiClient.getBaseUrl();
      return SyncResult(
        erreur: 'Serveur injoignable ($baseUrl). Touchez ⚙️ pour régler l\'IP ou lancez le serveur Backend.',
      );
    }
  }

  // ------------------------------------------------
  // PUSH : local → serveur
  // ------------------------------------------------

  Future<int> _push() async {
    // Récupérer tous les enregistrements non synchronisés
    final fermes = await _fermeDao.recupererFermesNonSynchronisees();
    final animaux = await _animalDao.recupererAnimauxNonSynchronises();
    final vaccinations = await _vaccinationDao.recupererVaccinationsNonSynchronisees();
    final naissances = await _naissanceDao.recupererNaissancesNonSynchronisees();
    final productionsLait = await _laitDao.recupererNonSynchronisees();

    // Si rien à envoyer, on s'arrête
    if (fermes.isEmpty &&
        animaux.isEmpty &&
        vaccinations.isEmpty &&
        naissances.isEmpty &&
        productionsLait.isEmpty) {
      return 0;
    }

    // Construire le payload (mêmes clés que les colonnes SQLite)
    final payload = {
      'fermes': fermes.map((f) {
        final m = f.toMap()..remove('est_synchronise');
        m['produit_lait'] = f.produitLait;
        return m;
      }).toList(),
      'animaux': animaux.map((a) => a.toMap()..remove('est_synchronise')).toList(),
      'vaccinations': vaccinations.map((v) => v.toMap()..remove('est_synchronise')).toList(),
      'naissances': naissances.map((n) => n.toMap()..remove('est_synchronise')).toList(),
      'productions_lait':
          productionsLait.map((p) => p.toMap()..remove('est_synchronise')).toList(),
    };

    final result = await ApiClient.syncPush(payload);
    final acceptes = result['acceptes'] as int? ?? 0;

    // La requête a réussi (200 OK) : on marque les éléments locaux comme synchronisés
    for (final f in fermes) {
      await _fermeDao.marquerFermeCommeSynchronisee(f.id);
    }
    for (final a in animaux) {
      await _animalDao.marquerCommeSynchronise(a.id);
    }
    for (final v in vaccinations) {
      await _vaccinationDao.marquerCommeSynchronise(v.id);
    }
    for (final n in naissances) {
      await _naissanceDao.marquerCommeSynchronise(n.id);
    }
    for (final p in productionsLait) {
      await _laitDao.marquerCommeSynchronise(p.id);
    }

    return acceptes;
  }

  // ------------------------------------------------
  // PULL : serveur → local
  // ------------------------------------------------

  Future<int> _pull() async {
    final derniereSync = await getDerniereSync();
    final data = await ApiClient.syncPull(since: derniereSync);

    int recus = 0;

    // Fermes
    final fermesJson = data['fermes'] as List<dynamic>? ?? [];
    for (final json in fermesJson) {
      final map = Map<String, dynamic>.from(json as Map);
      map['est_synchronise'] = 1;
      map['produit_lait'] = (map['produit_lait'] == true || map['produit_lait'] == 1) ? 1 : 0;
      await _fermeDao.insertFerme(FermeModel.fromMap(map));
      recus++;
    }

    // Animaux
    final animauxJson = data['animaux'] as List<dynamic>? ?? [];
    for (final json in animauxJson) {
      final map = Map<String, dynamic>.from(json as Map);
      map['est_synchronise'] = 1;
      map['race'] = map['race'] ?? '';
      map['date_naissance'] = map['date_naissance'] ?? DateTime.now().toIso8601String();
      map['statut_sante'] = map['statut_sante'] ?? 'Sain';
      await _animalDao.insertAnimal(AnimalModel.fromMap(map));
      recus++;
    }

    // Vaccinations
    final vaccinationsJson = data['vaccinations'] as List<dynamic>? ?? [];
    for (final json in vaccinationsJson) {
      final map = Map<String, dynamic>.from(json as Map);
      map['est_synchronise'] = 1;
      await _vaccinationDao.insertVaccination(VaccinationModel.fromMap(map));
      recus++;
    }

    // Naissances
    final naissancesJson = data['naissances'] as List<dynamic>? ?? [];
    for (final json in naissancesJson) {
      final map = Map<String, dynamic>.from(json as Map);
      map['est_synchronise'] = 1;
      map['issue_naissance'] = map['issue_naissance'] ?? 'Vivant';
      await _naissanceDao.insertNaissance(NaissanceModel.fromMap(map));
      recus++;
    }

    // Productions de lait
    final laitJson = data['productions_lait'] as List<dynamic>? ?? [];
    for (final json in laitJson) {
      final map = Map<String, dynamic>.from(json as Map);
      map['est_synchronise'] = 1;
      map['periode'] = map['periode'] ?? 'Matin';
      await _laitDao.insertProductionLait(ProductionLaitModel.fromMap(map));
      recus++;
    }

    // Sauvegarder l'horodatage serveur (évite les décalages d'horloge)
    final serverTimeStr = data['server_time'] as String?;
    final syncTime = serverTimeStr != null ? DateTime.parse(serverTimeStr) : DateTime.now().toUtc();
    await _sauvegarderDerniereSync(syncTime);

    return recus;
  }
}
