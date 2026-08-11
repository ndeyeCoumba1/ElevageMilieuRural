class AnimalModel {
  final String id;
  final String farmId;       // id_ferme
  final String earTag;       // numero_boucle (ex: boucle d'oreille)
  final String type;         // type_animal ('mouton', 'chevre', 'vache'...)
  final String race;        // race (ex: 'ladoum', 'touabire'...)
  final DateTime dateNaissance;  // date_naissance
  final String? mereId;    // id_mere (optionnel, pour généalogie)
  final String? pereId;    // id_pere (optionnel, pour généalogie)
  final String statutSante; // statut_sante ('sain', 'malade', 'decede'...)
  final double? poids;      // poids (optionnel, en kg)
  final bool isSynced;       // est_synchronise
  final DateTime updatedAt;  // date_mise_a_jour

  AnimalModel({
    required this.id,
    required this.farmId,
    required this.earTag,
    required this.type,
    required this.race,
    required this.dateNaissance,
    this.mereId,
    this.pereId,
    required this.statutSante,
    this.poids,
    this.isSynced = false,
    required this.updatedAt,
  });

  // ==========================================
  // 1. CONVERTIR VERS / DEPUIS SQLITE (Map)
  // ==========================================

  // Transforme un objet Animal en Map pour SQLite
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'id_ferme': farmId,
      'numero_boucle': earTag,
      'type_animal': type,
      'race': race,
      'dateNaissance': dateNaissance.toIso8601String(), // DateTime -> String
      'id_mere': mereId,
      'id_pere': pereId,
      'statut_sante': statutSante,
      'poids': poids,
      'est_synchronise': isSynced ? 1 : 0, // bool -> int
      'date_mise_a_jour': updatedAt.toIso8601String(),
    };
  }

  // Crée un objet AnimalModel à partir des données de SQLite
  factory AnimalModel.fromMap(Map<String, dynamic> map) {
    return AnimalModel(
      id: map['id'] as String,
      farmId: map['id_ferme'] as String,
      earTag: map['numero_boucle'] as String,
      type: map['type_animal'] as String,
      race: map['race'] as String,
      dateNaissance: DateTime.parse(map['dateNaissance'] as String), // String -> DateTime
      mereId: map['id_mere'] as String?,
      pereId: map['id_pere'] as String?,
      statutSante: map['statut_sante'] as String,
      poids: map['poids'] as double?,
      isSynced: (map['est_synchronise'] as int) == 1, // int -> bool
      updatedAt: DateTime.parse(map['date_mise_a_jour'] as String),
    );
  }

  // ==========================================
  // 2. CONVERTIR VERS / DEPUIS L'API (JSON)
  // ==========================================

  Map<String, dynamic> toJson() => toMap();

  factory AnimalModel.fromJson(Map<String, dynamic> json) => AnimalModel.fromMap(json);
}