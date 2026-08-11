class VaccinationModel {
  final String id;
  final String idAnimal;
  final String nomVaccin;
  final DateTime dateVaccination;
  final DateTime? dateProchainVaccination; // Optionnel (pour les rappels)
  final String? nomVeterinaire;            // Optionnel
  final bool isSynced;
  final DateTime updatedAt;

  VaccinationModel({
    required this.id,
    required this.idAnimal,
    required this.nomVaccin,
    required this.dateVaccination,
    this.dateProchainVaccination,
    this.nomVeterinaire,
    this.isSynced = false,
    required this.updatedAt,
  });

  // ==========================================
  // 1. CONVERTIR VERS / DEPUIS SQLITE (Map)
  // ==========================================

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'id_animal': idAnimal,
      'nom_vaccin': nomVaccin,
      'date_vaccination': dateVaccination.toIso8601String(),
      'date_prochain_vaccination': dateProchainVaccination?.toIso8601String(), // Convertit si non nul
      'nom_veterinaire': nomVeterinaire,
      'est_synchronise': isSynced ? 1 : 0,
      'date_mise_a_jour': updatedAt.toIso8601String(),
    };
  }

  factory VaccinationModel.fromMap(Map<String, dynamic> map) {
    return VaccinationModel(
      id: map['id'] as String,
      idAnimal: map['id_animal'] as String,
      nomVaccin: map['nom_vaccin'] as String,
      dateVaccination: DateTime.parse(map['date_vaccination'] as String),
      dateProchainVaccination: map['date_prochain_vaccination'] == null
          ? null
          : DateTime.parse(map['date_prochain_vaccination'] as String),
      nomVeterinaire: map['nom_veterinaire'] as String?,
      isSynced: (map['est_synchronise'] as int) == 1,
      updatedAt: DateTime.parse(map['date_mise_a_jour'] as String),
    );
  }

  // ==========================================
  // 2. CONVERTIR VERS / DEPUIS L'API (JSON)
  // ==========================================

  Map<String, dynamic> toJson() => toMap();

  factory VaccinationModel.fromJson(Map<String, dynamic> json) => VaccinationModel.fromMap(json);
}