import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/services/audio_guide_service.dart';
import '../../../data/models/animal/animal_model.dart';
import '../../../data/models/vaccination/vaccination_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/ferme_provider.dart';
import '../../providers/animal_provider.dart';
import '../../providers/vaccination_provider.dart';

class VaccinationListScreen extends StatefulWidget {
  const VaccinationListScreen({super.key});

  @override
  State<VaccinationListScreen> createState() => _VaccinationListScreenState();
}

class _VaccinationListScreenState extends State<VaccinationListScreen> {
  String? _selectedFarmId;
  String? _selectedAnimalId;
  Map<String, String> _customAnimalPhotos = {};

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
          final vaccinationProvider = context.read<VaccinationProvider>();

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
              final firstAnimalId = animaux.first.id;
              setState(() {
                _selectedAnimalId = firstAnimalId;
              });
              await vaccinationProvider.chargerVaccinations(firstAnimalId);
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

  Widget _buildAnimalPhoto(AnimalModel? animal) {
    if (animal != null) {
      final customPath = _customAnimalPhotos[animal.id];
      if (customPath != null && File(customPath).existsSync()) {
        return Image.file(
          File(customPath),
          fit: BoxFit.cover,
        );
      }
      return Image.asset(
        _getRaceImage(animal.race, animal.type),
        fit: BoxFit.cover,
      );
    }
    return Image.asset(
      'assets/images/type_bovins.jpg',
      fit: BoxFit.cover,
    );
  }

  Future<void> _onFarmChanged(String? farmId) async {
    if (farmId != null) {
      final animalProvider = context.read<AnimalProvider>();
      final vaccinationProvider = context.read<VaccinationProvider>();
      setState(() {
        _selectedFarmId = farmId;
        _selectedAnimalId = null;
      });
      await animalProvider.chargerAnimaux(farmId);
      final animaux = animalProvider.animaux;
      if (animaux.isNotEmpty && mounted) {
        final firstAnimalId = animaux.first.id;
        setState(() {
          _selectedAnimalId = firstAnimalId;
        });
        await vaccinationProvider.chargerVaccinations(firstAnimalId);
      }
    }
  }

  Future<void> _onAnimalChanged(String? animalId) async {
    if (animalId != null) {
      final vaccinationProvider = context.read<VaccinationProvider>();
      setState(() {
        _selectedAnimalId = animalId;
      });
      await vaccinationProvider.chargerVaccinations(animalId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final fermeProvider = context.watch<FermeProvider>();
    final animalProvider = context.watch<AnimalProvider>();
    final vaccinationProvider = context.watch<VaccinationProvider>();

    final fermes = fermeProvider.fermes;
    final animaux = animalProvider.animaux;

    AnimalModel? currentAnimal;
    for (final a in animaux) {
      if (a.id == _selectedAnimalId) {
        currentAnimal = a;
        break;
      }
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF6F7F3),
      body: Stack(
        children: [
          // ====================================================
          // 1. DÉCOR PAYSAGE PASTORAL EN BAS DE L'ÉCRAN
          // ====================================================
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: IgnorePointer(
              child: SizedBox(
                height: 185,
                child: CustomPaint(
                  painter: _CarnetMeadowPainter(),
                  child: Stack(
                    children: [
                      // Grange rouge + silo + arbres à gauche
                      Positioned(
                        left: 14,
                        bottom: 48,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            const Icon(
                              Icons.park_rounded,
                              color: Color(0xFF388E3C),
                              size: 40,
                            ),
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: const Color(0xFFC62828),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.white, width: 1.5),
                              ),
                              child: const Icon(
                                Icons.warehouse_rounded,
                                color: Colors.white,
                                size: 32,
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Icon(
                              Icons.park_rounded,
                              color: Color(0xFF43A047),
                              size: 32,
                            ),
                          ],
                        ),
                      ),
                      // Clôture et arbre à droite
                      Positioned(
                        right: 12,
                        bottom: 30,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Icon(
                              Icons.fence_rounded,
                              color: const Color(0xFF8D6E63).withValues(alpha: 0.85),
                              size: 34,
                            ),
                            Icon(
                              Icons.fence_rounded,
                              color: const Color(0xFF8D6E63).withValues(alpha: 0.85),
                              size: 34,
                            ),
                            const Icon(
                              Icons.park_rounded,
                              color: Color(0xFF2E7D32),
                              size: 46,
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
          // 2. CONTENU PRINCIPAL : EN-TÊTE + FILTRES + CARTES
          // ====================================================
          Column(
            children: [
              _buildCurvedHeader(context, vaccinationProvider),

              // Barre des 2 filtres pilules côte à côte (Ferme & Animal)
              if (fermes.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
                  child: Row(
                    children: [
                      // Pilule 1 : Ferme
                      Expanded(
                        flex: 10,
                        child: Container(
                          height: 44,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE5F3E6),
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: const Color(0xFFC5E1C7),
                              width: 1.2,
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.warehouse_rounded,
                                color: Color(0xFF157A2E),
                                size: 20,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<String>(
                                    value: _selectedFarmId,
                                    isExpanded: true,
                                    isDense: true,
                                    icon: const Icon(
                                      Icons.keyboard_arrow_down_rounded,
                                      color: Color(0xFF123C1E),
                                      size: 20,
                                    ),
                                    items: fermes.map((f) {
                                      return DropdownMenuItem(
                                        value: f.id,
                                        child: Text(
                                          "Ferme : ${f.name}",
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w800,
                                            color: Color(0xFF123C1E),
                                          ),
                                        ),
                                      );
                                    }).toList(),
                                    onChanged: _onFarmChanged,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),

                      // Pilule 2 : Animal
                      Expanded(
                        flex: 12,
                        child: Container(
                          height: 44,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE5F3E6),
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: const Color(0xFFC5E1C7),
                              width: 1.2,
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.pets_rounded,
                                color: Color(0xFF157A2E),
                                size: 20,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: animaux.isEmpty
                                    ? const Text(
                                        "Aucun animal",
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.grey,
                                        ),
                                      )
                                    : DropdownButtonHideUnderline(
                                        child: DropdownButton<String>(
                                          value: _selectedAnimalId,
                                          isExpanded: true,
                                          isDense: true,
                                          icon: const Icon(
                                            Icons.keyboard_arrow_down_rounded,
                                            color: Color(0xFF123C1E),
                                            size: 20,
                                          ),
                                          items: animaux.map((a) {
                                            return DropdownMenuItem(
                                              value: a.id,
                                              child: Text(
                                                "Animal : ${a.earTag} (${a.type} - ${a.race})",
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w800,
                                                  color: Color(0xFF123C1E),
                                                ),
                                              ),
                                            );
                                          }).toList(),
                                          onChanged: _onAnimalChanged,
                                        ),
                                      ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

              // Liste des cartes de vaccination
              Expanded(
                child: vaccinationProvider.isLoading
                    ? const Center(
                        child: CircularProgressIndicator(color: Color(0xFF157A2E)),
                      )
                    : (_selectedAnimalId == null || vaccinationProvider.vaccinations.isEmpty)
                        ? _buildEmptyState(context)
                        : RefreshIndicator(
                            color: const Color(0xFF157A2E),
                            onRefresh: () async {
                              if (_selectedAnimalId != null) {
                                await vaccinationProvider.chargerVaccinations(_selectedAnimalId!);
                              }
                            },
                            child: ListView.builder(
                              padding: const EdgeInsets.fromLTRB(14, 10, 14, 170),
                              itemCount: vaccinationProvider.vaccinations.length,
                              itemBuilder: (context, index) {
                                final vaccination = vaccinationProvider.vaccinations[index];
                                return _buildVaccinationCard(
                                  context,
                                  vaccination,
                                  currentAnimal,
                                );
                              },
                            ),
                          ),
              ),
            ],
          ),

          // ====================================================
          // 3. GROS BOUTON PILULE "+ Nouveau Vaccin" EN BAS À DROITE
          // ====================================================
          Positioned(
            right: 22,
            bottom: 120,
            child: Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: const Color(0xFF9ED888),
                borderRadius: BorderRadius.circular(34),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF145A23).withValues(alpha: 0.30),
                    blurRadius: 12,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: ElevatedButton.icon(
                onPressed: () async {
                  final vaccinationProv = context.read<VaccinationProvider>();
                  await Navigator.pushNamed(context, '/ajouter-vaccination');
                  await _chargerPhotosAnimaux();
                  if (_selectedAnimalId != null && mounted) {
                    vaccinationProv.chargerVaccinations(_selectedAnimalId!);
                  }
                },
                icon: const Icon(Icons.add_rounded, color: Colors.white, size: 28),
                label: const Text(
                  "Nouveau Vaccin",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17.5,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF18772B),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 13),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),

      // ====================================================
      // 4. BARRE DE NAVIGATION INFÉRIEURE (5 ONGLETS)
      // ====================================================
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 2, // Onglet Vaccination actif
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: const Color(0xFF157A2E),
        unselectedItemColor: Colors.grey.shade600,
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w900, fontSize: 11.5),
        unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 11.5),
        onTap: (index) {
          if (index == 0) {
            Navigator.pushReplacementNamed(context, '/home');
          } else if (index == 1) {
            Navigator.pushReplacementNamed(context, '/animaux');
          } else if (index == 3) {
            Navigator.pushReplacementNamed(context, '/naissances');
          } else if (index == 4) {
            Navigator.pushReplacementNamed(context, '/fermes');
          }
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_rounded),
            label: "Accueil",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.pets_rounded),
            label: "Cheptel",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.vaccines_rounded, size: 28),
            label: "Vaccination",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.assignment_rounded),
            label: "Élevage",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings_rounded),
            label: "Paramètres",
          ),
        ],
      ),
    );
  }

  // ====================================================
  // EN-TÊTE VERT COURBÉ ("Carnet de Vaccination")
  // ====================================================
  Widget _buildCurvedHeader(
    BuildContext context,
    VaccinationProvider vaccinationProvider,
  ) {
    final topPadding = MediaQuery.of(context).padding.top;
    return SizedBox(
      height: topPadding + 102,
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _CarnetHeaderPainter(),
            ),
          ),
          Padding(
            padding: EdgeInsets.only(
              top: topPadding + 12,
              left: 14,
              right: 14,
            ),
            child: Row(
              children: [
                // Bouton retour rond
                InkWell(
                  borderRadius: BorderRadius.circular(24),
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.16),
                    ),
                    child: const Icon(
                      Icons.arrow_back_rounded,
                      color: Colors.white,
                      size: 26,
                    ),
                  ),
                ),
                const SizedBox(width: 12),

                // Bouclier avec seringue
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: const Icon(
                    Icons.vaccines_rounded,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 12),

                // Titre & Sous-titre
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          "Carnet de Vaccination",
                          style: TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        "Suivez la santé de votre élevage",
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          fontStyle: FontStyle.italic,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFFE2F6E4),
                        ),
                      ),
                    ],
                  ),
                ),

                // Bouton audio consignes (Carnet de Vaccination)
                InkWell(
                  borderRadius: BorderRadius.circular(24),
                  onTap: () => AudioGuideService.play(
                    context,
                    audioKey: 'vaccinations',
                    fallbackText:
                        "Voici le carnet de vaccination de vos animaux. Choisissez votre ferme et l'animal en haut, ou appuyez sur Nouveau Vaccin.",
                  ),
                  child: Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFF55B948),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.45),
                        width: 1.2,
                      ),
                    ),
                    child: const Icon(
                      Icons.volume_up_rounded,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                ),
                const SizedBox(width: 8),

                // Bouton rafraîchir rond
                InkWell(
                  borderRadius: BorderRadius.circular(24),
                  onTap: () {
                    if (_selectedAnimalId != null) {
                      vaccinationProvider.chargerVaccinations(_selectedAnimalId!);
                    }
                  },
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.18),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.35),
                        width: 1.2,
                      ),
                    ),
                    child: const Icon(
                      Icons.refresh_rounded,
                      color: Colors.white,
                      size: 25,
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

  // ====================================================
  // CARTE DE VACCINATION RICHE (AVEC PHOTO DE L'ANIMAL / RACE)
  // ====================================================
  Widget _buildVaccinationCard(
    BuildContext context,
    VaccinationModel vaccination,
    AnimalModel? animal,
  ) {
    final bool isSynced = vaccination.isSynced;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // 1. Photo de l'animal (ou de sa race) à gauche + coche verte en haut à droite
          SizedBox(
            width: 102,
            height: 114,
            child: Stack(
              children: [
                Positioned.fill(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: _buildAnimalPhoto(animal),
                  ),
                ),
                Positioned(
                  top: 4,
                  right: 4,
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFF28963C),
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      color: Colors.white,
                      size: 18,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),

          // 2. Détails du vaccin à droite
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Ligne 1 : Nom du vaccin + Badge Hors-ligne / Synchronisé
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        vaccination.nomVaccin,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 16.5,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF143D1D),
                          height: 1.2,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                      decoration: BoxDecoration(
                        color: isSynced
                            ? const Color(0xFFE6F6EC)
                            : const Color(0xFFFDEBD2),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isSynced
                                ? Icons.cloud_done_rounded
                                : Icons.access_time_filled_rounded,
                            size: 14,
                            color: isSynced
                                ? const Color(0xFF1E7E34)
                                : const Color(0xFFD97706),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            isSynced ? "Sync" : "Hors-ligne",
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: isSynced
                                  ? const Color(0xFF1E7E34)
                                  : const Color(0xFFB45309),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Ligne 2 : Injecté le : dd/MM/yyyy
                Row(
                  children: [
                    const Icon(
                      Icons.vaccines_rounded,
                      size: 19,
                      color: Color(0xFF157A2E),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          "Injecté le : ${DateFormat('dd/MM/yyyy').format(vaccination.dateVaccination)}",
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF1F2D23),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Divider(height: 1, color: Colors.grey.shade200),
                ),

                // Ligne 3 : Rappel prévu : dd/MM/yyyy
                Row(
                  children: [
                    const Icon(
                      Icons.event_repeat_rounded,
                      size: 19,
                      color: Color(0xFF157A2E),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          vaccination.dateProchainVaccination != null
                              ? "Rappel prévu : ${DateFormat('dd/MM/yyyy').format(vaccination.dateProchainVaccination!)}"
                              : "Aucun rappel programmé",
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w900,
                            color: vaccination.dateProchainVaccination != null
                                ? const Color(0xFFD97706)
                                : Colors.grey.shade600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(32, 16, 32, 160),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 42,
              backgroundColor: const Color(0xFF157A2E).withValues(alpha: 0.12),
              child: const Icon(
                Icons.vaccines_rounded,
                size: 46,
                color: Color(0xFF157A2E),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              "Aucun vaccin enregistré",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: Color(0xFF144521),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              "Enregistrez les vaccins administrés (PPR, PPCB...) et programmez les rappels sanitaires.",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Color(0xFF5A655D),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CarnetHeaderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final bgPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF126124), Color(0xFF238233), Color(0xFF3A9D44)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(rect);

    final path = Path()
      ..lineTo(0, size.height - 16)
      ..quadraticBezierTo(
        size.width * 0.28,
        size.height + 4,
        size.width * 0.62,
        size.height - 12,
      )
      ..quadraticBezierTo(
        size.width * 0.84,
        size.height - 22,
        size.width,
        size.height - 8,
      )
      ..lineTo(size.width, 0)
      ..close();

    canvas.drawPath(path, bgPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _CarnetMeadowPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Colline arrière vert tendre
    final backHillPaint = Paint()..color = const Color(0xFFC5E88C);
    final backPath = Path()
      ..moveTo(0, size.height * 0.55)
      ..quadraticBezierTo(
        size.width * 0.35,
        size.height * 0.38,
        size.width * 0.68,
        size.height * 0.48,
      )
      ..quadraticBezierTo(
        size.width * 0.88,
        size.height * 0.55,
        size.width,
        size.height * 0.40,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(backPath, backHillPaint);

    // Prairie avant vert vif
    final frontPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF8CD748), Color(0xFF3E9C38)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Offset.zero & size);

    final frontPath = Path()
      ..moveTo(0, size.height * 0.68)
      ..quadraticBezierTo(
        size.width * 0.32,
        size.height * 0.54,
        size.width * 0.68,
        size.height * 0.72,
      )
      ..quadraticBezierTo(
        size.width * 0.88,
        size.height * 0.82,
        size.width,
        size.height * 0.66,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(frontPath, frontPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
