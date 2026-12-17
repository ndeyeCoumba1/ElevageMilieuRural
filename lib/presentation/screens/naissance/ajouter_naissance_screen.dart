import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../../../core/services/audio_guide_service.dart';
import '../../../data/datasources/local/dao/animal_dao.dart';
import '../../../data/models/naissance/naissance_model.dart';
import '../../../data/models/ferme/ferme_model.dart';
import '../../../data/models/animal/animal_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/ferme_provider.dart';
import '../../providers/animal_provider.dart';
import '../../providers/naissance_provider.dart';

class AjouterNaissanceScreen extends StatefulWidget {
  const AjouterNaissanceScreen({super.key});

  @override
  State<AjouterNaissanceScreen> createState() => _AjouterNaissanceScreenState();
}

class _AjouterNaissanceScreenState extends State<AjouterNaissanceScreen> {
  final AnimalDao _animalDao = AnimalDao();
  final TextEditingController _poidsNaissanceController =
      TextEditingController(text: '3.5');
  String? _selectedFarmId;
  String? _selectedMotherId;
  DateTime _selectedBirthDate = DateTime.now();
  int _nombrePetits = 1;
  String _selectedIssue = 'Vivants';
  String _sexePetits = 'Femelle';
  Map<String, String> _customAnimalPhotos = {};

  @override
  void dispose() {
    _poidsNaissanceController.dispose();
    super.dispose();
  }

  void _ajusterPoidsNaissance(double delta) {
    final current = double.tryParse(_poidsNaissanceController.text.trim()) ?? 3.5;
    final next = (current + delta).clamp(0.1, 200.0);
    setState(() {
      _poidsNaissanceController.text =
          next == next.roundToDouble() ? next.toInt().toString() : next.toStringAsFixed(1);
    });
  }

  void _mettreAJourPoidsDefautSelonMere(AnimalModel? mere) {
    if (mere == null) return;
    final t = mere.type.toLowerCase();
    setState(() {
      if (t.contains('bovin')) {
        _poidsNaissanceController.text = '22.0';
      } else if (t.contains('volaille')) {
        _poidsNaissanceController.text = '0.5';
      } else {
        _poidsNaissanceController.text = '3.5';
      }
    });
  }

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
              final femelles = animaux.where((a) => a.sexe.toLowerCase() == 'femelle').toList();
              final firstMother = femelles.isNotEmpty ? femelles.first : animaux.first;
              setState(() {
                _selectedMotherId = firstMother.id;
              });
              _mettreAJourPoidsDefautSelonMere(firstMother);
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

  Widget _buildAnimalThumbnail(
    AnimalModel? animal, {
    double width = 56,
    double height = 56,
  }) {
    if (animal == null) {
      return Image.asset(
        'assets/images/type_bovins.jpg',
        width: width,
        height: height,
        fit: BoxFit.cover,
      );
    }
    final customPath = _customAnimalPhotos[animal.id];
    if (customPath != null && File(customPath).existsSync()) {
      return Image.file(
        File(customPath),
        width: width,
        height: height,
        fit: BoxFit.cover,
      );
    }
    return Image.asset(
      _getRaceImage(animal.race, animal.type),
      width: width,
      height: height,
      fit: BoxFit.cover,
    );
  }

  void _playAudioHint(String message) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFF1F6E32),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        content: Row(
          children: [
            const Icon(Icons.volume_up, color: Colors.white, size: 28),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  Future<void> _onFarmChanged(String? farmId) async {
    if (farmId != null) {
      final animalProvider = context.read<AnimalProvider>();
      setState(() {
        _selectedFarmId = farmId;
        _selectedMotherId = null;
      });
      await animalProvider.chargerAnimaux(farmId);
      final animaux = animalProvider.animaux;
      if (animaux.isNotEmpty && mounted) {
        setState(() {
          _selectedMotherId = animaux.first.id;
        });
      }
    }
  }

  void _showFarmSelector(List<FermeModel> fermes) {
    if (fermes.isEmpty) {
      _playAudioHint("Aucune ferme enregistrée. Créez d'abord une ferme.");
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
                  Icon(Icons.home_work_rounded, color: Color(0xFF1F6E32), size: 28),
                  SizedBox(width: 10),
                  Text(
                    "Choisir la ferme",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1B3B22),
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
                      color: isSelected ? const Color(0xFFE3F3E4) : const Color(0xFFF6F9F5),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(
                          color: isSelected ? const Color(0xFF1F6E32) : Colors.grey.shade300,
                          width: isSelected ? 2 : 1,
                        ),
                      ),
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.asset(
                            'assets/images/mes_fermes.jpg',
                            width: 56,
                            height: 56,
                            fit: BoxFit.cover,
                          ),
                        ),
                        title: Text(
                          f.name.toUpperCase(),
                          style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF154D26),
                          ),
                        ),
                        subtitle: Text(
                          f.description ?? f.type,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        trailing: isSelected
                            ? const CircleAvatar(
                                radius: 14,
                                backgroundColor: Color(0xFF1F6E32),
                                child: Icon(Icons.check, color: Colors.white, size: 18),
                              )
                            : null,
                        onTap: () {
                          Navigator.pop(ctx);
                          _onFarmChanged(f.id);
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

  void _showMotherSelector(List<AnimalModel> animaux) {
    final femelles = animaux.where((a) => a.sexe.toLowerCase() == 'femelle').toList();
    if (femelles.isEmpty) {
      _playAudioHint("Aucune femelle enregistrée dans cette ferme. Ajoutez d'abord une femelle dans Mon Cheptel.");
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
                  Icon(Icons.female_rounded, color: Color(0xFF1F6E32), size: 28),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      "Choisir la mère (Femelles)",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1B3B22),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: femelles.length,
                  itemBuilder: (context, index) {
                    final a = femelles[index];
                    final isSelected = a.id == _selectedMotherId;
                    return Card(
                      elevation: 0,
                      color: isSelected ? const Color(0xFFE3F3E4) : const Color(0xFFF6F9F5),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(
                          color: isSelected ? const Color(0xFF1F6E32) : Colors.grey.shade300,
                          width: isSelected ? 2 : 1,
                        ),
                      ),
                      margin: const EdgeInsets.only(bottom: 10),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () {
                          setState(() {
                            _selectedMotherId = a.id;
                          });
                          _mettreAJourPoidsDefautSelonMere(a);
                          Navigator.pop(ctx);
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          child: Row(
                            children: [
                              // Photo de l'animal ou de sa race
                              Stack(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(14),
                                    child: _buildAnimalThumbnail(
                                      a,
                                      width: 64,
                                      height: 64,
                                    ),
                                  ),
                                  if (isSelected)
                                    Positioned(
                                      top: 2,
                                      right: 2,
                                      child: Container(
                                        width: 22,
                                        height: 22,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: const Color(0xFF1F6E32),
                                          border: Border.all(color: Colors.white, width: 1.5),
                                        ),
                                        child: const Icon(
                                          Icons.check_rounded,
                                          color: Colors.white,
                                          size: 14,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(width: 12),

                              // Détails de la mère (Boucle + Espèce + Race + Sexe)
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "${a.earTag} • ${a.type}",
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w900,
                                        color: Color(0xFF143D1D),
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      "Race : ${a.race}",
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF1F6E32),
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Row(
                                      children: [
                                        const Icon(
                                          Icons.female_rounded,
                                          size: 16,
                                          color: Color(0xFF9C27B0),
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          "Sexe : Femelle • ${(a.poids ?? 0).toStringAsFixed(0)} kg",
                                          style: TextStyle(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.grey.shade700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),

                              if (isSelected)
                                const CircleAvatar(
                                  radius: 15,
                                  backgroundColor: Color(0xFF1F6E32),
                                  child: Icon(Icons.check, color: Colors.white, size: 18),
                                ),
                            ],
                          ),
                        ),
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

  Future<void> _pickBirthDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedBirthDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(primary: Color(0xFF1F6E32)),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _selectedBirthDate = picked;
      });
    }
  }

  void _submit(
    NaissanceProvider naissanceProvider,
    AnimalProvider animalProvider,
    List<FermeModel> fermes,
    List<AnimalModel> animaux,
  ) async {
    if (_selectedFarmId == null && fermes.isNotEmpty) {
      _selectedFarmId = fermes.first.id;
    }
    if (_selectedMotherId == null && animaux.isNotEmpty) {
      final femelles = animaux.where((a) => a.sexe.toLowerCase() == 'femelle').toList();
      _selectedMotherId = femelles.isNotEmpty ? femelles.first.id : animaux.first.id;
    }

    if (_selectedFarmId == null) {
      _playAudioHint("Veuillez d'abord créer une ferme.");
      return;
    }

    AnimalModel? mere;
    for (final a in animaux) {
      if (a.id == _selectedMotherId) {
        mere = a;
        break;
      }
    }

    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    final newNaissance = NaissanceModel(
      id: const Uuid().v4(),
      farmId: _selectedFarmId!,
      motherId: _selectedMotherId ?? "MERE-PAR-DEFAUT",
      birthDate: _selectedBirthDate,
      nombreEnfants: _nombrePetits,
      issueNaissance: _selectedIssue,
      isSynced: false,
      updatedAt: DateTime.now(),
    );

    final success = await naissanceProvider.ajouterNaissance(newNaissance);

    if (success) {
      final List<String> bouclesAjoutees = [];

      // Si les petits sont nés VIVANTS, on les crée automatiquement dans "Mon Cheptel" !
      if (_selectedIssue == 'Vivants') {
        final String typePetit = mere?.type ?? 'Ovins';
        final String racePetit = mere?.race ?? 'Ladoum';
        final double poidsSaisi =
            double.tryParse(_poidsNaissanceController.text.trim().replaceAll(',', '.')) ??
                (typePetit.toLowerCase().contains('bovin') ? 22.0 : 3.5);

        for (int i = 0; i < _nombrePetits; i++) {
          final String codeBoucle = await _animalDao.genererProchainNumeroBoucleUnique();
          final String sexePetit = _sexePetits == 'Mixte'
              ? (i.isEven ? 'Femelle' : 'Mâle')
              : _sexePetits;

          final nouveauNe = AnimalModel(
            id: const Uuid().v4(),
            farmId: _selectedFarmId!,
            earTag: codeBoucle,
            type: typePetit,
            sexe: sexePetit,
            race: racePetit,
            dateNaissance: _selectedBirthDate,
            mereId: mere?.id,
            pereId: null,
            statutSante: 'Sain',
            poids: poidsSaisi,
            isSynced: false,
            updatedAt: DateTime.now(),
          );
          await animalProvider.ajouterAnimal(nouveauNe);
          bouclesAjoutees.add(codeBoucle);
        }
      }

      messenger.showSnackBar(
        SnackBar(
          content: Text(
            bouclesAjoutees.isNotEmpty
                ? "Naissance enregistrée ! ${_nombrePetits} petit(s) ajouté(s) à Mon Cheptel (${bouclesAjoutees.join(', ')})."
                : "Naissance (mort-né) enregistrée dans le registre.",
          ),
          backgroundColor: const Color(0xFF1F6E32),
          duration: const Duration(seconds: 4),
        ),
      );
      navigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final fermeProvider = context.watch<FermeProvider>();
    final animalProvider = context.watch<AnimalProvider>();
    final naissanceProvider = context.watch<NaissanceProvider>();

    final fermes = fermeProvider.fermes;
    final animaux = animalProvider.animaux;

    FermeModel? currentFerme;
    for (final f in fermes) {
      if (f.id == _selectedFarmId) {
        currentFerme = f;
        break;
      }
    }

    AnimalModel? currentMother;
    for (final a in animaux) {
      if (a.id == _selectedMotherId) {
        currentMother = a;
        break;
      }
    }

    final String motherLabel = currentMother != null
        ? "${currentMother.earTag} • ${currentMother.type} • ${currentMother.race}"
        : "688849 • Ovins • Ladoum";

    return Scaffold(
      backgroundColor: const Color(0xFFF6F5EE),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1D6535),
        elevation: 2,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white, size: 28),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Row(
          children: [
            Icon(Icons.agriculture, color: Colors.white, size: 30),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                "Déclarer une naissance",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 21,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 10.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ====================================================
              // EN-TÊTE ILLUSTRÉ : BANNIÈRE VACHE & VEAU SÉNÉGAL
              // ====================================================
              ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: Image.asset(
                  'assets/images/naissance_banner.png',
                  width: double.infinity,
                  height: 155,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      height: 120,
                      color: const Color(0xFFEAF4EC),
                      child: const Center(
                        child: Text("🐄🐮🌿", style: TextStyle(fontSize: 40)),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 10),

              // ====================================================
              // 1. CARTE : FERME
              // ====================================================
              _buildSelectorCard(
                icon: Icons.home_work_rounded,
                title: "Ferme",
                valueText: currentFerme?.name.toUpperCase() ?? "FERME 1",
                leadingThumbnail: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.asset(
                    'assets/images/mes_fermes.jpg',
                    width: 44,
                    height: 36,
                    fit: BoxFit.cover,
                  ),
                ),
                onTap: () => _showFarmSelector(fermes),
              ),
              const SizedBox(height: 10),

              // ====================================================
              // 2. CARTE : MÈRE
              // ====================================================
              _buildSelectorCard(
                icon: Icons.pets_rounded,
                title: "Mère",
                valueText: motherLabel,
                leadingThumbnail: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: _buildAnimalThumbnail(
                    currentMother,
                    width: 44,
                    height: 36,
                  ),
                ),
                onTap: () => _showMotherSelector(animaux),
              ),
              const SizedBox(height: 10),

              // ====================================================
              // 3. CARTE : DATE DE NAISSANCE
              // ====================================================
              _buildSelectorCard(
                icon: Icons.calendar_month_rounded,
                title: "Date de naissance",
                valueText: DateFormat('dd/MM/yyyy').format(_selectedBirthDate),
                onTap: _pickBirthDate,
              ),
              const SizedBox(height: 10),

              // ====================================================
              // 4. CARTE : NOMBRE DE PETITS (COMPTEUR - / +)
              // ====================================================
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        CircleAvatar(
                          radius: 19,
                          backgroundColor: Color(0xFF1F6E32),
                          child: Icon(Icons.child_care_rounded, color: Colors.white, size: 22),
                        ),
                        SizedBox(width: 10),
                        Text(
                          "Nombre de petits",
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF154D26),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEAF4EC),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Bouton Moins (-)
                          IconButton(
                            onPressed: () {
                              if (_nombrePetits > 1) {
                                setState(() {
                                  _nombrePetits--;
                                });
                              }
                            },
                            style: IconButton.styleFrom(
                              backgroundColor: const Color(0xFF1F6E32),
                              minimumSize: const Size(48, 48),
                            ),
                            icon: const Icon(Icons.remove, color: Colors.white, size: 28),
                          ),
                          const SizedBox(width: 18),
                          // Chiffre central
                          Container(
                            width: 95,
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: const Color(0xFFD0E4D4)),
                            ),
                            child: Text(
                              "$_nombrePetits",
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF154D26),
                              ),
                            ),
                          ),
                          const SizedBox(width: 18),
                          // Bouton Plus (+)
                          IconButton(
                            onPressed: () {
                              setState(() {
                                _nombrePetits++;
                              });
                            },
                            style: IconButton.styleFrom(
                              backgroundColor: const Color(0xFF1F6E32),
                              minimumSize: const Size(48, 48),
                            ),
                            icon: const Icon(Icons.add, color: Colors.white, size: 28),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),

              // ====================================================
              // 5. CARTE : ÉTAT DES PETITS (VIVANTS / MORT-NÉS) & SEXE
              // ====================================================
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        CircleAvatar(
                          radius: 16,
                          backgroundColor: Color(0xFF1F6E32),
                          child: Icon(Icons.favorite_rounded, color: Colors.white, size: 18),
                        ),
                        SizedBox(width: 10),
                        Text(
                          "État des petits",
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF154D26),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        // Carte VIVANTS
                        Expanded(
                          child: _buildEtatCard(
                            label: "Vivants",
                            emoji: "🐑🐏🌿",
                            imageAsset: 'assets/images/issue_vivants.jpg',
                            isSelected: _selectedIssue == "Vivants",
                            onTap: () {
                              setState(() {
                                _selectedIssue = "Vivants";
                              });
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        // Carte MORT-NÉS
                        Expanded(
                          child: _buildEtatCard(
                            label: "Mort-nés",
                            emoji: "😇🐑💤",
                            imageAsset: 'assets/images/issue_mortnes.png',
                            isSelected: _selectedIssue == "Mort-nés",
                            onTap: () {
                              setState(() {
                                _selectedIssue = "Mort-nés";
                              });
                            },
                          ),
                        ),
                      ],
                    ),
                    if (_selectedIssue == "Vivants") ...[
                      const SizedBox(height: 12),
                      const Text(
                        "Sexe des nouveaux-nés (ajoutés à Mon Cheptel) :",
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF154D26),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          for (final s in [
                            {'label': 'Femelle ♀', 'val': 'Femelle', 'icon': Icons.female_rounded},
                            {'label': 'Mâle ♂', 'val': 'Mâle', 'icon': Icons.male_rounded},
                            if (_nombrePetits > 1)
                              {'label': 'Mixte ⚥', 'val': 'Mixte', 'icon': Icons.wc_rounded},
                          ])
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 3),
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(14),
                                  onTap: () {
                                    setState(() {
                                      _sexePetits = s['val'] as String;
                                    });
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(vertical: 9),
                                    decoration: BoxDecoration(
                                      color: _sexePetits == s['val']
                                          ? const Color(0xFFE3F3E4)
                                          : const Color(0xFFF6F9F5),
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                        color: _sexePetits == s['val']
                                            ? const Color(0xFF1F6E32)
                                            : Colors.grey.shade300,
                                        width: _sexePetits == s['val'] ? 2 : 1,
                                      ),
                                    ),
                                    child: Center(
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Text(
                                          s['label'] as String,
                                          style: TextStyle(
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w900,
                                            color: _sexePetits == s['val']
                                                ? const Color(0xFF154D26)
                                                : Colors.grey.shade700,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      // Poids à la naissance (kg) avec boutons - / +
                      Row(
                        children: [
                          const CircleAvatar(
                            radius: 17,
                            backgroundColor: Color(0xFF1F6E32),
                            child: Icon(
                              Icons.scale_rounded,
                              color: Colors.white,
                              size: 19,
                            ),
                          ),
                          const SizedBox(width: 10),
                          const Expanded(
                            child: Text(
                              "Poids à la naissance",
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF154D26),
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEAF4EC),
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(color: const Color(0xFFC2E0C7)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                InkWell(
                                  borderRadius: BorderRadius.circular(18),
                                  onTap: () => _ajusterPoidsNaissance(-0.5),
                                  child: Container(
                                    width: 32,
                                    height: 32,
                                    decoration: const BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Color(0xFF1F6E32),
                                    ),
                                    child: const Icon(Icons.remove, color: Colors.white, size: 18),
                                  ),
                                ),
                                SizedBox(
                                  width: 62,
                                  child: TextField(
                                    controller: _poidsNaissanceController,
                                    textAlign: TextAlign.center,
                                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                    inputFormatters: [
                                      FilteringTextInputFormatter.allow(RegExp(r'^\d*[\.,]?\d*')),
                                    ],
                                    style: const TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w900,
                                      color: Color(0xFF154D26),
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
                                  onTap: () => _ajusterPoidsNaissance(0.5),
                                  child: Container(
                                    width: 32,
                                    height: 32,
                                    decoration: const BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Color(0xFF1F6E32),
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
                              color: Color(0xFF154D26),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 10),

              // ====================================================
              // 6. BARRE : ÉCOUTER LES INSTRUCTIONS
              // ====================================================
              Material(
                color: const Color(0xFFEAF4EC),
                borderRadius: BorderRadius.circular(24),
                child: InkWell(
                  borderRadius: BorderRadius.circular(24),
                  onTap: () => AudioGuideService.play(
                    context,
                    audioKey: 'declarer_naissance',
                    fallbackText:
                        "Choisissez la ferme, la mère, la date de naissance, le nombre de petits avec plus ou moins, indiquez s'ils sont vivants ou mort-nés, leur sexe et leur poids, puis appuyez sur Enregistrer la naissance.",
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    child: Row(
                      children: [
                        const CircleAvatar(
                          radius: 19,
                          backgroundColor: Color(0xFF1F6E32),
                          child: Icon(Icons.volume_up, color: Colors.white, size: 22),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Text(
                            "Écouter les instructions",
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF154D26),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // ====================================================
              // 7. GROS BOUTON : ENREGISTRER LA NAISSANCE
              // ====================================================
              SizedBox(
                height: 60,
                child: ElevatedButton.icon(
                  onPressed: naissanceProvider.isLoading
                      ? null
                      : () => _submit(naissanceProvider, animalProvider, fermes, animaux),
                  icon: const Icon(Icons.save_rounded, color: Colors.white, size: 30),
                  label: naissanceProvider.isLoading
                      ? const SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3),
                        )
                      : const FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            "ENREGISTRER LA NAISSANCE",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.6,
                            ),
                          ),
                        ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1D5C31),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    elevation: 4,
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSelectorCard({
    required IconData icon,
    required String title,
    required String valueText,
    required VoidCallback onTap,
    Widget? leadingThumbnail,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: const Color(0xFF1F6E32),
            child: Icon(icon, color: Colors.white, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF154D26),
                  ),
                ),
                const SizedBox(height: 6),
                Material(
                  color: const Color(0xFFEAF4EC),
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: onTap,
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: leadingThumbnail != null ? 8 : 14,
                        vertical: leadingThumbnail != null ? 6 : 11,
                      ),
                      child: Row(
                        children: [
                          if (leadingThumbnail != null) ...[
                            leadingThumbnail,
                            const SizedBox(width: 10),
                          ],
                          Expanded(
                            child: Text(
                              valueText,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF154D26),
                              ),
                            ),
                          ),
                          const Icon(
                            Icons.keyboard_arrow_down_rounded,
                            color: Color(0xFF154D26),
                            size: 24,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEtatCard({
    required String label,
    required String emoji,
    required String imageAsset,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final Color activeBorder = label == "Vivants"
        ? const Color(0xFF1F8E32)
        : const Color(0xFF546E7A);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        height: 150,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? activeBorder : Colors.grey.shade300,
            width: isSelected ? 3.2 : 1.2,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: activeBorder.withValues(alpha: 0.25),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ]
              : [],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(17),
          child: Opacity(
            opacity: isSelected ? 1.0 : 0.72,
            child: Image.asset(
              imageAsset,
              width: double.infinity,
              height: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Container(
                color: isSelected ? const Color(0xFFB8E2B8) : const Color(0xFFF9FAF8),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(emoji, style: const TextStyle(fontSize: 36)),
                    const SizedBox(height: 8),
                    Text(
                      label,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF154D26),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
