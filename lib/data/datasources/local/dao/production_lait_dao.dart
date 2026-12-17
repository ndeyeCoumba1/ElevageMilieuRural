import 'package:sqflite/sqflite.dart';
import '../app_database.dart';
import '../../../models/lait/production_lait_model.dart';

class ProductionLaitDao {
  final AppDatabase _appDb = AppDatabase();

  Future<void> insertProductionLait(ProductionLaitModel item) async {
    final db = await _appDb.database;
    await db.insert(
      'productions_lait',
      item.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<ProductionLaitModel>> recupererParFerme(String idFerme) async {
    final db = await _appDb.database;
    final maps = await db.query(
      'productions_lait',
      where: 'id_ferme = ?',
      whereArgs: [idFerme],
      orderBy: 'date_traite DESC',
    );
    return maps.map((m) => ProductionLaitModel.fromMap(m)).toList();
  }

  Future<List<ProductionLaitModel>> recupererNonSynchronisees() async {
    final db = await _appDb.database;
    final maps = await db.query(
      'productions_lait',
      where: 'est_synchronise = ?',
      whereArgs: [0],
    );
    return maps.map((m) => ProductionLaitModel.fromMap(m)).toList();
  }

  Future<void> marquerCommeSynchronise(String id) async {
    final db = await _appDb.database;
    await db.update(
      'productions_lait',
      {'est_synchronise': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<double> totalLitresParFerme(String idFerme) async {
    final db = await _appDb.database;
    final res = await db.rawQuery(
      'SELECT COALESCE(SUM(quantite_litres), 0) AS total FROM productions_lait WHERE id_ferme = ?',
      [idFerme],
    );
    return (res.first['total'] as num?)?.toDouble() ?? 0.0;
  }
}
