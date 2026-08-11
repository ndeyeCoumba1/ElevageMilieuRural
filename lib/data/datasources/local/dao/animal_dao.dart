import "package:sqflite/sqflite.dart";
import '../app_database.dart';
import '../../../models/animal/animal_model.dart';

class AnimalDao {
  // recupere l'acces a notre base de données Singleton
  final AppDatabase _appDb = AppDatabase();

  // ==========================================
  // 1. Inserer ou mettre a jour un animal 
  // ==========================================

  Future<void> insertAnimal(AnimalModel animal) async {
    final db = await _appDb.database;
    await db.insert(
      'animaux',
      animal.toMap(),
      // si l'animal existe deja(mm ID), on le remplace ses donnees (securité anti-doublon)
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // ==========================================
  // 2. Recuperer tous les animaux d'une ferme
  // ========================================== 

  Future<List<AnimalModel>> recupererAnimauxParFerme(String idFerme) async {
    final db = await _appDb.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'animaux',
      where: 'id_ferme = ?',
      whereArgs: [idFerme], // le point d'interrogation est remplacé par l'ID de la ferme pour eviter les injection SQL
    );

    return maps.map((map) => AnimalModel.fromMap(map)).toList();
  }
  // ==========================================
  // 3. RÉCUPÉRER LES ANIMAUX NON SYNCHRONISÉS
  // ==========================================
  Future<List<AnimalModel>> recupererAnimauxNonSynchronises() async {
    final db = await _appDb.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'animaux',
      where: 'est_synchronise = ?',
      whereArgs: [0],
    );
    return maps.map((map) => AnimalModel.fromMap(map)).toList();
  }

  // ==========================================
  // 4. MARQUER UN ANIMAL COMME SYNCHRONISÉ
  // ==========================================
  Future<void> marquerCommeSynchronise(String idAnimal) async {
    final db = await _appDb.database;
    await db.update(
      'animaux',
      {'est_synchronise': 1},
      where: 'id = ?',
      whereArgs: [idAnimal],
    );
  }

  
  // ==========================================
  // 5. METTRE À JOUR LE STATUT DE SANTÉ (Sanitaire)
  // ==========================================
  // Permet à l'éleveur de marquer une bête comme malade ou décédée
  Future<void> mettreAJourStatutSante(String idAnimal, String nouveauStatut) async {
    final db = await _appDb.database;
    await db.update(
      'animaux',
      {
        'statut_sante': nouveauStatut,
        'est_synchronise': 0, // IMPORTANT : On remet à 0 pour que la modif soit renvoyée au serveur !
        'date_mise_a_jour': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [idAnimal],
    );
  }



} 
 