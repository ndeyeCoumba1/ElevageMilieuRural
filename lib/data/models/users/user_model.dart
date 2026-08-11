class UserModel {
  final String id;
  final String username;
  final String email;
  final String passwordHash;
  final String role; // 'administrateur', 'collecteur', 'eleveur'
  final DateTime createdAt;
  final DateTime updatedAt;

  UserModel({
    required this.id,
    required this.username,
    required this.email,
    required this.passwordHash,
    required this.role,
    required this.createdAt,
    required this.updatedAt,
  });

  // ==========================================
  // 1. CONVERTIR VERS / DEPUIS SQLITE (Map)
  // ==========================================

// Transforme un objet Dart en Map (clé/valeur) pour l'enregistrer dans SQLite

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nom_utilisateur': username,     
      'email': email,
      'mot_de_passe_hash': passwordHash, 
      'role': role,
      'date_creation': createdAt.toIso8601String(), 
      'date_mise_a_jour': updatedAt.toIso8601String(),
    };
  }

  // Crée l'objet UserModel à partir des données de SQLite
  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] as String,
      username: map['nom_utilisateur'] as String, 
       email: map['email'] as String,     
      passwordHash: map['mot_de_passe_hash'] as String, 
      role: map['role'] as String,
      createdAt: DateTime.parse(map['date_creation'] as String), 
      updatedAt: DateTime.parse(map['date_mise_a_jour'] as String),
    );
  }

  // ==========================================
  // 2. CONVERTIR VERS / DEPUIS L'API (JSON)
  // ==========================================

  // Ces méthodes servent à la communication avec FastAPI
  // Convertit l'objet en Map pour l'envoi en JSON à l'API

  Map<String, dynamic> toJson() => toMap();

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel.fromMap(json);
}