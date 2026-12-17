import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/services/audio_guide_service.dart';
import '../../../data/models/animal/animal_model.dart';
import '../../../data/models/ferme/ferme_model.dart';
import '../../../data/models/lait/production_lait_model.dart';
import '../../providers/animal_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/ferme_provider.dart';
import '../../providers/production_lait_provider.dart';

class LaitListScreen extends StatefulWidget {
  const LaitListScreen({super.key});

  @override
  State<LaitListScreen> createState() => _LaitListScreenState();
}

class _LaitListScreenState extends State<LaitListScreen> {
  String? _selectedFarmId;
  String _selectedPeriodeFilter = 'Toutes';
  Map<String, String> _customAnimalPhotos = {};

  final List<String> _periodeFilters = ['Toutes', 'Matin', 'Soir', 'Journée'];

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      await _chargerPhotosAnimaux();
      if (!mounted) return;
      final userId = context.read<AuthProvider>().currentUser?.id;
      if (userId != null) {
        final fermeProv = context.read<FermeProvider>();
        final animalProv = context.read<AnimalProvider>();
        final laitProv = context.read<ProductionLaitProvider>();

        await fermeProv.chargerFermes(userId);
        final fermesLaitieres = fermeProv.fermes.where((f) => f.produitLait).toList();
        final liste = fermesLaitieres.isNotEmpty ? fermesLaitieres : fermeProv.fermes;

        if (liste.isNotEmpty && mounted) {
          final firstId = liste.first.id;
          setState(() {
            _selectedFarmId = firstId;
          });
          await animalProv.chargerAnimaux(firstId);
          await laitProv.chargerTraites(firstId);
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

  Future<void> _onFarmChanged(String? farmId) async {
    if (farmId == null) return;
    final animalProv = context.read<AnimalProvider>();
    final laitProv = context.read<ProductionLaitProvider>();
    setState(() {
      _selectedFarmId = farmId;
    });
    await animalProv.chargerAnimaux(farmId);
    await laitProv.chargerTraites(farmId);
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
    if (t.contains('bovin')) return 'assets/images/type_bovins.jpg';
    if (t.contains('ovin')) return 'assets/images/type_ovins.jpg';
    if (t.contains('caprin')) return 'assets/images/type_caprins.jpg';
    return 'assets/images/type_bovins.jpg';
  }

  AnimalModel? _findAnimal(List<AnimalModel> animaux, String? animalId) {
    if (animalId == null) return null;
    for (final a in animaux) {
      if (a.id == animalId) return a;
    }
    return null;
  }

  Widget _buildTraitePhoto(AnimalModel? animal) {
    if (animal != null) {
      final customPath = _customAnimalPhotos[animal.id];
      if (customPath != null && File(customPath).existsSync()) {
        return Image.file(File(customPath), fit: BoxFit.cover);
      }
      return Image.asset(
        _getRaceImage(animal.race, animal.type),
        fit: BoxFit.cover,
      );
    }
    return Image.asset(
      'assets/images/production_lait.jpg',
      fit: BoxFit.cover,
    );
  }

  String _formatLitres(double v) {
    return v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(1);
  }

  List<ProductionLaitModel> _filterTraites(List<ProductionLaitModel> all) {
    if (_selectedPeriodeFilter == 'Toutes') return all;
    return all
        .where((t) => t.periode.toLowerCase() == _selectedPeriodeFilter.toLowerCase())
        .toList();
  }

  double _litresAujourdhui(List<ProductionLaitModel> traites) {
    final now = DateTime.now();
    return traites
        .where((t) =>
            t.dateTraite.year == now.year &&
            t.dateTraite.month == now.month &&
            t.dateTraite.day == now.day)
        .fold(0.0, (sum, t) => sum + t.quantiteLitres);
  }

  @override
  Widget build(BuildContext context) {
    final fermeProvider = context.watch<FermeProvider>();
    final animalProvider = context.watch<AnimalProvider>();
    final laitProvider = context.watch<ProductionLaitProvider>();

    final toutesFermes = fermeProvider.fermes;
    final fermesLaitieres = toutesFermes.where((f) => f.produitLait).toList();
    final fermesAffichees = fermesLaitieres.isNotEmpty ? fermesLaitieres : toutesFermes;

    if (_selectedFarmId != null && !fermesAffichees.any((f) => f.id == _selectedFarmId)) {
      _selectedFarmId = fermesAffichees.isNotEmpty ? fermesAffichees.first.id : null;
    }

    final animaux = animalProvider.animaux;
    final traites = _filterTraites(laitProvider.traites);
    final totalLitres = traites.fold(0.0, (sum, t) => sum + t.quantiteLitres);
    final litresJour = _litresAujourdhui(laitProvider.traites);

    FermeModel? currentFerme;
    for (final f in fermesAffichees) {
      if (f.id == _selectedFarmId) {
        currentFerme = f;
        break;
      }
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF6F7F3),
      body: Stack(
        children: [
          // 1. DÉCOR PAYSAGE PASTORAL EN BAS
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: IgnorePointer(
              child: SizedBox(
                height: 175,
                child: CustomPaint(
                  painter: _LaitMeadowPainter(),
                  child: Stack(
                    children: [
                      Positioned(
                        left: 14,
                        bottom: 44,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            const Icon(Icons.park_rounded, color: Color(0xFF388E3C), size: 38),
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
                                size: 30,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Positioned(
                        right: 12,
                        bottom: 28,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Icon(
                              Icons.fence_rounded,
                              color: const Color(0xFF8D6E63).withValues(alpha: 0.85),
                              size: 32,
                            ),
                            const Icon(Icons.park_rounded, color: Color(0xFF2E7D32), size: 44),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // 2. CONTENU PRINCIPAL
          Column(
            children: [
              _buildCurvedHeader(context, laitProvider),

              // Barre des 2 filtres pilules côte à côte (Ferme & Période)
              if (fermesAffichees.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 11,
                        child: Container(
                          height: 44,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE5F3E6),
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(color: const Color(0xFFC5E1C7), width: 1.2),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.warehouse_rounded, color: Color(0xFF157A2E), size: 20),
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
                                    items: fermesAffichees.map((f) {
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
                      Expanded(
                        flex: 9,
                        child: Container(
                          height: 44,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE1F5FE),
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(color: const Color(0xFF81D4FA), width: 1.2),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.schedule_rounded, color: Color(0xFF0277BD), size: 19),
                              const SizedBox(width: 6),
                              Expanded(
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<String>(
                                    value: _selectedPeriodeFilter,
                                    isExpanded: true,
                                    isDense: true,
                                    icon: const Icon(
                                      Icons.keyboard_arrow_down_rounded,
                                      color: Color(0xFF01579B),
                                      size: 20,
                                    ),
                                    items: _periodeFilters.map((p) {
                                      return DropdownMenuItem(
                                        value: p,
                                        child: Text(
                                          p,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w800,
                                            color: Color(0xFF01579B),
                                          ),
                                        ),
                                      );
                                    }).toList(),
                                    onChanged: (val) {
                                      if (val != null) {
                                        setState(() => _selectedPeriodeFilter = val);
                                      }
                                    },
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

              // Bandeau récapitulatif des litres collectés
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 2, 12, 6),
                child: Row(
                  children: [
                    Expanded(
                      child: _buildKpiChip(
                        icon: Icons.water_drop_rounded,
                        value: "${_formatLitres(totalLitres)} L",
                        label: "Total collecté",
                        color: const Color(0xFF0277BD),
                        bg: const Color(0xFFE1F5FE),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildKpiChip(
                        icon: Icons.wb_sunny_rounded,
                        value: "${_formatLitres(litresJour)} L",
                        label: "Aujourd'hui",
                        color: const Color(0xFF157A2E),
                        bg: const Color(0xFFE5F3E6),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildKpiChip(
                        icon: Icons.fact_check_rounded,
                        value: "${traites.length}",
                        label: "Traite(s)",
                        color: const Color(0xFFEF6C00),
                        bg: const Color(0xFFFFF3E0),
                      ),
                    ),
                  ],
                ),
              ),

              // Alerte douce si la ferme sélectionnée n'a pas encore l'option traite activée
              if (currentFerme != null && !currentFerme.produitLait)
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 2, 14, 6),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF8E1),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFFFD54F)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.info_outline_rounded, color: Color(0xFFF57F17), size: 20),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Text(
                            "La traite de lait n'est pas encore activée sur cette ferme.",
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                          ),
                        ),
                        TextButton(
                          onPressed: () async {
                            final ferme = currentFerme;
                            if (ferme == null) return;
                            await context.read<FermeProvider>().mettreAJourProduitLait(
                                  ferme.id,
                                  ferme.farmerId,
                                  true,
                                );
                          },
                          child: const Text(
                            "Activer",
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF0277BD),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              // Liste des traites
              Expanded(
                child: laitProvider.isLoading
                    ? const Center(
                        child: CircularProgressIndicator(color: Color(0xFF0277BD)),
                      )
                    : traites.isEmpty
                        ? _buildEmptyState(context)
                        : RefreshIndicator(
                            color: const Color(0xFF0277BD),
                            onRefresh: () async {
                              if (_selectedFarmId != null) {
                                await laitProvider.chargerTraites(_selectedFarmId!);
                              }
                            },
                            child: ListView.builder(
                              padding: const EdgeInsets.fromLTRB(14, 6, 14, 175),
                              itemCount: traites.length,
                              itemBuilder: (context, index) {
                                final traite = traites[index];
                                final animal = _findAnimal(animaux, traite.animalId);
                                return _buildTraiteCard(context, traite, animal);
                              },
                            ),
                          ),
              ),
            ],
          ),

          // 3. GROS BOUTON PILULE "+ Nouvelle Traite"
          Positioned(
            right: 20,
            bottom: 110,
            child: Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: const Color(0xFF81D4FA),
                borderRadius: BorderRadius.circular(34),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF01579B).withValues(alpha: 0.28),
                    blurRadius: 12,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: ElevatedButton.icon(
                onPressed: () async {
                  final laitProv = context.read<ProductionLaitProvider>();
                  final fermeProv = context.read<FermeProvider>();
                  final userId = context.read<AuthProvider>().currentUser?.id;
                  await Navigator.pushNamed(context, '/ajouter-lait');
                  if (userId != null && mounted) {
                    await fermeProv.chargerFermes(userId);
                  }
                  if (_selectedFarmId != null && mounted) {
                    await laitProv.chargerTraites(_selectedFarmId!);
                  }
                },
                icon: const Icon(Icons.add_rounded, color: Colors.white, size: 26),
                label: const Text(
                  "Nouvelle Traite",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16.5,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0277BD),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 13),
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
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 3,
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: const Color(0xFF0277BD),
        unselectedItemColor: Colors.grey.shade600,
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w900, fontSize: 11.5),
        unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 11.5),
        onTap: (index) {
          if (index == 0) {
            Navigator.pushReplacementNamed(context, '/home');
          } else if (index == 1) {
            Navigator.pushReplacementNamed(context, '/animaux');
          } else if (index == 2) {
            Navigator.pushReplacementNamed(context, '/vaccinations');
          } else if (index == 4) {
            Navigator.pushReplacementNamed(context, '/fermes');
          }
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: "Accueil"),
          BottomNavigationBarItem(icon: Icon(Icons.pets_rounded), label: "Cheptel"),
          BottomNavigationBarItem(icon: Icon(Icons.vaccines_rounded), label: "Vaccins"),
          BottomNavigationBarItem(icon: Icon(Icons.water_drop_rounded, size: 26), label: "Lait"),
          BottomNavigationBarItem(icon: Icon(Icons.warehouse_rounded), label: "Fermes"),
        ],
      ),
    );
  }

  Widget _buildKpiChip({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
    required Color bg,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: bg, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 17),
              const SizedBox(width: 4),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    value,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: color,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: Color(0xFF455A64),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCurvedHeader(
    BuildContext context,
    ProductionLaitProvider laitProvider,
  ) {
    final topPadding = MediaQuery.of(context).padding.top;
    return SizedBox(
      height: topPadding + 102,
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(painter: _LaitHeaderPainter()),
          ),
          Padding(
            padding: EdgeInsets.only(top: topPadding + 12, left: 14, right: 14),
            child: Row(
              children: [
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
                    child: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 26),
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: const Icon(Icons.water_drop_rounded, color: Colors.white, size: 28),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          "Production de Lait",
                          style: TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        "Suivez vos traites quotidiennes",
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          fontStyle: FontStyle.italic,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFFE1F5FE),
                        ),
                      ),
                    ],
                  ),
                ),
                InkWell(
                  borderRadius: BorderRadius.circular(24),
                  onTap: () => AudioGuideService.play(
                    context,
                    audioKey: 'production_lait',
                    fallbackText:
                        "Ici vous suivez tout le lait trait dans votre ferme. Appuyez sur Nouvelle Traite en bas pour enregistrer une traite.",
                  ),
                  child: Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFF29B6F6),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.45), width: 1.2),
                    ),
                    child: const Icon(Icons.volume_up_rounded, color: Colors.white, size: 22),
                  ),
                ),
                const SizedBox(width: 8),
                InkWell(
                  borderRadius: BorderRadius.circular(24),
                  onTap: () {
                    if (_selectedFarmId != null) {
                      laitProvider.chargerTraites(_selectedFarmId!);
                    }
                  },
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.18),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.35), width: 1.2),
                    ),
                    child: const Icon(Icons.refresh_rounded, color: Colors.white, size: 25),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTraiteCard(
    BuildContext context,
    ProductionLaitModel traite,
    AnimalModel? animal,
  ) {
    final bool isSynced = traite.isSynced;
    final String sourceLabel = animal != null
        ? "${animal.earTag} (${animal.race})"
        : "Toute la ferme";

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: const Border(
          bottom: BorderSide(color: Color(0xFF0288D1), width: 3),
        ),
      ),
      child: Row(
        children: [
          // Photo de l'animal (si renseigné) ou photo de la ferme laitière
          SizedBox(
            width: 92,
            height: 100,
            child: Stack(
              children: [
                Positioned.fill(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: _buildTraitePhoto(animal),
                  ),
                ),
                Positioned(
                  bottom: 4,
                  left: 4,
                  right: 4,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0277BD).withValues(alpha: 0.90),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      traite.periode,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE1F5FE),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.water_drop_rounded, color: Color(0xFF0277BD), size: 17),
                          const SizedBox(width: 4),
                          Text(
                            "${_formatLitres(traite.quantiteLitres)} Litres",
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF01579B),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: isSynced
                            ? const Color(0xFFE6F6EC)
                            : const Color(0xFFFDEBD2),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isSynced
                                ? Icons.cloud_done_rounded
                                : Icons.access_time_filled_rounded,
                            size: 13,
                            color: isSynced
                                ? const Color(0xFF1E7E34)
                                : const Color(0xFFD97706),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            isSynced ? "Sync" : "Hors-ligne",
                            style: TextStyle(
                              fontSize: 10.5,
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
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      animal != null ? Icons.pets_rounded : Icons.warehouse_rounded,
                      size: 16,
                      color: const Color(0xFF157A2E),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        sourceLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF1F2D23),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    const Icon(Icons.calendar_month_rounded, size: 15, color: Color(0xFF0277BD)),
                    const SizedBox(width: 6),
                    Text(
                      DateFormat('dd/MM/yyyy').format(traite.dateTraite),
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF455A64),
                      ),
                    ),
                    if (traite.destination != null && traite.destination!.isNotEmpty) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8F5E9),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          traite.destination!,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF1B5E20),
                          ),
                        ),
                      ),
                    ],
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
        padding: const EdgeInsets.fromLTRB(32, 16, 32, 165),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 42,
              backgroundColor: const Color(0xFF0277BD).withValues(alpha: 0.12),
              child: const Icon(
                Icons.water_drop_rounded,
                size: 46,
                color: Color(0xFF0277BD),
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              "Aucune traite enregistrée",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: Color(0xFF144521),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              "Enregistrez les litres de lait traits chaque matin ou soir pour toute la ferme ou par animal.",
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

class _LaitHeaderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final bgPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF01579B), Color(0xFF0277BD), Color(0xFF1E88E5)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(rect);

    final path = Path()
      ..lineTo(0, size.height - 16)
      ..quadraticBezierTo(size.width * 0.28, size.height + 4, size.width * 0.62, size.height - 12)
      ..quadraticBezierTo(size.width * 0.84, size.height - 22, size.width, size.height - 8)
      ..lineTo(size.width, 0)
      ..close();

    canvas.drawPath(path, bgPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _LaitMeadowPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final backHillPaint = Paint()..color = const Color(0xFFC5E88C);
    final backPath = Path()
      ..moveTo(0, size.height * 0.55)
      ..quadraticBezierTo(size.width * 0.35, size.height * 0.38, size.width * 0.68, size.height * 0.48)
      ..quadraticBezierTo(size.width * 0.88, size.height * 0.55, size.width, size.height * 0.40)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(backPath, backHillPaint);

    final frontPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF8CD748), Color(0xFF3E9C38)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Offset.zero & size);

    final frontPath = Path()
      ..moveTo(0, size.height * 0.68)
      ..quadraticBezierTo(size.width * 0.32, size.height * 0.54, size.width * 0.68, size.height * 0.72)
      ..quadraticBezierTo(size.width * 0.88, size.height * 0.82, size.width, size.height * 0.66)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(frontPath, frontPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
