class UserModel {
  final String id;
  final String username;
  final String telephone;
  final String passwordHash; // Stocke le code PIN à 6 chiffres
  final String role; // 'administrateur', 'collecteur', 'eleveur'
  final DateTime createdAt;
  final DateTime updatedAt;

  UserModel({
    required this.id,
    required this.username,
    required this.telephone,
    required this.passwordHash,
    required this.role,
    required this.createdAt,
    required this.updatedAt,
  });

  // ==========================================
  // 1. CONVERTIR VERS / DEPUIS SQLITE (Map)
  // ==========================================

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nom_utilisateur': username,     
      'email': telephone, // Stocké dans la colonne SQLite 
      'mot_de_passe_hash': passwordHash, 
      'role': role,
      'date_creation': createdAt.toIso8601String(), 
      'date_mise_a_jour': updatedAt.toIso8601String(),
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] as String,
      username: map['nom_utilisateur'] as String,
      telephone: (map['email'] ?? map['telephone'] ?? '') as String,
      passwordHash: map['mot_de_passe_hash'] as String,
      role: map['role'] as String,
      createdAt: DateTime.parse(map['date_creation'] as String),
      updatedAt: DateTime.parse(map['date_mise_a_jour'] as String),
    );
  }

  // ==========================================
  // 2. CONVERTIR VERS / DEPUIS L'API (JSON)
  // ==========================================

  Map<String, dynamic> toJson() => toMap();

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel.fromMap(json);
}