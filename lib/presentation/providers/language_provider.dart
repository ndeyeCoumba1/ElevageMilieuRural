import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LangueOption {
  final String code;      // 'wo', 'ff', 'srr', 'fr'
  final String label;     // 'Wolof', 'Pulaar', 'Sérère', 'Français'
  final String shortCode; // 'WO', 'FF', 'SRR', 'FR'
  final String subtitle;
  final bool hasAudio;

  const LangueOption({
    required this.code,
    required this.label,
    required this.shortCode,
    required this.subtitle,
    required this.hasAudio,
  });
}

class LanguageProvider extends ChangeNotifier {
  static const String _prefKey = 'selected_app_language';

  static const List<LangueOption> languesDisponibles = [
    LangueOption(
      code: 'wo',
      label: 'Wolof',
      shortCode: 'WO',
      subtitle: 'Consignes vocales en Wolof',
      hasAudio: true,
    ),
    LangueOption(
      code: 'ff',
      label: 'Pulaar',
      shortCode: 'FF',
      subtitle: 'Consignes vocales en Pulaar',
      hasAudio: true,
    ),
    LangueOption(
      code: 'srr',
      label: 'Sérère',
      shortCode: 'SRR',
      subtitle: 'Consignes vocales en Sérère',
      hasAudio: true,
    ),
  ];

  String _languageCode = 'wo'; // Wolof par défaut pour le guidage vocal

  String get languageCode => _languageCode;

  LangueOption get currentLangue => languesDisponibles.firstWhere(
        (l) => l.code == _languageCode,
        orElse: () => languesDisponibles.first,
      );

  LanguageProvider() {
    _chargerLangue();
  }

  Future<void> _chargerLangue() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_prefKey);
    if (saved != null && languesDisponibles.any((l) => l.code == saved)) {
      _languageCode = saved;
    } else {
      _languageCode = 'wo';
      await prefs.setString(_prefKey, 'wo');
    }
    notifyListeners();
  }

  Future<void> changerLangue(String code) async {
    if (!languesDisponibles.any((l) => l.code == code)) return;
    _languageCode = code;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefKey, code);
  }
}
