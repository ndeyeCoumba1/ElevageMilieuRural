import 'package:sqflite/sqflite.dart';
import '../app_database.dart';
import '../../../models/ferme/ferme_model.dart';  

class FermeDao{
  // recupere l'acces a notre base de données Singleton
  final AppDatabase _appDb = AppDatabase();

  // ==========================================
  // 1. Inserer ou mettre a jour une ferme 
  // ==========================================

  Future<void> insertFerme(FermeModel ferme) async {
    final db = await _appDb.database;
    await db.insert(
      'fermes',
      ferme.toMap(),
      // si la ferme existe deja(mm ID), on la remplace ses donnees (securité anti-doublon)
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // ==========================================
  // 2. Recuperer toutes les fermes
  // ==========================================
  Future<List<FermeModel>> recupererToutesLesFermes() async {
    final db = await _appDb.database;
    final List<Map<String, dynamic>> maps = await db.query('fermes');

    // convertit la liste de maps en liste d'objets FermeModel
    return maps.map((map) => FermeModel.fromMap(map)).toList();
  }

  // ==========================================
  // 3. Recuperer une ferme d'un eleveur precis
  // ========================================== 

  Future<List<FermeModel>> recupererFermesParEleveur(String idEleveur) async {
    final db = await _appDb.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'fermes',
      where: 'id_eleveur = ?',
      whereArgs: [idEleveur], // le point d'interrogation est remplacé par l'ID de l'éleveur pour eviter les injection SQL
    );

    return maps.map((map) => FermeModel.fromMap(map)).toList();
  }

  // ==========================================
  // 4. Recuperer les fermes non synchronisees
  // ========================================== 

  Future<List<FermeModel>> recupererFermesNonSynchronisees() async {
    final db = await _appDb.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'fermes',
      where: 'est_synchronise = ?',
      whereArgs: [0], // 0 pour non synchronisé
    );

    return maps.map((map) => FermeModel.fromMap(map)).toList();
  }

  // ==========================================
  // 5. Masquer une ferme comme synchronisee
  // ==========================================
  Future<void> marquerFermeCommeSynchronisee(String idFerme) async {
    final db = await _appDb.database;
    await db.update(
      'fermes',
      {'est_synchronise': 1}, // 1 pour synchronisé
      where: 'id = ?',
      whereArgs: [idFerme],
    );
  }

  // ==========================================
  // 6. Activer / désactiver la production laitière d'une ferme
  // ==========================================
  Future<void> mettreAJourProduitLait(String idFerme, bool produitLait) async {
    final db = await _appDb.database;
    await db.update(
      'fermes',
      {
        'produit_lait': produitLait ? 1 : 0,
        'est_synchronise': 0,
        'date_mise_a_jour': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [idFerme],
    );
  }
}
