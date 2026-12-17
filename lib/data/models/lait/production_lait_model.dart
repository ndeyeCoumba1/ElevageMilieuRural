class ProductionLaitModel {
  final String id;
  final String farmId;         
  final String? animalId;       
  final DateTime dateTraite;    
  final String periode;        
  final double quantiteLitres;  
  final String? destination;   
  final String? observations;
  final bool isSynced;          
  final DateTime updatedAt;    

  ProductionLaitModel({
    required this.id,
    required this.farmId,
    this.animalId,
    required this.dateTraite,
    this.periode = 'Matin',
    required this.quantiteLitres,
    this.destination,
    this.observations,
    this.isSynced = false,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'id_ferme': farmId,
      'id_animal': animalId,
      'date_traite': dateTraite.toIso8601String(),
      'periode': periode,
      'quantite_litres': quantiteLitres,
      'destination': destination,
      'observations': observations,
      'est_synchronise': isSynced ? 1 : 0,
      'date_mise_a_jour': updatedAt.toIso8601String(),
    };
  }

  factory ProductionLaitModel.fromMap(Map<String, dynamic> map) {
    final rawSync = map['est_synchronise'];
    return ProductionLaitModel(
      id: map['id'] as String,
      farmId: map['id_ferme'] as String,
      animalId: map['id_animal'] as String?,
      dateTraite: DateTime.parse(map['date_traite'] as String),
      periode: (map['periode'] as String?) ?? 'Matin',
      quantiteLitres: (map['quantite_litres'] as num).toDouble(),
      destination: map['destination'] as String?,
      observations: map['observations'] as String?,
      isSynced: rawSync == 1 || rawSync == true,
      updatedAt: DateTime.parse(map['date_mise_a_jour'] as String),
    );
  }
}
