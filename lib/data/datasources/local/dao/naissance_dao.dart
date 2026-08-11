import 'package:sqflite/sqflite.dart';
import '../app_database.dart';
import '../../../models/naissance/naissance_model.dart';

class NaissanceDao {
  // recupere l'acces a notre base de données Singleton
  final AppDatabase _appDb = AppDatabase();

  // ==========================================
  // 1. Inserer ou mettre a jour une naissance 
  // ==========================================

  Future<void> insertNaissance(NaissanceModel naissance) async {
    final db = await _appDb.database;
    await db.insert(
      'naissances',
      naissance.toMap(),
      // si la naissance existe deja(mm ID), on la remplace ses donnees (securité anti-doublon)
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // ==========================================
  // 2. Recuperer toutes les naissances d'une ferme 
  // ==========================================

  Future<List<NaissanceModel>> recupererNaissancesParFerme(String idFerme) async {
    final db = await _appDb.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'naissances',
      where: 'id_ferme = ?',
      whereArgs: [idFerme], // le point d'interrogation est remplacé par l'ID de la ferme pour eviter les injection SQL
    );

    return maps.map((map) => NaissanceModel.fromMap(map)).toList();
  }

  // ==========================================
  // 3. RÉCUPÉRER LES NAISSANCES NON SYNCHRONISÉES
  // ========================================== 

    Future<List<NaissanceModel>> recupererNaissancesNonSynchronisees() async {
    final db = await _appDb.database; 
    final List<Map<String, dynamic>> maps = await db.query(
        'naissances',
        where: 'est_synchronise = ?',
        whereArgs: [0],
      );

    return maps.map((map) => NaissanceModel.fromMap(map)).toList();
  }

  // ==========================================
  // 4. MARQUER UNE NAISSANCE COMME SYNCHRONISÉ   

  // ==========================================

  Future<void> marquerCommeSynchronise(String idNaissance) async {
    final db = await _appDb.database;
    await db.update(
      'naissances',
      {'est_synchronise': 1},
      where: 'id = ?',
      whereArgs: [idNaissance],
    );
  }

}