import 'dart:async';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path_provider/path_provider.dart';

class AppDatabase {
  // 1. Design Pattern Singleton
  static final AppDatabase _instance = AppDatabase._internal();
  static Database? _database;

  AppDatabase._internal();

  factory AppDatabase() {
    return _instance;
  }

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  // 2. Initialisation de la base de données (version 3 avec production laitière)
  Future<Database> _initDatabase() async {
    final dossierDocument = await getApplicationDocumentsDirectory();
    final cheminBase = join(dossierDocument.path, 'elevage_rural.db');

    return await openDatabase(
      cheminBase,
      version: 3,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      try {
        await db.execute("ALTER TABLE animaux ADD COLUMN sexe TEXT NOT NULL DEFAULT 'Femelle'");
      } catch (_) {}
    }
    if (oldVersion < 3) {
      try {
        await db.execute("ALTER TABLE fermes ADD COLUMN produit_lait INTEGER NOT NULL DEFAULT 0");
      } catch (_) {}
      await db.execute('''
        CREATE TABLE IF NOT EXISTS productions_lait (
          id TEXT PRIMARY KEY,
          id_ferme TEXT NOT NULL,
          id_animal TEXT,
          date_traite TEXT NOT NULL,
          periode TEXT NOT NULL DEFAULT 'Matin',
          quantite_litres REAL NOT NULL,
          destination TEXT,
          observations TEXT,
          est_synchronise INTEGER NOT NULL DEFAULT 0,
          date_mise_a_jour TEXT NOT NULL
        )
      ''');
    }
  }

  // 3. Création des tables en français
  Future<void> _onCreate(Database db, int version) async {
    // Table Utilisateurs
    await db.execute('''
      CREATE TABLE utilisateurs (
        id TEXT PRIMARY KEY,
        nom_utilisateur TEXT NOT NULL,
        email TEXT NOT NULL,
        mot_de_passe_hash TEXT NOT NULL,
        role TEXT NOT NULL,
        date_creation TEXT NOT NULL,
        date_mise_a_jour TEXT NOT NULL
      )
    ''');

    // Table Exploitations (Fermes)
    await db.execute('''
      CREATE TABLE fermes(
        id TEXT PRIMARY KEY,
        id_eleveur TEXT NOT NULL,
        nom_ferme TEXT NOT NULL,
        description TEXT,
        latitude REAL,
        longitude REAL,
        superficie_totale REAL,
        type_ferme TEXT NOT NULL,
        produit_lait INTEGER NOT NULL DEFAULT 0,
        est_synchronise INTEGER NOT NULL DEFAULT 0,
        date_mise_a_jour TEXT NOT NULL
      )
    ''');

    // Table Animaux (avec colonne sexe : 'Femelle' ou 'Mâle')
    await db.execute('''
      CREATE TABLE animaux (
        id TEXT PRIMARY KEY,
        id_ferme TEXT NOT NULL,
        numero_boucle TEXT NOT NULL,
        type_animal TEXT NOT NULL,
        sexe TEXT NOT NULL DEFAULT 'Femelle',
        race TEXT NOT NULL,
        date_naissance TEXT NOT NULL,
        id_mere TEXT,
        id_pere TEXT,
        statut_sante TEXT NOT NULL,
        poids REAL,
        est_synchronise INTEGER NOT NULL DEFAULT 0,
        date_mise_a_jour TEXT NOT NULL
      )
    ''');

    // Table Vaccinations
    await db.execute('''
      CREATE TABLE vaccinations (
        id TEXT PRIMARY KEY,
        id_animal TEXT NOT NULL,
        nom_vaccin TEXT NOT NULL,
        date_vaccination TEXT NOT NULL,
        date_prochain_vaccination TEXT,
        nom_veterinaire TEXT,
        est_synchronise INTEGER NOT NULL DEFAULT 0,
        date_mise_a_jour TEXT NOT NULL
      )
    ''');

    // Table Naissances
    await db.execute('''
      CREATE TABLE naissances (
        id TEXT PRIMARY KEY,
        id_ferme TEXT NOT NULL,
        id_mere TEXT NOT NULL,
        date_naissance TEXT NOT NULL,
        taille_portee INTEGER NOT NULL,
        issue_naissance TEXT NOT NULL,
        est_synchronise INTEGER NOT NULL DEFAULT 0,
        date_mise_a_jour TEXT NOT NULL
      )
    ''');

    // Table Productions de Lait (Traites)
    await db.execute('''
      CREATE TABLE productions_lait (
        id TEXT PRIMARY KEY,
        id_ferme TEXT NOT NULL,
        id_animal TEXT,
        date_traite TEXT NOT NULL,
        periode TEXT NOT NULL DEFAULT 'Matin',
        quantite_litres REAL NOT NULL,
        destination TEXT,
        observations TEXT,
        est_synchronise INTEGER NOT NULL DEFAULT 0,
        date_mise_a_jour TEXT NOT NULL
      )
    ''');
  }
}