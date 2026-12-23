/// Règles de correspondance entre le type d'une ferme et les espèces animales autorisées.
class ElevageRules {
  static const List<String> toutesEspeces = [
    'Bovins',
    'Ovins',
    'Caprins',
    'Volailles',
  ];

  /// Retourne la liste des espèces animales autorisées pour un type de ferme.
  /// Accepte aussi l'ancien libellé 'Avicoles' pour compatibilité avec les données existantes.
  static List<String> especesAutoriseesPourFerme(String? typeFerme) {
    final t = (typeFerme ?? '').trim().toLowerCase();
    if (t.isEmpty || t.contains('mixte')) {
      return toutesEspeces;
    }
    if (t.contains('bovin')) return const ['Bovins'];
    if (t.contains('ovin') || t.contains('mouton')) return const ['Ovins'];
    if (t.contains('caprin') || t.contains('chevre') || t.contains('chèvre')) {
      return const ['Caprins'];
    }
    if (t.contains('volaille') || t.contains('avicole') || t.contains('poulet')) {
      return const ['Volailles'];
    }
    return toutesEspeces;
  }

  /// Indique si la ferme pratique un élevage mixte (plusieurs espèces).
  static bool estFermeMixte(String? typeFerme) {
    return especesAutoriseesPourFerme(typeFerme).length > 1;
  }

  /// Vérifie si un animal appartient à une espèce autorisée pour le type de ferme donné.
  static bool animalAutoriseDansFerme(String? animalType, String? typeFerme) {
    final autorisees = especesAutoriseesPourFerme(typeFerme);
    if (autorisees.length == toutesEspeces.length) return true;

    final cible = autorisees.first;
    final a = (animalType ?? '').trim().toLowerCase();
    switch (cible) {
      case 'Bovins':
        return a.contains('bovin') || a.contains('vache');
      case 'Ovins':
        return a.contains('ovin') || a.contains('mouton');
      case 'Caprins':
        return a.contains('caprin') || a.contains('chevre') || a.contains('chèvre');
      case 'Volailles':
        return a.contains('volaille') || a.contains('avicole') || a.contains('poulet');
      default:
        return true;
    }
  }
}
