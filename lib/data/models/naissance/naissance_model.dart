class NaissanceModel {
  final String id;
  final String farmId;       // id_ferme
  final String motherId;     // id_mere (mère biologique)
  final DateTime birthDate;  // date_naissance
  final int nombreEnfants;      // taille_portee (nombre de petits)
  final String issueNaissance;      // issue_naissance ('vivant', 'mort_ne')
  final bool isSynced;       // est_synchronise
  final DateTime updatedAt;  // date_mise_a_jour

  NaissanceModel({
    required this.id,
    required this.farmId,
    required this.motherId,
    required this.birthDate,
    required this.nombreEnfants ,
    required this.issueNaissance,
    this.isSynced = false,
    required this.updatedAt,
  });

  // ==========================================
  // 1. CONVERTIR VERS / DEPUIS SQLITE (Map)
  // ==========================================

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'id_ferme': farmId,
      'id_mere': motherId,
      'date_naissance': birthDate.toIso8601String(),
      'nombre_enfants': nombreEnfants,
      'issue_naissance': issueNaissance,
      'est_synchronise': isSynced ? 1 : 0,
      'date_mise_a_jour': updatedAt.toIso8601String(),
    };
  }

  factory NaissanceModel.fromMap(Map<String, dynamic> map) {
    return NaissanceModel(
      id: map['id'] as String,
      farmId: map['id_ferme'] as String,
      motherId: map['id_mere'] as String,
      birthDate: DateTime.parse(map['date_naissance'] as String),
      nombreEnfants: map['nombreEnfants'] as int,
      issueNaissance: map['issueNaissance'] as String,
      isSynced: (map['est_synchronise'] as int) == 1,
      updatedAt: DateTime.parse(map['date_mise_a_jour'] as String),
    );
  }

  // ==========================================
  // 2. CONVERTIR VERS / DEPUIS L'API (JSON)
  // ==========================================

  Map<String, dynamic> toJson() => toMap();

  factory NaissanceModel.fromJson(Map<String, dynamic> json) => NaissanceModel.fromMap(json);
}