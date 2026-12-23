import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/constants/elevage_rules.dart';
import '../../../core/services/audio_guide_service.dart';
import '../../../data/models/animal/animal_model.dart';
import '../../../data/models/ferme/ferme_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/ferme_provider.dart';
import '../../providers/animal_provider.dart';

class AnimalListScreen extends StatefulWidget {
  const AnimalListScreen({super.key});

  @override
  State<AnimalListScreen> createState() => _AnimalListScreenState();
}

class _AnimalListScreenState extends State<AnimalListScreen> {
  final TextEditingController _searchController = TextEditingController();
  String? _selectedFarmId;
  String _selectedFilter = 'Tous';
  String _searchQuery = '';
  Map<String, String> _customPhotos = {};

  Future<void> _chargerPhotosPerso() async {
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
        _customPhotos = map;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      await _chargerPhotosPerso();
      if (mounted) {
        final userId = context.read<AuthProvider>().currentUser?.id;
        if (userId != null) {
          final fermeProv = context.read<FermeProvider>();
          final animalProv = context.read<AnimalProvider>();
          await fermeProv.chargerFermes(userId);
          final fermes = fermeProv.fermes;
          if (fermes.isNotEmpty && mounted) {
            final firstFarmId = fermes.first.id;
            setState(() {
              _selectedFarmId = firstFarmId;
            });
            await animalProv.chargerAnimaux(firstFarmId);
          }
        }
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// Retourne automatiquement l'image correspondant à la race de l'animal
  /// (ou à défaut l'image de son espèce).
  String _getRaceImage(String race, String type) {
    final r = race.toLowerCase();
    final t = type.toLowerCase();

    // 1. Races Ovines
    if (r.contains('bali')) return 'assets/images/race_balibali.jpg';
    if (r.contains('touabire')) return 'assets/images/race_touabire.jpg';
    if (r.contains('peul')) return 'assets/images/race_peulpeul.jpg';
    if (r.contains('ladoum')) return 'assets/images/type_ovins.jpg';

    // 2. Races Caprines
    if (r.contains('sahel')) return 'assets/images/race_chevre_sahel.jpg';
    if (r.contains('guerra')) return 'assets/images/race_chevre_guerra.jpg';
    if (r.contains('maradi')) return 'assets/images/race_chevre_maradi.jpg';
    if (r.contains('djallon') && (t.contains('caprin') || r.contains('chèvre') || r.contains('chevre'))) {
      return 'assets/images/race_chevre_djallonke.jpg';
    }
    if (r.contains('djallon')) return 'assets/images/race_djallonke.jpg';

    // 3. Races Bovines
    if (r.contains('gobra')) return 'assets/images/race_gobra.jpg';
    if (r.contains('ndama')) return 'assets/images/race_ndama.jpg';
    if (r.contains('djakor')) return 'assets/images/race_djakore.jpg';
    if (r.contains('montb') || r.contains('holstein')) return 'assets/images/race_montbeliarde.jpg';
    if (r.contains('guzerat')) return 'assets/images/race_guzerat.png';

    // 4. Races Volailles
    if (r.contains('pondeuse')) return 'assets/images/race_pondeuse.jpg';
    if (r.contains('chair')) return 'assets/images/race_poulet_chair.jpg';
    if (r.contains('pintade')) return 'assets/images/race_pintade.jpg';
    if (r.contains('dinde')) return 'assets/images/race_dinde.jpg';
    if (r.contains('canard')) return 'assets/images/race_canard.jpg';
    if (r.contains('local') || r.contains('guinar') || r.contains('poulet')) {
      return 'assets/images/race_poulet_local.jpg';
    }

    // 5. Fallback par espèce
    if (t.contains('bovin')) return 'assets/images/type_bovins.jpg';
    if (t.contains('ovin')) return 'assets/images/type_ovins.jpg';
    if (t.contains('caprin')) return 'assets/images/type_caprins.jpg';
    if (t.contains('volaille') || t.contains('avicole')) return 'assets/images/type_avicoles.jpg';

    return 'assets/images/type_bovins.jpg';
  }

  void _playVoiceSearchHint() {
    AudioGuideService.play(
      context,
      audioKey: 'mon_cheptel',
      fallbackText:
          "Voici tous vos animaux. Touchez un animal pour voir sa fiche, touchez son poids pour le modifier, ou touchez le badge de santé.",
    );
  }

  void _showHealthUpdateDialog(BuildContext context, AnimalModel animal) {
    String selectedStatus = animal.statutSante;
    final statuts = ['Sain', 'En traitement', 'Malade', 'Blessé', 'Décédé'];

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: Row(
                children: [
                  const Icon(Icons.health_and_safety_rounded, color: Color(0xFF157A2E)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      "Santé • ${animal.earTag}",
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                    ),
                  ),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: statuts.map((status) {
                  final bool isChosen = selectedStatus == status;
                  return ListTile(
                    onTap: () {
                      setDialogState(() {
                        selectedStatus = status;
                      });
                    },
                    leading: Icon(
                      isChosen ? Icons.radio_button_checked : Icons.radio_button_off,
                      color: const Color(0xFF157A2E),
                    ),
                    title: Text(
                      status,
                      style: TextStyle(
                        fontWeight: isChosen ? FontWeight.w900 : FontWeight.w600,
                        color: const Color(0xFF123C1E),
                      ),
                    ),
                  );
                }).toList(),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text("Annuler", style: TextStyle(color: Colors.grey)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF157A2E),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () async {
                    final animalProv = context.read<AnimalProvider>();
                    Navigator.pop(dialogContext);
                    await animalProv.mettreAJourSante(
                      animal.id,
                      animal.farmId,
                      selectedStatus,
                    );
                  },
                  child: const Text("Enregistrer", style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showWeightUpdateDialog(BuildContext context, AnimalModel animal) {
    final double initialPoids = animal.poids ?? 45.0;
    final TextEditingController poidsCtrl = TextEditingController(
      text: initialPoids == initialPoids.roundToDouble()
          ? initialPoids.toInt().toString()
          : initialPoids.toStringAsFixed(1),
    );
    final double step = 0.5;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            void ajuster(double delta) {
              final cur = double.tryParse(poidsCtrl.text.trim().replaceAll(',', '.')) ?? initialPoids;
              final next = (cur + delta).clamp(0.1, 1500.0);
              setDialogState(() {
                poidsCtrl.text = next == next.roundToDouble()
                    ? next.toInt().toString()
                    : next.toStringAsFixed(1);
              });
            }

            return AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
              title: Row(
                children: [
                  const CircleAvatar(
                    radius: 18,
                    backgroundColor: Color(0xFF157A2E),
                    child: Icon(Icons.scale_rounded, color: Colors.white, size: 20),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      "Poids • ${animal.earTag}",
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF123C1E),
                      ),
                    ),
                  ),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    "${animal.type} • Race ${animal.race}",
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: Colors.black54,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEAF4EC),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: const Color(0xFFC2E0C7)),
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          IconButton(
                            onPressed: () => ajuster(-step),
                            style: IconButton.styleFrom(
                              backgroundColor: const Color(0xFF157A2E),
                              minimumSize: const Size(40, 40),
                            ),
                            icon: const Icon(Icons.remove, color: Colors.white, size: 22),
                          ),
                          const SizedBox(width: 8),
                          SizedBox(
                            width: 74,
                            child: TextField(
                              controller: poidsCtrl,
                              textAlign: TextAlign.center,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(RegExp(r'^\d*[\.,]?\d*')),
                              ],
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF123C1E),
                              ),
                              decoration: InputDecoration(
                                filled: true,
                                fillColor: Colors.white,
                                contentPadding: const EdgeInsets.symmetric(vertical: 8),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(color: Color(0xFFC2E0C7)),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Text(
                            "kg",
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF123C1E),
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            onPressed: () => ajuster(step),
                            style: IconButton.styleFrom(
                              backgroundColor: const Color(0xFF157A2E),
                              minimumSize: const Size(40, 40),
                            ),
                            icon: const Icon(Icons.add, color: Colors.white, size: 22),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text("Annuler", style: TextStyle(color: Colors.grey)),
                ),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF157A2E),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () async {
                    final animalProv = context.read<AnimalProvider>();
                    final messenger = ScaffoldMessenger.of(context);
                    final val = double.tryParse(
                          poidsCtrl.text.trim().replaceAll(',', '.'),
                        ) ??
                        initialPoids;
                    Navigator.pop(dialogContext);
                    final ok = await animalProv.mettreAJourPoids(
                      animal.id,
                      animal.farmId,
                      val,
                    );
                    if (ok) {
                      messenger.showSnackBar(
                        SnackBar(
                          content: Text(
                            "Poids de ${animal.earTag} mis à jour : $val kg",
                          ),
                          backgroundColor: const Color(0xFF157A2E),
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.check_rounded, size: 18),
                  label: const Text(
                    "Enregistrer",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showAnimalActionsSheet(BuildContext context, AnimalModel animal) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                "Actions • ${animal.earTag} (${animal.race})",
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF123C1E),
                ),
              ),
              const SizedBox(height: 12),
              ListTile(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                tileColor: const Color(0xFFF3F8F3),
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFF157A2E),
                  child: Icon(Icons.scale_rounded, color: Colors.white, size: 20),
                ),
                title: const Text(
                  "Modifier le poids",
                  style: TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF123C1E)),
                ),
                subtitle: Text("Poids actuel : ${animal.poids ?? 0.0} kg"),
                onTap: () {
                  Navigator.pop(ctx);
                  _showWeightUpdateDialog(context, animal);
                },
              ),
              const SizedBox(height: 8),
              ListTile(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                tileColor: const Color(0xFFF3F8F3),
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFF157A2E),
                  child: Icon(Icons.health_and_safety_rounded, color: Colors.white, size: 20),
                ),
                title: const Text(
                  "Modifier l'état de santé",
                  style: TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF123C1E)),
                ),
                subtitle: Text("Statut actuel : ${animal.statutSante}"),
                onTap: () {
                  Navigator.pop(ctx);
                  _showHealthUpdateDialog(context, animal);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showAnimalDetailsSheet(BuildContext context, AnimalModel animal) {
    final raceImg = _getRaceImage(animal.race, animal.type);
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
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.asset(
                      raceImg,
                      width: 72,
                      height: 72,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Boucle N° ${animal.earTag}",
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF123C1E),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "${animal.type} • ${animal.sexe} • Race ${animal.race}",
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: Colors.black54,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const Divider(height: 28),
              Row(
                children: [
                  Expanded(
                    child: _buildDetailRow(
                      Icons.monitor_weight_outlined,
                      "Poids actuel",
                      "${animal.poids ?? 0.0} kg",
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () {
                      Navigator.pop(ctx);
                      _showWeightUpdateDialog(context, animal);
                    },
                    icon: const Icon(Icons.edit_rounded, size: 16, color: Color(0xFF157A2E)),
                    label: const Text(
                      "Modifier",
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF157A2E),
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _buildDetailRow(
                Icons.calendar_today_outlined,
                "Date de naissance",
                DateFormat('dd/MM/yyyy').format(animal.dateNaissance),
              ),
              const SizedBox(height: 10),
              _buildDetailRow(Icons.favorite_outline, "État de santé", animal.statutSante),
              const SizedBox(height: 10),
              _buildDetailRow(
                Icons.cloud_queue,
                "Synchronisation",
                animal.isSynced ? "Synchronisé" : "Enregistré sur le téléphone (Hors-ligne)",
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(ctx);
                        _showWeightUpdateDialog(context, animal);
                      },
                      icon: const Icon(Icons.scale_rounded, color: Color(0xFF157A2E), size: 18),
                      label: const FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text("Modifier poids"),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF157A2E),
                        side: const BorderSide(color: Color(0xFF157A2E), width: 1.5),
                        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(ctx);
                        _showHealthUpdateDialog(context, animal);
                      },
                      icon: const Icon(Icons.medical_services_outlined, color: Color(0xFF157A2E), size: 18),
                      label: const FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text("Changer santé"),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF157A2E),
                        side: const BorderSide(color: Color(0xFF157A2E), width: 1.5),
                        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 20, color: const Color(0xFF157A2E)),
        const SizedBox(width: 10),
        Text(
          "$label : ",
          style: const TextStyle(fontSize: 14, color: Colors.black54, fontWeight: FontWeight.w600),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontSize: 14, color: Color(0xFF123C1E), fontWeight: FontWeight.w800),
          ),
        ),
      ],
    );
  }

  String _getAnimalEmoji(String type) {
    final t = type.toLowerCase();
    if (t.contains('bovin') || t.contains('vache')) return '🐄';
    if (t.contains('ovin') || t.contains('mouton')) return '🐑';
    if (t.contains('caprin') || t.contains('chevre') || t.contains('chèvre')) return '🐐';
    if (t.contains('volaille') || t.contains('poulet') || t.contains('avicole')) return '🐓';
    return '🐾';
  }

  String _getSingularType(String type) {
    final t = type.toLowerCase();
    if (t.contains('bovin')) return 'Bovin';
    if (t.contains('ovin')) return 'Ovin';
    if (t.contains('caprin')) return 'Caprin';
    if (t.contains('volaille')) return 'Volaille';
    return type;
  }

  List<String> _filtersPourFerme(FermeModel? ferme) {
    if (ferme == null || ElevageRules.estFermeMixte(ferme.type)) {
      return const ['Tous', 'Bovins', 'Ovins', 'Caprins', 'Volailles', 'Malades'];
    }
    final autorisees = ElevageRules.especesAutoriseesPourFerme(ferme.type);
    return ['Tous', autorisees.first, 'Malades'];
  }

  List<AnimalModel> _filterAnimaux(List<AnimalModel> all, FermeModel? ferme) {
    return all.where((a) {
      if (ferme != null && !ElevageRules.animalAutoriseDansFerme(a.type, ferme.type)) {
        return false;
      }

      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        final matchTag = a.earTag.toLowerCase().contains(q);
        final matchRace = a.race.toLowerCase().contains(q);
        final matchType = a.type.toLowerCase().contains(q);
        if (!matchTag && !matchRace && !matchType) return false;
      }

      if (_selectedFilter == 'Tous') return true;
      if (_selectedFilter == 'Malades') {
        return a.statutSante.toLowerCase() != 'sain';
      }
      final filterRoot = _selectedFilter.substring(0, _selectedFilter.length - 1).toLowerCase();
      return a.type.toLowerCase().contains(filterRoot);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final fermeProvider = context.watch<FermeProvider>();
    final animalProvider = context.watch<AnimalProvider>();
    final fermes = fermeProvider.fermes;

    FermeModel? currentFerme;
    for (final f in fermes) {
      if (f.id == _selectedFarmId) {
        currentFerme = f;
        break;
      }
    }

    final filtersDisponibles = _filtersPourFerme(currentFerme);
    final activeFilter =
        filtersDisponibles.contains(_selectedFilter) ? _selectedFilter : 'Tous';
    final filteredAnimaux = _filterAnimaux(animalProvider.animaux, currentFerme);

    return Scaffold(
      backgroundColor: const Color(0xFFF6F7F4),
      body: Column(
        children: [
          // ====================================================
          // 1. EN-TÊTE VERT COURBÉ ("Mon Cheptel")
          // ====================================================
          _buildCurvedHeader(context),

          // Bandeau ferme active + sélecteur si plusieurs fermes
          if (fermes.isNotEmpty)
            Container(
              margin: const EdgeInsets.fromLTRB(14, 4, 14, 0),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFE7F5E8),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  const Icon(Icons.warehouse_rounded, color: Color(0xFF157A2E), size: 18),
                  const SizedBox(width: 8),
                  const Text(
                    "Ferme : ",
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                  ),
                  Expanded(
                    child: fermes.length > 1
                        ? DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: _selectedFarmId,
                              isDense: true,
                              isExpanded: true,
                              items: fermes.map((f) {
                                final labelType =
                                    f.type.toLowerCase().contains('avicole') ? 'Volailles' : f.type;
                                return DropdownMenuItem(
                                  value: f.id,
                                  child: Text(
                                    "${f.name} ($labelType)",
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w900,
                                      color: Color(0xFF123C1E),
                                      fontSize: 13.5,
                                    ),
                                  ),
                                );
                              }).toList(),
                              onChanged: (farmId) {
                                if (farmId != null) {
                                  setState(() {
                                    _selectedFarmId = farmId;
                                    _selectedFilter = 'Tous';
                                  });
                                  context.read<AnimalProvider>().chargerAnimaux(farmId);
                                }
                              },
                            ),
                          )
                        : Text(
                            "${currentFerme?.name ?? fermes.first.name} (${(currentFerme?.type ?? fermes.first.type).toLowerCase().contains('avicole') ? 'Volailles' : (currentFerme?.type ?? fermes.first.type)})",
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF123C1E),
                              fontSize: 13.5,
                            ),
                          ),
                  ),
                ],
              ),
            ),

          // ====================================================
          // 2. BARRE DE RECHERCHE + FILTRE ("Tous v")
          // ====================================================
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
            child: Row(
              children: [
                // Champ de recherche arrondi
                Expanded(
                  child: Container(
                    height: 46,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF0F2EE),
                      borderRadius: BorderRadius.circular(26),
                      border: Border.all(color: Colors.white, width: 1.5),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.search_rounded, color: Color(0xFF157A2E), size: 24),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: _searchController,
                            onChanged: (val) {
                              setState(() {
                                _searchQuery = val;
                              });
                            },
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF123C1E),
                            ),
                            decoration: InputDecoration(
                              hintText: "Rechercher un animal...",
                              hintStyle: TextStyle(
                                fontSize: 13.5,
                                color: Colors.grey.shade600,
                                fontWeight: FontWeight.w500,
                              ),
                              border: InputBorder.none,
                              isDense: true,
                              contentPadding: EdgeInsets.zero,
                            ),
                          ),
                        ),
                        if (_searchQuery.isNotEmpty)
                          GestureDetector(
                            onTap: () {
                              _searchController.clear();
                              setState(() {
                                _searchQuery = '';
                              });
                            },
                            child: const Icon(Icons.close_rounded, size: 18, color: Colors.grey),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 10),

                // Bouton Filtre ("Tous v")
                Container(
                  height: 46,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(26),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: activeFilter,
                      icon: const Padding(
                        padding: EdgeInsets.only(left: 4),
                        child: Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: Color(0xFF123C1E),
                          size: 22,
                        ),
                      ),
                      items: filtersDisponibles.map((f) {
                        return DropdownMenuItem(
                          value: f,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.filter_alt_outlined,
                                color: Color(0xFF157A2E),
                                size: 20,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                f,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w900,
                                  color: Color(0xFF123C1E),
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() {
                            _selectedFilter = val;
                          });
                        }
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ====================================================
          // 3. LISTE DES ANIMAUX + ILLUSTRATION PASTORALE
          // ====================================================
          Expanded(
            child: animalProvider.isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: Color(0xFF157A2E)),
                  )
                : RefreshIndicator(
                    color: const Color(0xFF157A2E),
                    onRefresh: () async {
                      if (_selectedFarmId != null) {
                        await animalProvider.chargerAnimaux(_selectedFarmId!);
                      }
                    },
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(14, 6, 14, 16),
                      children: [
                        ...filteredAnimaux.map(
                          (animal) => _buildRichAnimalCard(context, animal),
                        ),
                        const SizedBox(height: 12),
                        _buildIllustrationAndAction(
                          context,
                          hasAnimals: filteredAnimaux.isNotEmpty,
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),

      // ====================================================
      // 4. BARRE DE NAVIGATION INFÉRIEURE (4 ONGLETS)
      // ====================================================
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 1,
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: const Color(0xFF157A2E),
        unselectedItemColor: Colors.grey.shade600,
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12),
        unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
        onTap: (index) {
          if (index == 0) {
            Navigator.pushReplacementNamed(context, '/home');
          } else if (index == 2) {
            Navigator.pushNamed(context, '/naissances');
          } else if (index == 3) {
            Navigator.pushNamed(context, '/fermes');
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
  // EN-TÊTE VERT COURBÉ ("Mon Cheptel")
  // ====================================================
  Widget _buildCurvedHeader(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;
    return SizedBox(
      height: topPadding + 104,
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _CheptelHeaderPainter(),
            ),
          ),
          // Silhouette d'arbres et clôture à droite
          Positioned(
            right: 76,
            bottom: 18,
            child: Row(
              children: [
                Icon(
                  Icons.park_rounded,
                  color: const Color(0xFF0E531D).withValues(alpha: 0.65),
                  size: 26,
                ),
                const SizedBox(width: 4),
                Icon(
                  Icons.fence_rounded,
                  color: const Color(0xFF0E531D).withValues(alpha: 0.55),
                  size: 22,
                ),
                const SizedBox(width: 4),
                Icon(
                  Icons.park_rounded,
                  color: const Color(0xFF0E531D).withValues(alpha: 0.65),
                  size: 22,
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.only(
              top: topPadding + 12,
              left: 12,
              right: 14,
            ),
            child: Row(
              children: [
                // Bouton retour + icône grange sur prairies
                InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.arrow_back_rounded, color: Colors.white, size: 22),
                        SizedBox(width: 4),
                        Icon(Icons.warehouse_rounded, color: Colors.white, size: 30),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        "Mon Cheptel",
                        style: TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        "Gérez et suivez tous vos animaux",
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
                // Bouton Micro rond vert clair à droite
                InkWell(
                  borderRadius: BorderRadius.circular(26),
                  onTap: _playVoiceSearchHint,
                  child: Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        colors: [Color(0xFF7ED957), Color(0xFF42A832)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.6),
                        width: 1.8,
                      ),
                    ),
                    child: const Icon(
                      Icons.volume_up_rounded,
                      color: Colors.white,
                      size: 26,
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
  // CARTE D'ANIMAL RICHE AVEC PHOTO AUTOMATIQUE DE LA RACE
  // ====================================================
  Widget _buildRichAnimalCard(BuildContext context, AnimalModel animal) {
    final String emoji = _getAnimalEmoji(animal.type);
    final String singularType = _getSingularType(animal.type);
    final String raceImage = _getRaceImage(animal.race, animal.type);
    final bool isFemale = animal.sexe.toLowerCase().contains('femelle');

    // Couleurs du badge de santé
    final String santeLower = animal.statutSante.toLowerCase();
    final bool isSain = santeLower == 'sain';
    final bool isSurveiller = santeLower.contains('surveiller') ||
        santeLower.contains('observation') ||
        santeLower.contains('traitement');

    final Color badgeBg = isSain
        ? const Color(0xFFE5F4E7)
        : (isSurveiller ? const Color(0xFFFFF3CD) : const Color(0xFFFDE8E8));
    final Color badgeText = isSain
        ? const Color(0xFF145523)
        : (isSurveiller ? const Color(0xFFB76E00) : const Color(0xFFC62828));
    final Color dotColor = isSain
        ? const Color(0xFF56B836)
        : (isSurveiller ? const Color(0xFFF59E0B) : const Color(0xFFDC2626));

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(10),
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
          bottom: BorderSide(color: Color(0xFF4CAF50), width: 3),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // 1. Vignette photo de la race à gauche + coche verte en haut à droite
          GestureDetector(
            onTap: () => _showAnimalDetailsSheet(context, animal),
            child: SizedBox(
              width: 92,
              height: 98,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: _customPhotos[animal.id] != null &&
                              File(_customPhotos[animal.id]!).existsSync()
                          ? Image.file(
                              File(_customPhotos[animal.id]!),
                              fit: BoxFit.cover,
                            )
                          : Image.asset(
                              raceImage,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => Container(
                                color: const Color(0xFFDCEFD8),
                                child: Center(
                                  child: Text(emoji, style: const TextStyle(fontSize: 42)),
                                ),
                              ),
                            ),
                    ),
                  ),
                  Positioned(
                    top: 4,
                    right: 4,
                    child: Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFF218838),
                        border: Border.all(color: Colors.white, width: 1.8),
                      ),
                      child: const Icon(
                        Icons.check_rounded,
                        color: Colors.white,
                        size: 15,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),

          // 2. Colonne Centrale : Pilule Boucle, Espèce - Sexe, Race, Poids
          Expanded(
            flex: 11,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Pilule Numéro de Boucle (ex: 🐄 SN-101)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE5F4E7),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(emoji, style: const TextStyle(fontSize: 15)),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          animal.earTag,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF123C1E),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 7),

                // Ligne Espèce - Sexe
                Row(
                  children: [
                    const Icon(Icons.pets_rounded, size: 14, color: Color(0xFF157A2E)),
                    const SizedBox(width: 4),
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          "$singularType - ${animal.sexe}",
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF1F2D23),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),

                // Ligne Race
                Row(
                  children: [
                    const Icon(Icons.home_rounded, size: 14, color: Color(0xFF157A2E)),
                    const SizedBox(width: 4),
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          "Race : ${animal.race}",
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF1F2D23),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),

                // Ligne Poids (cliquable pour modifier le poids)
                InkWell(
                  onTap: () => _showWeightUpdateDialog(context, animal),
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 1.5),
                    child: Row(
                      children: [
                        const Icon(Icons.shopping_bag_rounded, size: 14, color: Color(0xFF157A2E)),
                        const SizedBox(width: 4),
                        Expanded(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Row(
                              children: [
                                Text(
                                  "Poids : ${animal.poids ?? 45.0} kg",
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF1F2D23),
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                const Icon(
                                  Icons.edit_rounded,
                                  size: 12,
                                  color: Color(0xFF157A2E),
                                ),
                              ],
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

          // Séparateur vertical
          Container(
            height: 76,
            width: 1,
            color: Colors.grey.shade200,
            margin: const EdgeInsets.symmetric(horizontal: 6),
          ),

          // 3. Colonne Droite : Badge Santé, Date de naissance, Bouton "Voir détails" & Menu ":"
          Expanded(
            flex: 10,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                // Badge Santé cliquable (point vert + Sain)
                InkWell(
                  onTap: () => _showHealthUpdateDialog(context, animal),
                  borderRadius: BorderRadius.circular(18),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: badgeBg,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: dotColor,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Flexible(
                          child: Text(
                            animal.statutSante,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                              color: badgeText,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),

                // Date de naissance
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    const Icon(Icons.calendar_month_rounded, size: 14, color: Color(0xFF157A2E)),
                    const SizedBox(width: 3),
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          "${isFemale ? 'Née' : 'Né'} le : ${DateFormat('dd/MM/yyyy').format(animal.dateNaissance)}",
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFF1F2D23),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Bouton "Voir détails" + Bouton ":"
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () => _showAnimalDetailsSheet(context, animal),
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 6),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE5F4E7),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.visibility_rounded, size: 14, color: Color(0xFF157A2E)),
                              SizedBox(width: 4),
                              Flexible(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    "Voir détails",
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w900,
                                      color: Color(0xFF123C1E),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    InkWell(
                      onTap: () => _showAnimalActionsSheet(context, animal),
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color(0xFFE5F4E7),
                        ),
                        child: const Icon(
                          Icons.more_vert_rounded,
                          size: 17,
                          color: Color(0xFF123C1E),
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

  // ====================================================
  // ILLUSTRATION PASTORALE + BOUTON "+ Enregistrer un animal"
  // ====================================================
  Widget _buildIllustrationAndAction(BuildContext context, {required bool hasAnimals}) {
    return Column(
      children: [
        // Médaillon illustré (Vache au pâturage)
        Container(
          width: 245,
          height: 175,
          decoration: BoxDecoration(
            gradient: const RadialGradient(
              colors: [
                Color(0xFFD8F0FE),
                Color(0xFFEAF7E8),
                Color(0x00F6F7F4),
              ],
              radius: 0.75,
            ),
            borderRadius: BorderRadius.circular(120),
          ),
          child: Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: Image.asset(
                'assets/images/type_bovins.jpg',
                width: 220,
                height: 140,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const Text(
                  "🐄🌿",
                  style: TextStyle(fontSize: 54),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          hasAnimals ? "Aucun autre animal enregistré" : "Aucun animal enregistré",
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 20.5,
            fontWeight: FontWeight.w900,
            color: Color(0xFF144521),
          ),
        ),
        const SizedBox(height: 6),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 22),
          child: Text(
            "Commencez par enregistrer votre premier animal dans votre cheptel.",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w500,
              color: Color(0xFF5A655D),
              height: 1.3,
            ),
          ),
        ),
        const SizedBox(height: 18),

        // Gros bouton vert "+ Enregistrer un animal" avec halo vert tendre
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Container(
            padding: const EdgeInsets.all(3.5),
            decoration: BoxDecoration(
              color: const Color(0xFFB7E49E),
              borderRadius: BorderRadius.circular(34),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF157A2E).withValues(alpha: 0.25),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: () async {
                  final animalProv = context.read<AnimalProvider>();
                  await Navigator.pushNamed(context, '/ajouter-animal');
                  await _chargerPhotosPerso();
                  if (_selectedFarmId != null && mounted) {
                    animalProv.chargerAnimaux(_selectedFarmId!);
                  }
                },
                icon: Container(
                  width: 32,
                  height: 32,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                  ),
                  child: const Icon(
                    Icons.add_rounded,
                    color: Color(0xFF157A2E),
                    size: 24,
                  ),
                ),
                label: const Text(
                  "Enregistrer un animal",
                  style: TextStyle(
                    fontSize: 17.5,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF17792C),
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
    );
  }
}

// ====================================================
// PAINTER : EN-TÊTE VERT COURBÉ ("Mon Cheptel")
// ====================================================
class _CheptelHeaderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    final bgPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF126124), Color(0xFF258435), Color(0xFF3A9D44)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(rect);

    final mainPath = Path()
      ..lineTo(0, size.height - 16)
      ..quadraticBezierTo(
        size.width * 0.30,
        size.height + 6,
        size.width * 0.62,
        size.height - 10,
      )
      ..quadraticBezierTo(
        size.width * 0.84,
        size.height - 20,
        size.width,
        size.height - 8,
      )
      ..lineTo(size.width, 0)
      ..close();

    canvas.drawPath(mainPath, bgPaint);

    // Colline vert clair à droite
    final hillPaint = Paint()
      ..color = const Color(0xFF81C74B).withValues(alpha: 0.45);

    final hillPath = Path()
      ..moveTo(size.width * 0.48, size.height - 6)
      ..quadraticBezierTo(
        size.width * 0.76,
        size.height - 30,
        size.width,
        size.height - 12,
      )
      ..lineTo(size.width, size.height - 6)
      ..close();

    canvas.drawPath(hillPath, hillPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
