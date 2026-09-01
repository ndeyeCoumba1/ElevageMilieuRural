import 'package:sqflite/sqflite.dart';
import '../app_database.dart';
import '../../../models/users/user_model.dart';

class UserDao {
  final AppDatabase _appDb = AppDatabase();

  // ==========================================
  // 1. SAUVEGARDER UN UTILISATEUR EN LOCAL
  // ==========================================
  Future<void> insererUtilisateur(UserModel user) async {
    final db = await _appDb.database;
    await db.insert(
      'utilisateurs',
      user.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // ==========================================
  // 2. RÉCUPÉRER UN UTILISATEUR PAR SON NUMÉRO DE TÉLÉPHONE
  // ==========================================
  Future<UserModel?> recupererParTelephone(String telephone) async {
    final db = await _appDb.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'utilisateurs',
      where: 'email = ?',
      whereArgs: [telephone],
    );

    if (maps.isEmpty) return null;
    return UserModel.fromMap(maps.first);
  }
}