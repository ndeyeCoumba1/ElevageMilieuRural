import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/services/audio_guide_service.dart';
import '../../../data/models/animal/animal_model.dart';
import '../../../data/models/naissance/naissance_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/ferme_provider.dart';
import '../../providers/animal_provider.dart';
import '../../providers/naissance_provider.dart';

class NaissanceListScreen extends StatefulWidget {
  const NaissanceListScreen({super.key});

  @override
  State<NaissanceListScreen> createState() => _NaissanceListScreenState();
}

class _NaissanceListScreenState extends State<NaissanceListScreen> {
  String? _selectedFarmId;
  String _selectedIssueFilter = 'Toutes';
  Map<String, String> _customAnimalPhotos = {};

  final List<String> _issueFilters = ['Toutes', 'Vivants', 'Mort-nés'];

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
          final naissanceProvider = context.read<NaissanceProvider>();

          await fermeProvider.chargerFermes(userId);
          final fermes = fermeProvider.fermes;
          if (fermes.isNotEmpty && mounted) {
            final firstFarmId = fermes.first.id;
            setState(() {
              _selectedFarmId = firstFarmId;
            });
            await animalProvider.chargerAnimaux(firstFarmId);
            await naissanceProvider.chargerNaissances(firstFarmId);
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

  Future<void> _onFarmChanged(String? farmId) async {
    if (farmId != null) {
      final animalProvider = context.read<AnimalProvider>();
      final naissanceProvider = context.read<NaissanceProvider>();
      setState(() {
        _selectedFarmId = farmId;
      });
      await animalProvider.chargerAnimaux(farmId);
      await naissanceProvider.chargerNaissances(farmId);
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
    return 'assets/images/naissances.jpg';
  }

  AnimalModel? _findMother(List<AnimalModel> animaux, String motherId) {
    for (final a in animaux) {
      if (a.id == motherId) return a;
    }
    return null;
  }

  Widget _buildMotherPhoto(AnimalModel? mother, bool isVivant) {
    if (mother != null) {
      final customPath = _customAnimalPhotos[mother.id];
      if (customPath != null && File(customPath).existsSync()) {
        return Image.file(
          File(customPath),
          fit: BoxFit.cover,
        );
      }
      return Image.asset(
        _getRaceImage(mother.race, mother.type),
        fit: BoxFit.cover,
      );
    }
    return Image.asset(
      isVivant ? 'assets/images/issue_vivants.jpg' : 'assets/images/issue_mortnes.png',
      fit: BoxFit.cover,
    );
  }

  List<NaissanceModel> _filterNaissances(List<NaissanceModel> all) {
    if (_selectedIssueFilter == 'Toutes') return all;
    return all.where((n) {
      final issue = n.issueNaissance.toLowerCase();
      if (_selectedIssueFilter == 'Vivants') {
        return issue.contains('vivant');
      }
      return issue.contains('mort');
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final fermeProvider = context.watch<FermeProvider>();
    final animalProvider = context.watch<AnimalProvider>();
    final naissanceProvider = context.watch<NaissanceProvider>();

    final fermes = fermeProvider.fermes;
    final animaux = animalProvider.animaux;
    final filteredNaissances = _filterNaissances(naissanceProvider.naissances);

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
                  painter: _NaissancesMeadowPainter(),
                  child: Stack(
                    children: [
                      // Grange rouge + arbres à gauche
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
              _buildCurvedHeader(context, naissanceProvider),

              // Barre des 2 filtres pilules côte à côte (Ferme & État des petits)
              if (fermes.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
                  child: Row(
                    children: [
                      // Pilule 1 : Ferme
                      Expanded(
                        flex: 11,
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

                      // Pilule 2 : Filtre Issue (Toutes / Vivants / Mort-nés)
                      Expanded(
                        flex: 9,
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
                                Icons.filter_alt_rounded,
                                color: Color(0xFF157A2E),
                                size: 20,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<String>(
                                    value: _selectedIssueFilter,
                                    isExpanded: true,
                                    isDense: true,
                                    icon: const Icon(
                                      Icons.keyboard_arrow_down_rounded,
                                      color: Color(0xFF123C1E),
                                      size: 20,
                                    ),
                                    items: _issueFilters.map((f) {
                                      return DropdownMenuItem(
                                        value: f,
                                        child: Text(
                                          "État : $f",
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
                                    onChanged: (val) {
                                      if (val != null) {
                                        setState(() {
                                          _selectedIssueFilter = val;
                                        });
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

              // Liste des cartes de naissances
              Expanded(
                child: naissanceProvider.isLoading
                    ? const Center(
                        child: CircularProgressIndicator(color: Color(0xFF157A2E)),
                      )
                    : filteredNaissances.isEmpty
                        ? _buildEmptyState(context)
                        : RefreshIndicator(
                            color: const Color(0xFF157A2E),
                            onRefresh: () async {
                              if (_selectedFarmId != null) {
                                await naissanceProvider.chargerNaissances(_selectedFarmId!);
                              }
                            },
                            child: ListView.builder(
                              padding: const EdgeInsets.fromLTRB(14, 10, 14, 175),
                              itemCount: filteredNaissances.length,
                              itemBuilder: (context, index) {
                                final naissance = filteredNaissances[index];
                                final mother = _findMother(animaux, naissance.motherId);
                                return _buildNaissanceCard(
                                  context,
                                  naissance,
                                  mother,
                                );
                              },
                            ),
                          ),
              ),
            ],
          ),

          // ====================================================
          // 3. GROS BOUTON PILULE "+ Déclarer une Naissance" EN BAS À DROITE
          // ====================================================
          Positioned(
            right: 18,
            bottom: 112,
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
                  final naissanceProv = context.read<NaissanceProvider>();
                  final animalProv = context.read<AnimalProvider>();
                  await Navigator.pushNamed(context, '/ajouter-naissance');
                  await _chargerPhotosAnimaux();
                  if (_selectedFarmId != null && mounted) {
                    await animalProv.chargerAnimaux(_selectedFarmId!);
                    await naissanceProv.chargerNaissances(_selectedFarmId!);
                  }
                },
                icon: const Icon(Icons.add_rounded, color: Colors.white, size: 26),
                label: const Text(
                  "Déclarer une Naissance",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16.5,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF18772B),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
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
        currentIndex: 3, // Onglet Élevage / Naissances actif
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
          } else if (index == 2) {
            Navigator.pushReplacementNamed(context, '/vaccinations');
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
            icon: Icon(Icons.vaccines_rounded),
            label: "Vaccination",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.child_care_rounded, size: 27),
            label: "Naissances",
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
  // EN-TÊTE VERT COURBÉ ("Suivi des Naissances")
  // ====================================================
  Widget _buildCurvedHeader(
    BuildContext context,
    NaissanceProvider naissanceProvider,
  ) {
    final topPadding = MediaQuery.of(context).padding.top;
    return SizedBox(
      height: topPadding + 102,
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _NaissancesHeaderPainter(),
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

                // Médaillon avec image Naissances
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.asset(
                      'assets/images/naissances.jpg',
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const Icon(
                        Icons.child_care_rounded,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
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
                          "Suivi des Naissances",
                          style: TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        "Suivez la croissance de votre cheptel",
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

                // Bouton audio consignes (Naissances)
                InkWell(
                  borderRadius: BorderRadius.circular(24),
                  onTap: () => AudioGuideService.play(
                    context,
                    audioKey: 'naissances',
                    fallbackText:
                        "Ici vous voyez toutes les naissances de votre ferme. Appuyez sur Déclarer une Naissance en bas pour en ajouter.",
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
                    if (_selectedFarmId != null) {
                      naissanceProvider.chargerNaissances(_selectedFarmId!);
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
  // CARTE DE NAISSANCE RICHE AVEC PHOTO DE LA MÈRE / RACE
  // ====================================================
  Widget _buildNaissanceCard(
    BuildContext context,
    NaissanceModel naissance,
    AnimalModel? mother,
  ) {
    final bool isVivant = naissance.issueNaissance.toLowerCase().contains('vivant');
    final bool isSynced = naissance.isSynced;

    final String motherLabel = mother != null
        ? "${mother.earTag} (${mother.type} - ${mother.race})"
        : "Mère ID : ${naissance.motherId.length > 6 ? naissance.motherId.substring(0, 6) : naissance.motherId}";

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
        border: Border(
          bottom: BorderSide(
            color: isVivant ? const Color(0xFF4CAF50) : const Color(0xFF78909C),
            width: 3,
          ),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // 1. Photo de la mère (ou de sa race) à gauche + badge Vivant / Mort-né en haut à droite
          SizedBox(
            width: 100,
            height: 112,
            child: Stack(
              children: [
                Positioned.fill(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: _buildMotherPhoto(mother, isVivant),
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
                      color: isVivant ? const Color(0xFF28963C) : const Color(0xFF546E7A),
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: Icon(
                      isVivant ? Icons.check_rounded : Icons.remove_rounded,
                      color: Colors.white,
                      size: 18,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),

          // 2. Détails de la naissance à droite
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Ligne 1 : "X petit(s) né(s)" + Badge Vivants / Mort-nés + Badge Hors-ligne
                Row(
                  children: [
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          "${naissance.nombreEnfants} petit(s) né(s)",
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF143D1D),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    // Badge Vivants / Mort-nés
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: isVivant
                            ? const Color(0xFFE5F6E8)
                            : const Color(0xFFECEFF1),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isVivant
                              ? const Color(0xFF81C784)
                              : const Color(0xFFB0BEC5),
                        ),
                      ),
                      child: Text(
                        naissance.issueNaissance,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w900,
                          color: isVivant
                              ? const Color(0xFF1B772E)
                              : const Color(0xFF455A64),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // Ligne 2 : Mère : SN-101 (Bovins - Ndama)
                Row(
                  children: [
                    const Icon(
                      Icons.pets_rounded,
                      size: 18,
                      color: Color(0xFF157A2E),
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          "Mère : $motherLabel",
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF1F2D23),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  child: Divider(height: 1, color: Colors.grey.shade200),
                ),

                // Ligne 3 : Date de naissance + Badge Hors-ligne / Synchronisé
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          const Icon(
                            Icons.calendar_month_rounded,
                            size: 17,
                            color: Color(0xFF157A2E),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                "Né(s) le : ${DateFormat('dd/MM/yyyy').format(naissance.birthDate)}",
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF3E4E42),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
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
            ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Image.asset(
                'assets/images/issue_vivants.jpg',
                width: 115,
                height: 115,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => CircleAvatar(
                  radius: 42,
                  backgroundColor: const Color(0xFF157A2E).withValues(alpha: 0.12),
                  child: const Icon(
                    Icons.child_care_rounded,
                    size: 46,
                    color: Color(0xFF157A2E),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              "Aucune naissance déclarée",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: Color(0xFF144521),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              "Enregistrez les mises bas de votre troupeau pour ajouter automatiquement les petits à Mon Cheptel.",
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

class _NaissancesHeaderPainter extends CustomPainter {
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

class _NaissancesMeadowPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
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
