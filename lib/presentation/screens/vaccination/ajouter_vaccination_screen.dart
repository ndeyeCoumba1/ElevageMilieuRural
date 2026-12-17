import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../../../core/services/audio_guide_service.dart';
import '../../../data/models/animal/animal_model.dart';
import '../../../data/models/ferme/ferme_model.dart';
import '../../../data/models/vaccination/vaccination_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/ferme_provider.dart';
import '../../providers/animal_provider.dart';
import '../../providers/vaccination_provider.dart';

class AjouterVaccinationScreen extends StatefulWidget {
  const AjouterVaccinationScreen({super.key});

  @override
  State<AjouterVaccinationScreen> createState() => _AjouterVaccinationScreenState();
}

class _AjouterVaccinationScreenState extends State<AjouterVaccinationScreen> {
  final _autreVaccinController = TextEditingController();
  final _veterinaireController = TextEditingController();

  String? _selectedFarmId;
  String? _selectedAnimalId;
  String _selectedVaccin = 'PPR (Peste des Petits Ruminants)';
  DateTime _selectedDateVaccination = DateTime.now();
  DateTime? _selectedDateRappel;
  Map<String, String> _customAnimalPhotos = {};

  final List<String> _vaccinsPredefinis = [
    'PPR (Peste des Petits Ruminants)',
    'PPCB (Péripneumonie Bovine)',
    'Fièvre Aphteuse',
    'Charbon Bactéridien',
    'Pasteurellose',
    'Dermatose Nodulaire',
    'Clavelée Ovine',
    'Maladie de Newcastle (Volailles)',
    'Autre',
  ];

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      await _chargerPhotosAnimaux();
      if (mounted) {
        final userId = context.read<AuthProvider>().currentUser?.id;
        if (userId != null) {
          final fermeProvider = context.read<FermeProvider>();
          final animalProvider = context.read<AnimalProvider>();
          await fermeProvider.chargerFermes(userId);
          final fermes = fermeProvider.fermes;
          if (fermes.isNotEmpty && mounted) {
            final firstFarmId = fermes.first.id;
            setState(() {
              _selectedFarmId = firstFarmId;
            });
            await animalProvider.chargerAnimaux(firstFarmId);
            final animaux = animalProvider.animaux;
            if (animaux.isNotEmpty && mounted) {
              setState(() {
                _selectedAnimalId = animaux.first.id;
              });
            }
          }
        }
      }
    });
  }

  Future<void> _chargerPhotosAnimaux() async {
    final prefs = await SharedPreferences.getInstance();
    final map = <String, String>{};
    for (final key in prefs.getKeys()) {
      if (key.startsWith('animal_photo_')) {
        final val = prefs.getString(key);
        if (val != null) {
          map[key.replaceFirst('animal_photo_', '')] = val;
        }
      }
    }
    if (mounted) {
      setState(() {
        _customAnimalPhotos = map;
      });
    }
  }

  @override
  void dispose() {
    _autreVaccinController.dispose();
    _veterinaireController.dispose();
    super.dispose();
  }

  String _getRaceImage(String race, String type) {
    final r = race.toLowerCase();
    final t = type.toLowerCase();
    if (r.contains('bali')) return 'assets/images/race_balibali.jpg';
    if (r.contains('touabire')) return 'assets/images/race_touabire.jpg';
    if (r.contains('peul')) return 'assets/images/race_peulpeul.jpg';
    if (r.contains('ladoum')) return 'assets/images/type_ovins.jpg';
    if (r.contains('sahel')) return 'assets/images/race_chevre_sahel.jpg';
    if (r.contains('guerra')) return 'assets/images/race_chevre_guerra.jpg';
    if (r.contains('maradi')) return 'assets/images/race_chevre_maradi.jpg';
    if (r.contains('djallon') && t.contains('caprin')) {
      return 'assets/images/race_chevre_djallonke.jpg';
    }
    if (r.contains('djallon')) return 'assets/images/race_djallonke.jpg';
    if (r.contains('gobra')) return 'assets/images/race_gobra.jpg';
    if (r.contains('ndama')) return 'assets/images/race_ndama.jpg';
    if (r.contains('djakor')) return 'assets/images/race_djakore.jpg';
    if (r.contains('montb') || r.contains('holstein')) {
      return 'assets/images/race_montbeliarde.jpg';
    }
    if (r.contains('guzerat')) return 'assets/images/race_guzerat.png';
    if (r.contains('pondeuse')) return 'assets/images/race_pondeuse.jpg';
    if (r.contains('chair')) return 'assets/images/race_poulet_chair.jpg';
    if (r.contains('pintade')) return 'assets/images/race_pintade.jpg';
    if (r.contains('dinde')) return 'assets/images/race_dinde.jpg';
    if (r.contains('canard')) return 'assets/images/race_canard.jpg';
    if (r.contains('local') || r.contains('guinar') || r.contains('poulet')) {
      return 'assets/images/race_poulet_local.jpg';
    }
    if (t.contains('bovin')) return 'assets/images/type_bovins.jpg';
    if (t.contains('ovin')) return 'assets/images/type_ovins.jpg';
    if (t.contains('caprin')) return 'assets/images/type_caprins.jpg';
    if (t.contains('volaille')) return 'assets/images/type_avicoles.jpg';
    return 'assets/images/type_bovins.jpg';
  }

  Widget _buildAnimalThumbnail(AnimalModel? animal) {
    if (animal == null) {
      return Image.asset(
        'assets/images/type_bovins.jpg',
        width: 56,
        height: 44,
        fit: BoxFit.cover,
      );
    }
    final customPath = _customAnimalPhotos[animal.id];
    if (customPath != null && File(customPath).existsSync()) {
      return Image.file(
        File(customPath),
        width: 56,
        height: 44,
        fit: BoxFit.cover,
      );
    }
    return Image.asset(
      _getRaceImage(animal.race, animal.type),
      width: 56,
      height: 44,
      fit: BoxFit.cover,
    );
  }

  Future<void> _onFarmChanged(String? farmId) async {
    if (farmId != null) {
      final animalProvider = context.read<AnimalProvider>();
      setState(() {
        _selectedFarmId = farmId;
        _selectedAnimalId = null;
      });
      await animalProvider.chargerAnimaux(farmId);
      final animaux = animalProvider.animaux;
      if (animaux.isNotEmpty && mounted) {
        setState(() {
          _selectedAnimalId = animaux.first.id;
        });
      }
    }
  }

  void _showFarmSelector(List<FermeModel> fermes) {
    if (fermes.isEmpty) return;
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
                  Icon(Icons.warehouse_rounded, color: Color(0xFF157A2E), size: 26),
                  SizedBox(width: 10),
                  Text(
                    "Choisir la ferme",
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF123C1E),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: fermes.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, i) {
                    final f = fermes[i];
                    final isSelected = f.id == _selectedFarmId;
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
                          'assets/images/mes_fermes.jpg',
                          width: 48,
                          height: 44,
                          fit: BoxFit.cover,
                        ),
                      ),
                      title: Text(
                        f.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF123C1E),
                        ),
                      ),
                      subtitle: Text("Élevage ${f.type}"),
                      trailing: isSelected
                          ? const Icon(Icons.check_circle_rounded, color: Color(0xFF157A2E))
                          : null,
                      onTap: () {
                        Navigator.pop(ctx);
                        _onFarmChanged(f.id);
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

  void _showAnimalSelector(List<AnimalModel> animaux) {
    if (animaux.isEmpty) return;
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
                  Icon(Icons.pets_rounded, color: Color(0xFF157A2E), size: 26),
                  SizedBox(width: 10),
                  Text(
                    "Choisir l'animal à vacciner",
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF123C1E),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: animaux.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, i) {
                    final a = animaux[i];
                    final isSelected = a.id == _selectedAnimalId;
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
                        child: _buildAnimalThumbnail(a),
                      ),
                      title: Text(
                        "${a.earTag} (${a.type} - ${a.race})",
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF123C1E),
                        ),
                      ),
                      subtitle: Text("Sexe : ${a.sexe} • Santé : ${a.statutSante}"),
                      trailing: isSelected
                          ? const Icon(Icons.check_circle_rounded, color: Color(0xFF157A2E))
                          : null,
                      onTap: () {
                        setState(() {
                          _selectedAnimalId = a.id;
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

  void _showVaccinSelector() {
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
                  Icon(Icons.vaccines_rounded, color: Color(0xFF157A2E), size: 26),
                  SizedBox(width: 10),
                  Text(
                    "Choisir le type de vaccin",
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF123C1E),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: _vaccinsPredefinis.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, i) {
                    final v = _vaccinsPredefinis[i];
                    final isSelected = v == _selectedVaccin;
                    return ListTile(
                      tileColor: isSelected ? const Color(0xFFE7F6E8) : const Color(0xFFF5F8F5),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: BorderSide(
                          color: isSelected ? const Color(0xFF157A2E) : Colors.grey.shade300,
                          width: isSelected ? 2 : 1,
                        ),
                      ),
                      leading: const CircleAvatar(
                        backgroundColor: Color(0xFFE5F4E7),
                        child: Icon(Icons.vaccines_rounded, color: Color(0xFF157A2E), size: 20),
                      ),
                      title: Text(
                        v,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF123C1E),
                        ),
                      ),
                      trailing: isSelected
                          ? const Icon(Icons.check_circle_rounded, color: Color(0xFF157A2E))
                          : null,
                      onTap: () {
                        setState(() {
                          _selectedVaccin = v;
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

  Future<void> _pickDateVaccination() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDateVaccination,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 30)),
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
        _selectedDateVaccination = picked;
      });
    }
  }

  Future<void> _pickDateRappel() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDateRappel ?? DateTime.now().add(const Duration(days: 180)),
      firstDate: DateTime.now(),
      lastDate: DateTime(2035),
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
        _selectedDateRappel = picked;
      });
    }
  }

  Future<void> _submit(VaccinationProvider vaccinationProvider) async {
    if (_selectedAnimalId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Veuillez sélectionner un animal à vacciner."),
          backgroundColor: Color(0xFFD97706),
        ),
      );
      return;
    }

    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    final finalNomVaccin = _selectedVaccin == 'Autre'
        ? (_autreVaccinController.text.trim().isEmpty
            ? 'Vaccin Non Spécifié'
            : _autreVaccinController.text.trim())
        : _selectedVaccin;

    final newVaccination = VaccinationModel(
      id: const Uuid().v4(),
      idAnimal: _selectedAnimalId!,
      nomVaccin: finalNomVaccin,
      dateVaccination: _selectedDateVaccination,
      dateProchainVaccination: _selectedDateRappel,
      nomVeterinaire: _veterinaireController.text.trim().isEmpty
          ? null
          : _veterinaireController.text.trim(),
      isSynced: false,
      updatedAt: DateTime.now(),
    );

    final success = await vaccinationProvider.ajouterVaccination(newVaccination);

    if (success) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text("Vaccination enregistrée avec succès !"),
          backgroundColor: Color(0xFF157A2E),
        ),
      );
      navigator.pop();
    }
  }

  Widget _buildFieldHeader({
    required IconData icon,
    required String title,
    bool required = false,
    bool optional = false,
  }) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF157A2E), size: 22),
        const SizedBox(width: 8),
        Expanded(
          child: RichText(
            text: TextSpan(
              text: title,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w900,
                color: Color(0xFF1E2D22),
              ),
              children: [
                if (required)
                  const TextSpan(
                    text: " *",
                    style: TextStyle(
                      color: Color(0xFF1E2D22),
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                if (optional)
                  const TextSpan(
                    text: " (Optionnel)",
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF4A5A4E),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final fermeProvider = context.watch<FermeProvider>();
    final animalProvider = context.watch<AnimalProvider>();
    final vaccinationProvider = context.watch<VaccinationProvider>();

    final fermes = fermeProvider.fermes;
    final animaux = animalProvider.animaux;

    FermeModel? currentFerme;
    for (final f in fermes) {
      if (f.id == _selectedFarmId) {
        currentFerme = f;
        break;
      }
    }

    AnimalModel? currentAnimal;
    for (final a in animaux) {
      if (a.id == _selectedAnimalId) {
        currentAnimal = a;
        break;
      }
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F3),
      body: Stack(
        children: [
          // ====================================================
          // 1. DÉCOR PRAIRIE & VACHE EN BAS DE L'ÉCRAN
          // ====================================================
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: IgnorePointer(
              child: SizedBox(
                height: 118,
                child: CustomPaint(
                  painter: _VaccinBottomMeadowPainter(),
                  child: Stack(
                    children: [
                      // Arbre gauche
                      Positioned(
                        left: 16,
                        bottom: 38,
                        child: Icon(
                          Icons.park_rounded,
                          color: const Color(0xFF4CAF50).withValues(alpha: 0.8),
                          size: 40,
                        ),
                      ),
                      // Silhouettes Vache & Veau au centre
                      const Positioned(
                        left: 0,
                        right: 30,
                        bottom: 14,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              "🐂",
                              style: TextStyle(fontSize: 28),
                            ),
                            SizedBox(width: 6),
                            Text(
                              "🐄",
                              style: TextStyle(fontSize: 44),
                            ),
                          ],
                        ),
                      ),
                      // Clôture et arbre à droite
                      Positioned(
                        right: 12,
                        bottom: 18,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Icon(
                              Icons.fence_rounded,
                              color: const Color(0xFF8D6E63).withValues(alpha: 0.85),
                              size: 38,
                            ),
                            Icon(
                              Icons.fence_rounded,
                              color: const Color(0xFF8D6E63).withValues(alpha: 0.85),
                              size: 38,
                            ),
                            const SizedBox(width: 2),
                            const Icon(
                              Icons.park_rounded,
                              color: Color(0xFF388E3C),
                              size: 44,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // ====================================================
          // 2. CONTENU PRINCIPAL (EN-TÊTE COURBÉ + FORMULAIRE)
          // ====================================================
          Column(
            children: [
              _buildCurvedHeader(context),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 95),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Onglet pilule vert tendre : "🩺 Acte Vétérinaire & Couverture" + bouton 🔊
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                              decoration: BoxDecoration(
                                color: const Color(0xFFD9EED8),
                                borderRadius: BorderRadius.circular(22),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.medical_services_outlined,
                                    color: Color(0xFF145A23),
                                    size: 22,
                                  ),
                                  SizedBox(width: 8),
                                  Flexible(
                                    child: Text(
                                      "Acte Vétérinaire & Couverture",
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w900,
                                        color: Color(0xFF133E1C),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          InkWell(
                            borderRadius: BorderRadius.circular(22),
                            onTap: () => AudioGuideService.play(
                              context,
                              audioKey: 'ajouter_vaccination',
                              fallbackText:
                                  "Choisissez la ferme, l'animal à vacciner, le nom du vaccin, la date d'injection et la date du prochain rappel si besoin, puis appuyez sur Enregistrer la vaccination.",
                            ),
                            child: Container(
                              width: 42,
                              height: 42,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: Color(0xFF18772B),
                              ),
                              child: const Icon(
                                Icons.volume_up_rounded,
                                color: Colors.white,
                                size: 22,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),

                      // ====================================================
                      // GRANDE CARTE BLANCHE DU FORMULAIRE
                      // ====================================================
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.06),
                              blurRadius: 14,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // 1. FERME *
                            _buildFieldHeader(
                              icon: Icons.warehouse_outlined,
                              title: "Ferme",
                              required: true,
                            ),
                            const SizedBox(height: 6),
                            InkWell(
                              borderRadius: BorderRadius.circular(16),
                              onTap: () => _showFarmSelector(fermes),
                              child: Container(
                                height: 52,
                                padding: const EdgeInsets.only(left: 4, right: 12),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF6F8F6),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: Colors.grey.shade300),
                                ),
                                child: Row(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(12),
                                      child: Image.asset(
                                        'assets/images/mes_fermes.jpg',
                                        width: 56,
                                        height: 44,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        currentFerme?.name ?? "Aucune ferme",
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w900,
                                          color: Color(0xFF1A251D),
                                        ),
                                      ),
                                    ),
                                    const Icon(
                                      Icons.keyboard_arrow_down_rounded,
                                      color: Color(0xFF1A251D),
                                      size: 24,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),

                            // 2. ANIMAL À VACCINER (BOUCLE) *
                            _buildFieldHeader(
                              icon: Icons.pets_rounded,
                              title: "Animal à vacciner (Boucle)",
                              required: true,
                            ),
                            const SizedBox(height: 6),
                            InkWell(
                              borderRadius: BorderRadius.circular(16),
                              onTap: () => _showAnimalSelector(animaux),
                              child: Container(
                                height: 52,
                                padding: const EdgeInsets.only(left: 4, right: 12),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF6F8F6),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: Colors.grey.shade300),
                                ),
                                child: Row(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(12),
                                      child: _buildAnimalThumbnail(currentAnimal),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        currentAnimal != null
                                            ? "${currentAnimal.earTag} (${currentAnimal.type} - ${currentAnimal.race})"
                                            : "Aucun animal dans cette ferme",
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 15.5,
                                          fontWeight: FontWeight.w700,
                                          color: Color(0xFF1A251D),
                                        ),
                                      ),
                                    ),
                                    const Icon(
                                      Icons.keyboard_arrow_down_rounded,
                                      color: Color(0xFF1A251D),
                                      size: 24,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),

                            // 3. TYPE DE VACCIN *
                            _buildFieldHeader(
                              icon: Icons.vaccines_rounded,
                              title: "Type de Vaccin",
                              required: true,
                            ),
                            const SizedBox(height: 6),
                            InkWell(
                              borderRadius: BorderRadius.circular(16),
                              onTap: _showVaccinSelector,
                              child: Container(
                                height: 50,
                                padding: const EdgeInsets.only(right: 12),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF6F8F6),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: Colors.grey.shade300),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 54,
                                      height: 50,
                                      decoration: BoxDecoration(
                                        border: Border(
                                          right: BorderSide(color: Colors.grey.shade300),
                                        ),
                                      ),
                                      child: const Icon(
                                        Icons.vaccines_rounded,
                                        color: Color(0xFF157A2E),
                                        size: 24,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        _selectedVaccin,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                          color: Color(0xFF1A251D),
                                        ),
                                      ),
                                    ),
                                    const Icon(
                                      Icons.keyboard_arrow_down_rounded,
                                      color: Color(0xFF1A251D),
                                      size: 24,
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            if (_selectedVaccin == 'Autre') ...[
                              const SizedBox(height: 10),
                              TextField(
                                controller: _autreVaccinController,
                                decoration: InputDecoration(
                                  hintText: "Précisez le nom du vaccin...",
                                  prefixIcon: const Icon(Icons.edit_rounded, color: Color(0xFF157A2E)),
                                  filled: true,
                                  fillColor: const Color(0xFFF6F8F6),
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    borderSide: BorderSide(color: Colors.grey.shade300),
                                  ),
                                ),
                              ),
                            ],
                            const SizedBox(height: 14),

                            // 4. DATE D'INJECTION
                            _buildFieldHeader(
                              icon: Icons.calendar_month_rounded,
                              title: "Date d'injection",
                            ),
                            const SizedBox(height: 6),
                            InkWell(
                              borderRadius: BorderRadius.circular(16),
                              onTap: _pickDateVaccination,
                              child: Container(
                                height: 50,
                                padding: const EdgeInsets.only(right: 12),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF6F8F6),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: Colors.grey.shade300),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 54,
                                      height: 50,
                                      decoration: BoxDecoration(
                                        border: Border(
                                          right: BorderSide(color: Colors.grey.shade300),
                                        ),
                                      ),
                                      child: const Icon(
                                        Icons.calendar_month_rounded,
                                        color: Color(0xFF157A2E),
                                        size: 22,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        DateFormat('dd/MM/yyyy').format(_selectedDateVaccination),
                                        style: const TextStyle(
                                          fontSize: 15.5,
                                          fontWeight: FontWeight.w700,
                                          color: Color(0xFF1A251D),
                                        ),
                                      ),
                                    ),
                                    const Icon(
                                      Icons.calendar_today_rounded,
                                      color: Color(0xFF157A2E),
                                      size: 20,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),

                            // 5. DATE DU PROCHAIN RAPPEL (OPTIONNEL)
                            _buildFieldHeader(
                              icon: Icons.sync_rounded,
                              title: "Date du Prochain Rappel",
                              optional: true,
                            ),
                            const SizedBox(height: 6),
                            InkWell(
                              borderRadius: BorderRadius.circular(16),
                              onTap: _pickDateRappel,
                              child: Container(
                                height: 50,
                                padding: const EdgeInsets.only(right: 12),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF6F8F6),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: Colors.grey.shade300),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 34,
                                      height: 50,
                                      decoration: BoxDecoration(
                                        border: Border(
                                          right: BorderSide(color: Colors.grey.shade300),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        _selectedDateRappel != null
                                            ? DateFormat('dd/MM/yyyy').format(_selectedDateRappel!)
                                            : "Aucun rappel programmé",
                                        style: TextStyle(
                                          fontSize: 15,
                                          fontWeight: _selectedDateRappel != null
                                              ? FontWeight.w700
                                              : FontWeight.w500,
                                          color: _selectedDateRappel != null
                                              ? const Color(0xFF1A251D)
                                              : Colors.grey.shade600,
                                        ),
                                      ),
                                    ),
                                    if (_selectedDateRappel != null)
                                      IconButton(
                                        icon: const Icon(Icons.close_rounded, size: 18, color: Colors.grey),
                                        onPressed: () => setState(() => _selectedDateRappel = null),
                                      ),
                                    const Icon(
                                      Icons.calendar_today_rounded,
                                      color: Color(0xFF157A2E),
                                      size: 20,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),

                            // 6. NOM DU VÉTÉRINAIRE / AGENT (OPTIONNEL)
                            _buildFieldHeader(
                              icon: Icons.person_rounded,
                              title: "Nom du Vétérinaire / Agent",
                              optional: true,
                            ),
                            const SizedBox(height: 6),
                            Container(
                              height: 50,
                              decoration: BoxDecoration(
                                color: const Color(0xFFF6F8F6),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: Colors.grey.shade300),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 34,
                                    height: 50,
                                    decoration: BoxDecoration(
                                      border: Border(
                                        right: BorderSide(color: Colors.grey.shade300),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: TextField(
                                      controller: _veterinaireController,
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF1A251D),
                                      ),
                                      decoration: InputDecoration(
                                        hintText: "Nom du vétérinaire ou agent...",
                                        hintStyle: TextStyle(
                                          fontSize: 14.5,
                                          color: Colors.grey.shade600,
                                          fontWeight: FontWeight.w500,
                                        ),
                                        border: InputBorder.none,
                                        isDense: true,
                                        contentPadding: EdgeInsets.zero,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // ====================================================
                      // BOUTON VERT "✓ Enregistrer la vaccination"
                      // ====================================================
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: Container(
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            color: const Color(0xFFA7DC92),
                            borderRadius: BorderRadius.circular(34),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF145A23).withValues(alpha: 0.28),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: SizedBox(
                            width: double.infinity,
                            height: 52,
                            child: ElevatedButton.icon(
                              onPressed: (vaccinationProvider.isLoading ||
                                      fermes.isEmpty ||
                                      animaux.isEmpty)
                                  ? null
                                  : () => _submit(vaccinationProvider),
                              icon: const Icon(
                                Icons.check_circle_outline_rounded,
                                color: Colors.white,
                                size: 26,
                              ),
                              label: vaccinationProvider.isLoading
                                  ? const SizedBox(
                                      width: 22,
                                      height: 22,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2.5,
                                      ),
                                    )
                                  : const FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Text(
                                        "Enregistrer la vaccination",
                                        style: TextStyle(
                                          fontSize: 17.5,
                                          fontWeight: FontWeight.w900,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF18772B),
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(30),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ====================================================
  // EN-TÊTE VERT COURBÉ ("Enregistrer un Vaccin")
  // ====================================================
  Widget _buildCurvedHeader(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;
    return SizedBox(
      height: topPadding + 106,
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _VaccinHeaderPainter(),
            ),
          ),
          // Vignette ovale de vache au pâturage à droite
          Positioned(
            right: 12,
            bottom: 8,
            child: Container(
              width: 112,
              height: 68,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(40),
                border: Border.all(
                  color: const Color(0xFF81C74B).withValues(alpha: 0.7),
                  width: 2,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(38),
                child: Image.asset(
                  'assets/images/type_bovins.jpg',
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.only(
              top: topPadding + 12,
              left: 12,
              right: 128,
            ),
            child: Row(
              children: [
                // Bouton retour rond
                InkWell(
                  borderRadius: BorderRadius.circular(24),
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.16),
                    ),
                    child: const Icon(
                      Icons.arrow_back_rounded,
                      color: Colors.white,
                      size: 25,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                // Icône seringue + patte
                const Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Icon(Icons.vaccines_rounded, color: Colors.white, size: 32),
                    Positioned(
                      right: -4,
                      bottom: -4,
                      child: Icon(Icons.pets_rounded, color: Colors.white, size: 15),
                    ),
                  ],
                ),
                const SizedBox(width: 10),
                Container(width: 1.2, height: 34, color: Colors.white54),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          "Enregistrer un Vaccin",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          const Flexible(
                            child: Text(
                              "Protégez vos animaux",
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontStyle: FontStyle.italic,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFFE2F6E4),
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            Icons.verified_user_rounded,
                            color: Colors.white.withValues(alpha: 0.9),
                            size: 15,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _VaccinHeaderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final bgPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF126124), Color(0xFF238233), Color(0xFF3B9D44)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(rect);

    final path = Path()
      ..lineTo(0, size.height - 20)
      ..quadraticBezierTo(
        size.width * 0.25,
        size.height - 4,
        size.width * 0.55,
        size.height - 18,
      )
      ..quadraticBezierTo(
        size.width * 0.78,
        size.height - 28,
        size.width,
        size.height - 6,
      )
      ..lineTo(size.width, 0)
      ..close();

    canvas.drawPath(path, bgPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _VaccinBottomMeadowPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final lightPaint = Paint()..color = const Color(0xFFB5E27B);
    final lightPath = Path()
      ..moveTo(0, size.height * 0.45)
      ..quadraticBezierTo(
        size.width * 0.30,
        size.height * 0.25,
        size.width * 0.62,
        size.height * 0.55,
      )
      ..quadraticBezierTo(
        size.width * 0.85,
        size.height * 0.72,
        size.width,
        size.height * 0.48,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(lightPath, lightPaint);

    final darkPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF55B642), Color(0xFF1E7E34)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Offset.zero & size);

    final darkPath = Path()
      ..moveTo(0, size.height * 0.68)
      ..quadraticBezierTo(
        size.width * 0.35,
        size.height * 0.48,
        size.width * 0.72,
        size.height * 0.75,
      )
      ..quadraticBezierTo(
        size.width * 0.88,
        size.height * 0.86,
        size.width,
        size.height * 0.66,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(darkPath, darkPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
