import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../../../core/constants/elevage_rules.dart';
import '../../../core/services/audio_guide_service.dart';
import '../../../data/datasources/local/dao/animal_dao.dart';
import '../../../data/models/animal/animal_model.dart';
import '../../../data/models/ferme/ferme_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/ferme_provider.dart';
import '../../providers/animal_provider.dart';

class AjouterAnimalScreen extends StatefulWidget {
  const AjouterAnimalScreen({super.key});

  @override
  State<AjouterAnimalScreen> createState() => _AjouterAnimalScreenState();
}

class _AjouterAnimalScreenState extends State<AjouterAnimalScreen> {
  final _earTagController = TextEditingController();
  final _poidsController = TextEditingController(text: '45');
  final AnimalDao _animalDao = AnimalDao();

  String? _selectedFarmId;
  String _selectedType = 'Ovins';
  String _selectedSexe = 'Femelle';
  String _selectedRace = 'Ladoum';
  String _selectedStatutSante = 'Sain';
  DateTime _selectedDateNaissance = DateTime.now();
  bool _showMoreInfo = false;
  String? _selectedMereId;
  String? _selectedPereId;
  String? _photoMode; // null = photo de la race par défaut, 'camera' ou 'galerie'
  String? _customPhotoPath;
  final ImagePicker _picker = ImagePicker();

  Future<void> _prendreOuChoisirPhoto(ImageSource source) async {
    try {
      final XFile? file = await _picker.pickImage(
        source: source,
        imageQuality: 60,
        maxWidth: 600,
        maxHeight: 600,
        requestFullMetadata: false,
      );
      if (file != null && mounted) {
        setState(() {
          _customPhotoPath = file.path;
          _photoMode = source == ImageSource.camera ? 'camera' : 'galerie';
        });
        _playAudioHint("Photo de l'animal enregistrée avec succès !");
      }
    } catch (e) {
      if (mounted) {
        _playAudioHint("Impossible d'ouvrir l'appareil photo ou la galerie.");
      }
    }
  }

  final List<Map<String, String>> _especesList = [
    {
      'label': 'Bovins',
      'value': 'Bovins',
      'emoji': '🐄',
      'image': 'assets/images/type_bovins.jpg',
    },
    {
      'label': 'Ovins',
      'value': 'Ovins',
      'emoji': '🐑',
      'image': 'assets/images/type_ovins.jpg',
    },
    {
      'label': 'Caprins',
      'value': 'Caprins',
      'emoji': '🐐',
      'image': 'assets/images/type_caprins.jpg',
    },
    {
      'label': 'Volailles',
      'value': 'Volailles',
      'emoji': '🐓',
      'image': 'assets/images/type_avicoles.jpg',
    },
  ];

  final Map<String, List<Map<String, String>>> _racesParEspece = {
    'Ovins': [
      {
        'name': 'Ladoum',
        'emoji': '🐑',
        'desc': 'Grande race de prestige',
        'image': 'assets/images/type_ovins.jpg',
      },
      {
        'name': 'Bali-bali',
        'emoji': '🐑',
        'desc': 'Grand mouton sahélien',
        'image': 'assets/images/race_balibali.jpg',
      },
      {
        'name': 'Touabire',
        'emoji': '🐑',
        'desc': 'Mouton blanc du Sahel',
        'image': 'assets/images/race_touabire.jpg',
      },
      {
        'name': 'Peul-peul',
        'emoji': '🐑',
        'desc': 'Race rustique du Ferlo',
        'image': 'assets/images/race_peulpeul.jpg',
      },
      {
        'name': 'Djallonké',
        'emoji': '🐑',
        'desc': 'Race du Sud (Casamance)',
        'image': 'assets/images/race_djallonke.jpg',
      },
    ],
    'Bovins': [
      {
        'name': 'Zébu Gobra',
        'emoji': '🐄',
        'desc': 'Bovin du Ferlo et Cayor',
        'image': 'assets/images/race_gobra.jpg',
      },
      {
        'name': 'Ndama',
        'emoji': '🐄',
        'desc': 'Bovin résistant du Sud/Est',
        'image': 'assets/images/race_ndama.jpg',
      },
      {
        'name': 'Djakoré',
        'emoji': '🐄',
        'desc': 'Croisement Gobra x Ndama',
        'image': 'assets/images/race_djakore.jpg',
      },
      {
        'name': 'Montbéliarde / Holstein',
        'emoji': '🐄',
        'desc': 'Vache laitière',
        'image': 'assets/images/race_montbeliarde.jpg',
      },
      {
        'name': 'Guzerat',
        'emoji': '🐄',
        'desc': 'Race laitière et bouchère',
        'image': 'assets/images/race_guzerat.png',
      },
    ],
    'Caprins': [
      {
        'name': 'Chèvre du Sahel',
        'emoji': '🐐',
        'desc': 'Grande chèvre rustique',
        'image': 'assets/images/race_chevre_sahel.jpg',
      },
      {
        'name': 'Chèvre Djallonké',
        'emoji': '🐐',
        'desc': 'Chèvre naine du Sud',
        'image': 'assets/images/race_chevre_djallonke.jpg',
      },
      {
        'name': 'Chèvre Guerra',
        'emoji': '🐐',
        'desc': 'Race laitière sahélienne',
        'image': 'assets/images/race_chevre_guerra.jpg',
      },
      {
        'name': 'Chèvre Maradi',
        'emoji': '🐐',
        'desc': 'Chèvre rousse',
        'image': 'assets/images/race_chevre_maradi.jpg',
      },
    ],
    'Volailles': [
      {
        'name': 'Poulet Local (Guinar)',
        'emoji': '🐓',
        'desc': 'Volaille villageoise rustique',
        'image': 'assets/images/race_poulet_local.jpg',
      },
      {
        'name': 'Pondeuse',
        'emoji': '🐔',
        'desc': 'Production d\'œufs',
        'image': 'assets/images/race_pondeuse.jpg',
      },
      {
        'name': 'Poulet de Chair',
        'emoji': '🐤',
        'desc': 'Élevage rapide pour la viande',
        'image': 'assets/images/race_poulet_chair.jpg',
      },
      {
        'name': 'Pintade',
        'emoji': '🦃',
        'desc': 'Volaille rustique très prisée',
        'image': 'assets/images/race_pintade.jpg',
      },
      {
        'name': 'Dinde',
        'emoji': '🦃',
        'desc': 'Grande volaille de basse-cour',
        'image': 'assets/images/race_dinde.jpg',
      },
      {
        'name': 'Canard',
        'emoji': '🦆',
        'desc': 'Volaille aquatique',
        'image': 'assets/images/race_canard.jpg',
      },
    ],
  };

  final List<Map<String, dynamic>> _etatsSante = [
    {
      'label': 'Sain',
      'value': 'Sain',
      'icon': Icons.sentiment_very_satisfied_rounded,
      'color': const Color(0xFF157A2E),
      'bg': const Color(0xFFE7F6E8),
    },
    {
      'label': 'Malade',
      'value': 'Malade',
      'icon': Icons.sick_rounded,
      'color': const Color(0xFFD32F2F),
      'bg': const Color(0xFFFFEBEE),
    },
    {
      'label': 'Blessé',
      'value': 'Blessé',
      'icon': Icons.healing_rounded,
      'color': const Color(0xFFE65100),
      'bg': const Color(0xFFFFF3E0),
    },
    {
      'label': 'Soins',
      'value': 'En traitement',
      'icon': Icons.medical_services_rounded,
      'color': const Color(0xFF0277BD),
      'bg': const Color(0xFFE1F5FE),
    },
  ];

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      final codeUnique = await _animalDao.genererProchainNumeroBoucleUnique();
      if (mounted) {
        _earTagController.text = codeUnique;
        final userId = context.read<AuthProvider>().currentUser?.id;
        if (userId != null) {
          final fermeProv = context.read<FermeProvider>();
          final animalProv = context.read<AnimalProvider>();
          await fermeProv.chargerFermes(userId);
          if (fermeProv.fermes.isNotEmpty && mounted) {
            final firstFerme = fermeProv.fermes.first;
            setState(() {
              _selectedFarmId = firstFerme.id;
              _appliquerEspecePourFerme(firstFerme);
            });
            await animalProv.chargerAnimaux(firstFerme.id);
          }
        }
      }
    });
  }

  @override
  void dispose() {
    _earTagController.dispose();
    _poidsController.dispose();
    super.dispose();
  }

  void _playAudioHint(String message) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFF15732B),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        content: Row(
          children: [
            const Icon(Icons.volume_up_rounded, color: Colors.white, size: 26),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  String _getImageForType(String type) {
    for (final e in _especesList) {
      if (e['value'] == type) return e['image']!;
    }
    return 'assets/images/type_ovins.jpg';
  }

  String _getImageForSelectedRace() {
    final list = _racesParEspece[_selectedType];
    if (list != null) {
      for (final r in list) {
        if (r['name'] == _selectedRace && r['image'] != null) {
          return r['image']!;
        }
      }
    }
    return _getImageForType(_selectedType);
  }

  void _appliquerEspecePourFerme(FermeModel ferme) {
    final autorisees = ElevageRules.especesAutoriseesPourFerme(ferme.type);
    if (!autorisees.contains(_selectedType)) {
      _selectedType = autorisees.first;
      final defaultRaces = _racesParEspece[_selectedType];
      if (defaultRaces != null && defaultRaces.isNotEmpty) {
        _selectedRace = defaultRaces.first['name']!;
      }
      if (_selectedType == 'Volailles') {
        _poidsController.text = '1.5';
      } else if (_selectedType == 'Bovins') {
        _poidsController.text = '180';
      } else {
        _poidsController.text = '35';
      }
    }
  }

  void _ajusterPoids(double delta) {
    final current =
        double.tryParse(_poidsController.text.trim().replaceAll(',', '.')) ??
            (_selectedType == 'Volailles' ? 1.5 : 45.0);
    final next = (current + delta).clamp(0.1, 1500.0);
    setState(() {
      _poidsController.text =
          next == next.roundToDouble() ? next.toInt().toString() : next.toStringAsFixed(1);
    });
  }

  void _showFarmSelector(List<FermeModel> fermes) {
    if (fermes.isEmpty) {
      _playAudioHint("Vous n'avez pas encore de ferme. Créez d'abord une ferme.");
      return;
    }
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Row(
                children: [
                  Icon(Icons.warehouse_rounded, color: Color(0xFF157A2E), size: 28),
                  SizedBox(width: 10),
                  Text(
                    "Choisir la ferme de l'animal",
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF123C1E),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: fermes.length,
                  itemBuilder: (context, index) {
                    final f = fermes[index];
                    final isSelected = f.id == _selectedFarmId;
                    return Card(
                      elevation: 0,
                      color: isSelected ? const Color(0xFFE7F6E8) : const Color(0xFFF6F9F5),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: BorderSide(
                          color: isSelected ? const Color(0xFF157A2E) : Colors.grey.shade300,
                          width: isSelected ? 2 : 1,
                        ),
                      ),
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.asset(
                            'assets/images/mes_fermes.jpg',
                            width: 48,
                            height: 48,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) =>
                                const Text("🏡", style: TextStyle(fontSize: 28)),
                          ),
                        ),
                        title: Text(
                          f.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF123C1E),
                          ),
                        ),
                        subtitle: Text(f.description ?? "Élevage ${f.type}"),
                        trailing: isSelected
                            ? const Icon(Icons.check_circle_rounded, color: Color(0xFF157A2E), size: 26)
                            : null,
                        onTap: () async {
                          final animalProv = context.read<AnimalProvider>();
                          setState(() {
                            _selectedFarmId = f.id;
                            _selectedMereId = null;
                            _selectedPereId = null;
                            _appliquerEspecePourFerme(f);
                          });
                          Navigator.pop(ctx);
                          await animalProv.chargerAnimaux(f.id);
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showRaceSelector() {
    final racesDisponibles = _racesParEspece[_selectedType] ?? _racesParEspece['Ovins']!;
    final imageEspece = _getImageForType(_selectedType);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Icon(Icons.pets_rounded, color: Color(0xFF157A2E), size: 26),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      "Choisir la race ($_selectedType)",
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF123C1E),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: racesDisponibles.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, i) {
                    final r = racesDisponibles[i];
                    final rName = r['name']!;
                    final isSelected = _selectedRace == rName;
                    return ListTile(
                      tileColor: isSelected ? const Color(0xFFE7F6E8) : const Color(0xFFF5F8F5),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: BorderSide(
                          color: isSelected ? const Color(0xFF157A2E) : Colors.grey.shade300,
                          width: isSelected ? 2 : 1,
                        ),
                      ),
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.asset(
                          r['image'] ?? imageEspece,
                          width: 46,
                          height: 46,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) =>
                              Text(r['emoji']!, style: const TextStyle(fontSize: 24)),
                        ),
                      ),
                      title: Text(
                        rName,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF123C1E),
                        ),
                      ),
                      subtitle: Text(
                        r['desc'] ?? '',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey.shade700,
                        ),
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.volume_up_rounded, color: Color(0xFF157A2E)),
                        onPressed: () => _playAudioHint("Race $rName : ${r['desc']}"),
                      ),
                      onTap: () {
                        setState(() {
                          _selectedRace = rName;
                        });
                        Navigator.pop(ctx);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _simulateQrScan() async {
    final prochainUnique = await _animalDao.genererProchainNumeroBoucleUnique();
    if (!mounted) return;
    setState(() {
      _earTagController.text = prochainUnique;
    });
    _playAudioHint("Numéro de boucle unique généré : $prochainUnique");
  }

  Future<void> _pickDateNaissance() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDateNaissance,
      firstDate: DateTime(2012),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(primary: Color(0xFF157A2E)),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _selectedDateNaissance = picked;
      });
    }
  }

  Future<void> _submit(AnimalProvider animalProvider, List<FermeModel> fermes) async {
    if (_selectedFarmId == null && fermes.isNotEmpty) {
      _selectedFarmId = fermes.first.id;
    }

    if (_selectedFarmId == null) {
      _playAudioHint("Veuillez d'abord créer une ferme dans le menu Mes Fermes.");
      return;
    }

    final earTag = _earTagController.text.trim().isEmpty
        ? await _animalDao.genererProchainNumeroBoucleUnique()
        : _earTagController.text.trim().toUpperCase();

    // Vérifier que le numéro de boucle est unique
    final existeDeja = await _animalDao.numeroBoucleExiste(earTag);
    if (existeDeja) {
      final suggestion = await _animalDao.genererProchainNumeroBoucleUnique();
      if (mounted) {
        _playAudioHint(
          "⚠ Le numéro de boucle $earTag existe déjà ! Essayez par exemple $suggestion.",
        );
      }
      return;
    }

    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    final newAnimal = AnimalModel(
      id: const Uuid().v4(),
      farmId: _selectedFarmId!,
      earTag: earTag,
      type: _selectedType,
      sexe: _selectedSexe,
      race: _selectedRace,
      dateNaissance: _selectedDateNaissance,
      mereId: _selectedMereId,
      pereId: _selectedPereId,
      statutSante: _selectedStatutSante,
      poids: double.tryParse(_poidsController.text.trim().replaceAll(',', '.')) ??
          (_selectedType == 'Volailles' ? 1.5 : 45.0),
      isSynced: false,
      updatedAt: DateTime.now(),
    );

    final success = await animalProvider.ajouterAnimal(newAnimal);

    if (success) {
      if (_customPhotoPath != null) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('animal_photo_${newAnimal.id}', _customPhotoPath!);
      }
      messenger.showSnackBar(
        SnackBar(
          content: Text("Animal $earTag ($_selectedRace) enregistré avec succès !"),
          backgroundColor: const Color(0xFF15732B),
        ),
      );
      navigator.pop();
    }
  }

  Widget _buildGreenCircleIcon(IconData icon) {
    return Container(
      width: 42,
      height: 42,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: Color(0xFF157A2E),
      ),
      child: Icon(icon, color: Colors.white, size: 22),
    );
  }

  Widget _buildRequiredTitle(String title, {bool required = true}) {
    return RichText(
      text: TextSpan(
        text: title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w900,
          color: Color(0xFF123C1E),
        ),
        children: required
            ? const [
                TextSpan(
                  text: " *",
                  style: TextStyle(
                    color: Color(0xFFC62828),
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ]
            : const [],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final fermeProvider = context.watch<FermeProvider>();
    final animalProvider = context.watch<AnimalProvider>();
    final fermes = fermeProvider.fermes;
    final tousAnimaux = animalProvider.animaux;

    final femelles = tousAnimaux.where((a) => a.sexe.toLowerCase() == 'femelle').toList();
    final males = tousAnimaux.where((a) => a.sexe.toLowerCase() != 'femelle').toList();

    if (_selectedFarmId == null && fermes.isNotEmpty) {
      _selectedFarmId = fermes.first.id;
    }

    FermeModel? currentFerme;
    for (final f in fermes) {
      if (f.id == _selectedFarmId) {
        currentFerme = f;
        break;
      }
    }

    final especesAutorisees = ElevageRules.especesAutoriseesPourFerme(currentFerme?.type);
    final especesAffichees = _especesList
        .where((e) => especesAutorisees.contains(e['value']))
        .toList();
    if (!especesAutorisees.contains(_selectedType) && especesAffichees.isNotEmpty) {
      _selectedType = especesAffichees.first['value']!;
      final defaultRaces = _racesParEspece[_selectedType];
      if (defaultRaces != null && defaultRaces.isNotEmpty) {
        _selectedRace = defaultRaces.first['name']!;
      }
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF3F4EE),
      // ====================================================
      // BARRE SUPÉRIEURE VERTE (← | 🐄 | Ajouter un animal | 🔊)
      // ====================================================
      appBar: AppBar(
        backgroundColor: const Color(0xFF15732B),
        toolbarHeight: 62,
        elevation: 2,
        automaticallyImplyLeading: false,
        titleSpacing: 8,
        title: Row(
          children: [
            IconButton(
              icon: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 28),
              onPressed: () => Navigator.pop(context),
            ),
            Container(width: 1.2, height: 26, color: Colors.white54),
            const SizedBox(width: 10),
            const Icon(Icons.pets_rounded, color: Colors.white, size: 28),
            const SizedBox(width: 10),
            Container(width: 1.2, height: 26, color: Colors.white54),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                "Ajouter un animal",
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 20,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12.0),
            child: InkWell(
              borderRadius: BorderRadius.circular(24),
              onTap: () => AudioGuideService.play(
                context,
                audioKey: 'ajouter_animal',
                fallbackText:
                    "Choisissez la ferme, touchez la photo de l'espèce, indiquez si c'est une femelle ou un mâle, sa race, son numéro de boucle, sa santé et son poids, puis appuyez sur Enregistrer.",
              ),
              child: Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF55B948),
                  border: Border.all(color: Colors.white38, width: 1.5),
                ),
                child: const Icon(Icons.volume_up_rounded, color: Colors.white, size: 24),
              ),
            ),
          ),
        ],
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 10.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ====================================================
              // 1. BANNIÈRE ILLUSTRÉE EN HAUT
              // ====================================================
              Container(
                height: 112,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(
                        'assets/images/type_mixte.jpg',
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => Container(
                          color: const Color(0xFF1F7A38),
                        ),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.black.withValues(alpha: 0.05),
                              const Color(0xFF0F4C1E).withValues(alpha: 0.85),
                            ],
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                          ),
                        ),
                      ),
                      const Positioned(
                        right: 14,
                        top: 16,
                        bottom: 14,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              "Enregistrez votre\nanimal",
                              textAlign: TextAlign.right,
                              style: TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                                height: 1.15,
                              ),
                            ),
                            SizedBox(height: 6),
                            Text(
                              "Suivez l'identité et la santé\nde votre cheptel",
                              textAlign: TextAlign.right,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFFDFF6E2),
                                height: 1.15,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),

              // ====================================================
              // 2. CARTE : FERME D'APPARTENANCE *
              // ====================================================
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => _showFarmSelector(fermes),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.asset(
                          'assets/images/mes_fermes.jpg',
                          width: 66,
                          height: 58,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) =>
                              _buildGreenCircleIcon(Icons.warehouse_rounded),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildRequiredTitle("Ferme de l'animal"),
                            const SizedBox(height: 4),
                            Text(
                              currentFerme?.name ?? "Choisir une ferme",
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF157A2E),
                              ),
                            ),
                            Text(
                              currentFerme?.description ?? "Touchez pour changer de ferme",
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE7F6E8),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              "Changer",
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF157A2E),
                              ),
                            ),
                            SizedBox(width: 2),
                            Icon(Icons.expand_more_rounded, color: Color(0xFF157A2E), size: 18),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),

              // ====================================================
              // 3. CARTE : ESPÈCE DE L'ANIMAL * (4 PHOTOS RÉELLES)
              // ====================================================
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        _buildGreenCircleIcon(Icons.pets_rounded),
                        const SizedBox(width: 12),
                        _buildRequiredTitle("Espèce de l'animal"),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        ...especesAffichees.map((esp) {
                          final String val = esp['value']!;
                          final bool isSelected = _selectedType == val;
                          final Widget card = Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 3),
                            child: GestureDetector(
                              onTap: () {
                                setState(() {
                                  _selectedType = val;
                                  final defaultRaces = _racesParEspece[val];
                                  if (defaultRaces != null && defaultRaces.isNotEmpty) {
                                    _selectedRace = defaultRaces.first['name']!;
                                  }
                                  if (val == 'Volailles') {
                                    _poidsController.text = '1.5';
                                  } else if (val == 'Bovins') {
                                    _poidsController.text = '180';
                                  } else {
                                    _poidsController.text = '35';
                                  }
                                });
                              },
                              child: Container(
                                height: 98,
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? const Color(0xFFE7F6E8)
                                      : const Color(0xFFFAFAFA),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: isSelected
                                        ? const Color(0xFF157A2E)
                                        : Colors.grey.shade300,
                                    width: isSelected ? 2 : 1,
                                  ),
                                ),
                                child: Stack(
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.all(4.0),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.stretch,
                                        children: [
                                          Expanded(
                                            child: ClipRRect(
                                              borderRadius: BorderRadius.circular(10),
                                              child: Image.asset(
                                                esp['image']!,
                                                fit: BoxFit.cover,
                                                errorBuilder: (_, _, _) => Center(
                                                  child: Text(
                                                    esp['emoji']!,
                                                    style: const TextStyle(fontSize: 28),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          FittedBox(
                                            fit: BoxFit.scaleDown,
                                            child: Text(
                                              esp['label']!,
                                              textAlign: TextAlign.center,
                                              style: TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w800,
                                                color: isSelected
                                                    ? const Color(0xFF123C1E)
                                                    : Colors.black87,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (isSelected)
                                      Positioned(
                                        top: 3,
                                        right: 3,
                                        child: Container(
                                          decoration: const BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: Colors.white,
                                          ),
                                          child: const Icon(
                                            Icons.check_circle_rounded,
                                            color: Color(0xFF157A2E),
                                            size: 18,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          );
                          return especesAffichees.length == 1
                              ? SizedBox(width: 112, child: card)
                              : Expanded(child: card);
                        }),
                        if (especesAffichees.length == 1)
                          Expanded(
                            child: Container(
                              margin: const EdgeInsets.only(left: 10),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF1F8F2),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: const Color(0xFFC8E6C9)),
                              ),
                              child: Text(
                                "Ferme spécialisée (${especesAffichees.first['label']}) : seule cette espèce est autorisée.",
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF1B5E20),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),

              // ====================================================
              // 4. CARTE : SEXE * & RACE DE L'ANIMAL *
              // ====================================================
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        _buildGreenCircleIcon(Icons.wc_rounded),
                        const SizedBox(width: 12),
                        _buildRequiredTitle("Sexe & Race"),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: _buildSexeCard(
                            label: "Femelle (Mère)",
                            icon: Icons.female_rounded,
                            isSelected: _selectedSexe == 'Femelle',
                            onTap: () => setState(() => _selectedSexe = 'Femelle'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _buildSexeCard(
                            label: "Mâle (Père)",
                            icon: Icons.male_rounded,
                            isSelected: _selectedSexe == 'Mâle',
                            onTap: () => setState(() => _selectedSexe = 'Mâle'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    // Sélecteur de Race illustré
                    InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: _showRaceSelector,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF3FAF4),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFFA5D6A7), width: 1.4),
                        ),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Image.asset(
                                _getImageForSelectedRace(),
                                width: 48,
                                height: 42,
                                fit: BoxFit.cover,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Race sélectionnée ($_selectedType)",
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.grey.shade700,
                                    ),
                                  ),
                                  Text(
                                    _selectedRace,
                                    style: const TextStyle(
                                      fontSize: 16.5,
                                      fontWeight: FontWeight.w900,
                                      color: Color(0xFF123C1E),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.swap_horiz_rounded,
                              color: Color(0xFF157A2E),
                              size: 24,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),

              // ====================================================
              // 5. CARTE : NUMÉRO DE BOUCLE * & DATE DE NAISSANCE *
              // ====================================================
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    // Numéro de boucle
                    Row(
                      children: [
                        _buildGreenCircleIcon(Icons.sell_rounded),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildRequiredTitle("Numéro de boucle / bague"),
                              const SizedBox(height: 6),
                              SizedBox(
                                height: 42,
                                child: TextField(
                                  controller: _earTagController,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w900,
                                    color: Color(0xFF123C1E),
                                  ),
                                  decoration: InputDecoration(
                                    hintText: "Ex : SN-101",
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 8,
                                    ),
                                    suffixIcon: IconButton(
                                      icon: const Icon(
                                        Icons.qr_code_scanner_rounded,
                                        color: Color(0xFF157A2E),
                                        size: 22,
                                      ),
                                      tooltip: "Scanner / Générer un numéro",
                                      onPressed: _simulateQrScan,
                                    ),
                                    filled: true,
                                    fillColor: Colors.white,
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(24),
                                      borderSide: BorderSide(color: Colors.grey.shade400, width: 1.2),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(24),
                                      borderSide: const BorderSide(color: Color(0xFF157A2E), width: 1.8),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // Date de naissance
                    Row(
                      children: [
                        _buildGreenCircleIcon(Icons.calendar_month_rounded),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildRequiredTitle("Date de naissance"),
                              const SizedBox(height: 6),
                              InkWell(
                                borderRadius: BorderRadius.circular(24),
                                onTap: _pickDateNaissance,
                                child: Container(
                                  height: 42,
                                  padding: const EdgeInsets.symmetric(horizontal: 16),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(24),
                                    border: Border.all(color: Colors.grey.shade400, width: 1.2),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        DateFormat('dd / MM / yyyy').format(_selectedDateNaissance),
                                        style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w800,
                                          color: Color(0xFF123C1E),
                                        ),
                                      ),
                                      const Icon(
                                        Icons.edit_calendar_rounded,
                                        color: Color(0xFF157A2E),
                                        size: 20,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),

              // ====================================================
              // 6. CARTE : ÉTAT DE SANTÉ * & POIDS (KG)
              // ====================================================
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        _buildGreenCircleIcon(Icons.favorite_rounded),
                        const SizedBox(width: 12),
                        _buildRequiredTitle("État de santé"),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: _etatsSante.map((etat) {
                        final String val = etat['value'] as String;
                        final bool isSelected = _selectedStatutSante == val;
                        final Color mainColor = etat['color'] as Color;
                        final Color bgColor = etat['bg'] as Color;
                        return Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 3),
                            child: GestureDetector(
                              onTap: () {
                                setState(() {
                                  _selectedStatutSante = val;
                                });
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
                                decoration: BoxDecoration(
                                  color: isSelected ? bgColor : const Color(0xFFFAFAFA),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: isSelected ? mainColor : Colors.grey.shade300,
                                    width: isSelected ? 2 : 1,
                                  ),
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      etat['icon'] as IconData,
                                      size: 28,
                                      color: mainColor,
                                    ),
                                    const SizedBox(height: 4),
                                    FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Text(
                                        etat['label'] as String,
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w900,
                                          color: isSelected ? mainColor : Colors.black87,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 12),
                    // Ligne Poids de l'animal (- 45 + kg)
                    Row(
                      children: [
                        _buildGreenCircleIcon(Icons.scale_rounded),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _buildRequiredTitle("Poids de l'animal", required: false),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF7F9F6),
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(color: Colors.grey.shade300),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              InkWell(
                                borderRadius: BorderRadius.circular(18),
                                onTap: () => _ajusterPoids(-0.5),
                                child: Container(
                                  width: 30,
                                  height: 30,
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Color(0xFF157A2E),
                                  ),
                                  child: const Icon(Icons.remove, color: Colors.white, size: 18),
                                ),
                              ),
                              SizedBox(
                                width: 64,
                                child: TextField(
                                  controller: _poidsController,
                                  textAlign: TextAlign.center,
                                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                  inputFormatters: [
                                    FilteringTextInputFormatter.allow(RegExp(r'^\d*[\.,]?\d*')),
                                  ],
                                  style: const TextStyle(
                                    fontSize: 16.5,
                                    fontWeight: FontWeight.w900,
                                    color: Color(0xFF123C1E),
                                  ),
                                  decoration: const InputDecoration(
                                    border: InputBorder.none,
                                    isDense: true,
                                    contentPadding: EdgeInsets.symmetric(vertical: 4),
                                  ),
                                ),
                              ),
                              InkWell(
                                borderRadius: BorderRadius.circular(18),
                                onTap: () => _ajusterPoids(0.5),
                                child: Container(
                                  width: 30,
                                  height: 30,
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Color(0xFF157A2E),
                                  ),
                                  child: const Icon(Icons.add, color: Colors.white, size: 18),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Text(
                          "kg",
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF123C1E),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),

              // ====================================================
              // 7. GÉNÉALOGIE : MÈRE & PÈRE (OPTIONNEL)
              // ====================================================
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () {
                        setState(() {
                          _showMoreInfo = !_showMoreInfo;
                        });
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        child: Row(
                          children: [
                            _buildGreenCircleIcon(Icons.account_tree_rounded),
                            const SizedBox(width: 12),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Parents : Mère & Père (optionnel)",
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w900,
                                      color: Color(0xFF123C1E),
                                    ),
                                  ),
                                  Text(
                                    "Pour suivre la lignée et la généalogie",
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              _showMoreInfo
                                  ? Icons.keyboard_arrow_up_rounded
                                  : Icons.keyboard_arrow_down_rounded,
                              color: const Color(0xFF157A2E),
                              size: 26,
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (_showMoreInfo)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                        child: Column(
                          children: [
                            const Divider(),
                            const SizedBox(height: 6),
                            DropdownButtonFormField<String?>(
                              initialValue: _selectedMereId,
                              isExpanded: true,
                              decoration: InputDecoration(
                                labelText: "Mère (Femelles de la ferme)",
                                prefixIcon: const Icon(Icons.female_rounded, color: Color(0xFF157A2E)),
                                isDense: true,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              items: [
                                const DropdownMenuItem<String?>(
                                  value: null,
                                  child: Text(
                                    "Non spécifiée",
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                ...femelles.map((f) {
                                  return DropdownMenuItem<String?>(
                                    value: f.id,
                                    child: Text(
                                      "${f.earTag} (${f.race})",
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  );
                                }),
                              ],
                              onChanged: (val) => setState(() => _selectedMereId = val),
                            ),
                            const SizedBox(height: 10),
                            DropdownButtonFormField<String?>(
                              initialValue: _selectedPereId,
                              isExpanded: true,
                              decoration: InputDecoration(
                                labelText: "Père (Mâles de la ferme)",
                                prefixIcon: const Icon(Icons.male_rounded, color: Color(0xFF157A2E)),
                                isDense: true,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              items: [
                                const DropdownMenuItem<String?>(
                                  value: null,
                                  child: Text(
                                    "Non spécifié",
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                ...males.map((m) {
                                  return DropdownMenuItem<String?>(
                                    value: m.id,
                                    child: Text(
                                      "${m.earTag} (${m.race})",
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  );
                                }),
                              ],
                              onChanged: (val) => setState(() => _selectedPereId = val),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 10),

              // ====================================================
              // 7-BIS. CARTE : PHOTO DE L'ANIMAL (PRENDRE / CHOISIR OU RACE AUTO)
              // ====================================================
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        _buildGreenCircleIcon(Icons.camera_alt_rounded),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildRequiredTitle("Photo de l'animal", required: false),
                        ),
                        if (_photoMode != null)
                          TextButton.icon(
                            onPressed: () {
                              setState(() {
                                _photoMode = null;
                                _customPhotoPath = null;
                              });
                              _playAudioHint("Photo personnalisée retirée : l'image de la race $_selectedRace sera utilisée.");
                            },
                            icon: const Icon(Icons.refresh_rounded, size: 16, color: Color(0xFF157A2E)),
                            label: const Text(
                              "Image race",
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF157A2E),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        // Aperçu de l'image qui sera utilisée (photo réelle ou image de la race)
                        SizedBox(
                          width: 78,
                          height: 78,
                          child: Stack(
                            children: [
                              Positioned.fill(
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(14),
                                  child: _customPhotoPath != null && File(_customPhotoPath!).existsSync()
                                      ? Image.file(
                                          File(_customPhotoPath!),
                                          fit: BoxFit.cover,
                                        )
                                      : Image.asset(
                                          _getImageForSelectedRace(),
                                          fit: BoxFit.cover,
                                        ),
                                ),
                              ),
                              Positioned(
                                right: 4,
                                bottom: 4,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF157A2E),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    _customPhotoPath == null ? "Auto" : "Photo ✓",
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        // 2 boutons : Prendre une photo (Caméra) / Choisir une photo (Galerie)
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: InkWell(
                                      borderRadius: BorderRadius.circular(12),
                                      onTap: () => _prendreOuChoisirPhoto(ImageSource.camera),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
                                        decoration: BoxDecoration(
                                          color: _photoMode == 'camera'
                                              ? const Color(0xFFE7F6E8)
                                              : const Color(0xFFF5F7F5),
                                          borderRadius: BorderRadius.circular(12),
                                          border: Border.all(
                                            color: _photoMode == 'camera'
                                                ? const Color(0xFF157A2E)
                                                : Colors.grey.shade300,
                                            width: _photoMode == 'camera' ? 1.8 : 1,
                                          ),
                                        ),
                                        child: const Column(
                                          children: [
                                            Icon(Icons.add_a_photo_rounded, color: Color(0xFF157A2E), size: 22),
                                            SizedBox(height: 3),
                                            FittedBox(
                                              fit: BoxFit.scaleDown,
                                              child: Text(
                                                "Prendre photo",
                                                style: TextStyle(
                                                  fontSize: 11.5,
                                                  fontWeight: FontWeight.w800,
                                                  color: Color(0xFF123C1E),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: InkWell(
                                      borderRadius: BorderRadius.circular(12),
                                      onTap: () => _prendreOuChoisirPhoto(ImageSource.gallery),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
                                        decoration: BoxDecoration(
                                          color: _photoMode == 'galerie'
                                              ? const Color(0xFFE7F6E8)
                                              : const Color(0xFFF5F7F5),
                                          borderRadius: BorderRadius.circular(12),
                                          border: Border.all(
                                            color: _photoMode == 'galerie'
                                                ? const Color(0xFF157A2E)
                                                : Colors.grey.shade300,
                                            width: _photoMode == 'galerie' ? 1.8 : 1,
                                          ),
                                        ),
                                        child: const Column(
                                          children: [
                                            Icon(Icons.photo_library_rounded, color: Color(0xFF157A2E), size: 22),
                                            SizedBox(height: 3),
                                            FittedBox(
                                              fit: BoxFit.scaleDown,
                                              child: Text(
                                                "Choisir photo",
                                                style: TextStyle(
                                                  fontSize: 11.5,
                                                  fontWeight: FontWeight.w800,
                                                  color: Color(0xFF123C1E),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                _photoMode == null
                                    ? "💡 Sans photo, l'image de la race ($_selectedRace) est utilisée automatiquement."
                                    : "✓ Photo associée à la fiche de l'animal.",
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.green.shade900,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // ====================================================
              // 8. BOUTONS DU BAS : (✖ Annuler)  &  (✓ Enregistrer)
              // ====================================================
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 54,
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          side: const BorderSide(color: Color(0xFF157A2E), width: 2),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(28),
                          ),
                        ),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 26,
                                height: 26,
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Color(0xFF157A2E),
                                ),
                                child: const Icon(Icons.close_rounded, color: Colors.white, size: 17),
                              ),
                              const SizedBox(width: 8),
                              const Text(
                                "Annuler",
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w900,
                                  color: Color(0xFF123C1E),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SizedBox(
                      height: 54,
                      child: ElevatedButton(
                        onPressed: animalProvider.isLoading
                            ? null
                            : () => _submit(animalProvider, fermes),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF157A2E),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          elevation: 3,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(28),
                          ),
                        ),
                        child: animalProvider.isLoading
                            ? const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2.5,
                                ),
                              )
                            : const FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.check_rounded, color: Colors.white, size: 26),
                                    SizedBox(width: 6),
                                    Text(
                                      "Enregistrer",
                                      style: TextStyle(
                                        fontSize: 17,
                                        fontWeight: FontWeight.w900,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSexeCard({
    required String label,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFE7F6E8) : const Color(0xFFFAFAFA),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? const Color(0xFF157A2E) : Colors.grey.shade300,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: const Color(0xFF157A2E), size: 24),
            const SizedBox(width: 4),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF123C1E),
                  ),
                ),
              ),
            ),
            if (isSelected) ...[
              const SizedBox(width: 4),
              const Icon(Icons.check_circle_rounded, color: Color(0xFF157A2E), size: 18),
            ],
          ],
        ),
      ),
    );
  }
}
