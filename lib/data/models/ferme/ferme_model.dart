class FermeModel {
  final String id;
  final String farmerId; // id_eleveur
  final String name;     // nom_ferme
  final String? description;
  final double? latitude;
  final double? longitude;
  final double? totalArea; // superficie_totale
  final String type;       // type_ferme ('bovin', 'ovin', etc.)
  final bool produitLait;  // produit_lait (la ferme trait du lait ou non)
  final bool isSynced;     // est_synchronise
  final DateTime updatedAt; // date_mise_a_jour

  FermeModel({
    required this.id,
    required this.farmerId,
    required this.name,
    this.description,
    this.latitude,
    this.longitude,
    this.totalArea,
    required this.type,
    this.produitLait = false,
    this.isSynced = false, // Par défaut une nouvelle ferme locale n'est pas synchronisée
    required this.updatedAt,
  });

  // ==========================================
  // 1. CONVERTIR VERS / DEPUIS SQLITE (Map)
  // ==========================================

  // Transforme un objet Dart en Map pour SQLite
  // Remarque : Le booléen 'isSynced' est converti en entier (0 ou 1)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'id_eleveur': farmerId,
      'nom_ferme': name,
      'description': description,
      'latitude': latitude,
      'longitude': longitude,
      'superficie_totale': totalArea,
      'type_ferme': type,
      'produit_lait': produitLait ? 1 : 0,
      'est_synchronise': isSynced ? 1 : 0, // conversion bool -> int (SQLite)
      'date_mise_a_jour': updatedAt.toIso8601String(),
    };
  }

  // Crée un objet FermeModel à partir des données de SQLite
  // Remarque : L'entier 'est_synchronise' (0 ou 1) est converti en booléen
  factory FermeModel.fromMap(Map<String, dynamic> map) {
    final rawLait = map['produit_lait'];
    return FermeModel(
      id: map['id'] as String,
      farmerId: map['id_eleveur'] as String,
      name: map['nom_ferme'] as String,
      description: map['description'] as String?,
      latitude: (map['latitude'] as num?)?.toDouble(),
      longitude: (map['longitude'] as num?)?.toDouble(),
      totalArea: (map['superficie_totale'] as num?)?.toDouble(),
      type: map['type_ferme'] as String,
      produitLait: rawLait == true || rawLait == 1,
      isSynced: (map['est_synchronise'] as int) == 1, // conversion int -> bool
      updatedAt: DateTime.parse(map['date_mise_a_jour'] as String),
    );
  }

  // ==========================================
  // 2. CONVERTIR VERS / DEPUIS L'API (JSON)
  // ==========================================

  Map<String, dynamic> toJson() => toMap();

  factory FermeModel.fromJson(Map<String, dynamic> json) => FermeModel.fromMap(json);
}