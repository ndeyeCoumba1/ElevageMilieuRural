import 'dart:async';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path_provider/path_provider.dart';

class AppDatabase {
  // 1. Design Pattern Singleton
  // Permet de s'assurer qu'une SEULE connexion à la base de données est ouverte en même temps dans l'application.
  static final AppDatabase _instance = AppDatabase._internal();
  static Database? _database;

  AppDatabase._internal();

  factory AppDatabase() {
    return _instance;
  }

  // Getter pour récupérer la connexion active
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  // 2. Initialisation de la base de données
  Future<Database> _initDatabase() async {
    // Récupère le dossier sécurisé pour stocker les fichiers de l'application sur le téléphone (Android / iOS)
    final dossierDocument = await getApplicationDocumentsDirectory();
    final cheminBase = join(dossierDocument.path, 'elevage_rural.db');

    // Ouvre le fichier de la base de données et exécute la fonction _onCreate si le fichier n'existe pas
    return await openDatabase(
      cheminBase,
      version: 1,
      onCreate: _onCreate,
    );
  }

  // 3. Création des tables en français
  // SQLite ne possédant pas de types "Date" ou "Booléen" natifs :
  // - Les dates sont stockées en format TEXT (ex: "2026-08-04T12:00:00")
  // - Les booléens (Vrai/Faux) sont stockés en INTEGER (0 = Faux, 1 = Vrai)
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
        est_synchronise INTEGER NOT NULL DEFAULT 0,
        date_mise_a_jour TEXT NOT NULL
      )
    ''');

    // Table Animaux
    await db.execute('''
      CREATE TABLE animaux (
        id TEXT PRIMARY KEY,
        id_ferme TEXT NOT NULL,
        numero_boucle TEXT NOT NULL,
        type_animal TEXT NOT NULL,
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
  }
}