import 'package:sqflite/sqflite.dart';
import '../app_database.dart';
import '../../../models/vaccination/vaccination_model.dart';

class VaccinationDao {
  // recupere l'acces a notre base de données Singleton
  final AppDatabase _appDb = AppDatabase();

  // ==========================================
  // 1. Inserer ou mettre a jour une vaccination 
  // ==========================================

  Future<void> insertVaccination(VaccinationModel vaccination) async {
    final db = await _appDb.database;
    await db.insert(
      'vaccinations',
      vaccination.toMap(),
      // si la vaccination existe deja(mm ID), on la remplace ses donnees (securité anti-doublon)
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // ==========================================
  // 2. Recuperer toutes les vaccinations d'un animal
  // ==========================================

  Future<List<VaccinationModel>> recupererVaccinationsParAnimal(String idAnimal) async {
    final db = await _appDb.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'vaccinations',
      where: 'id_animal = ?',
      whereArgs: [idAnimal],
    );

    return maps.map((map) => VaccinationModel.fromMap(map)).toList();
  }

  // ==========================================
  // 3. RÉCUPÉRER LES VACCINATIONS NON SYNCHRONISÉES
  // ========================================== 

  Future<List<VaccinationModel>> recupererVaccinationsNonSynchronisees() async {
    final db = await _appDb.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'vaccinations',
      where: 'est_synchronise = ?',
      whereArgs: [0],
    );
    return maps.map((map) => VaccinationModel.fromMap(map)).toList();
  }

  // ==========================================
  // 4. MARQUER UNE VACCINATION COMME SYNCHRONISÉ   
  // ==========================================
  Future<void> marquerCommeSynchronise(String idVaccination) async {
    final db = await _appDb.database;
    await db.update(
      'vaccinations',
      {'est_synchronise': 1},
      where: 'id = ?',
      whereArgs: [idVaccination],
    );
  }

}  