import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../../../core/services/audio_guide_service.dart';
import '../../../data/models/animal/animal_model.dart';
import '../../../data/models/ferme/ferme_model.dart';
import '../../../data/models/lait/production_lait_model.dart';
import '../../providers/animal_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/ferme_provider.dart';
import '../../providers/production_lait_provider.dart';

class AjouterLaitScreen extends StatefulWidget {
  const AjouterLaitScreen({super.key});

  @override
  State<AjouterLaitScreen> createState() => _AjouterLaitScreenState();
}

class _AjouterLaitScreenState extends State<AjouterLaitScreen> {
  final TextEditingController _quantiteController = TextEditingController(text: '5.0');
  final TextEditingController _observationsController = TextEditingController();

  String? _selectedFarmId;
  String? _selectedAnimalId; // null = Toute la ferme (par défaut)
  DateTime _selectedDate = DateTime.now();
  String _selectedPeriode = 'Matin';
  String _selectedDestination = 'Vente';
  Map<String, String> _customAnimalPhotos = {};

  final List<Map<String, dynamic>> _periodes = [
    {'label': 'Matin', 'icon': Icons.wb_sunny_rounded},
    {'label': 'Soir', 'icon': Icons.nights_stay_rounded},
    {'label': 'Journée', 'icon': Icons.schedule_rounded},
  ];

  final List<String> _destinations = ['Vente', 'Autoconsommation', 'Mixte'];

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
        await fermeProv.chargerFermes(userId);
        final laitiers = fermeProv.fermes.where((f) => f.produitLait).toList();
        final liste = laitiers.isNotEmpty ? laitiers : fermeProv.fermes;
        if (liste.isNotEmpty && mounted) {
          final firstId = liste.first.id;
          setState(() => _selectedFarmId = firstId);
          await animalProv.chargerAnimaux(firstId);
        }
      }
    });
  }

  @override
  void dispose() {
    _quantiteController.dispose();
    _observationsController.dispose();
    super.dispose();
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
      setState(() => _customAnimalPhotos = map);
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
    if (t.contains('bovin')) return 'assets/images/type_bovins.jpg';
    if (t.contains('ovin')) return 'assets/images/type_ovins.jpg';
    if (t.contains('caprin')) return 'assets/images/type_caprins.jpg';
    return 'assets/images/type_bovins.jpg';
  }

  Widget _buildAnimalThumb(AnimalModel animal) {
    final customPath = _customAnimalPhotos[animal.id];
    if (customPath != null && File(customPath).existsSync()) {
      return Image.file(File(customPath), width: 48, height: 42, fit: BoxFit.cover);
    }
    return Image.asset(
      _getRaceImage(animal.race, animal.type),
      width: 48,
      height: 42,
      fit: BoxFit.cover,
    );
  }

  void _ajusterQuantite(double delta) {
    final current =
        double.tryParse(_quantiteController.text.trim().replaceAll(',', '.')) ?? 5.0;
    final next = (current + delta).clamp(0.5, 500.0);
    setState(() {
      _quantiteController.text =
          next == next.roundToDouble() ? next.toInt().toString() : next.toStringAsFixed(1);
    });
  }

  Future<void> _onFarmChanged(String? farmId) async {
    if (farmId == null) return;
    final animalProv = context.read<AnimalProvider>();
    setState(() {
      _selectedFarmId = farmId;
      _selectedAnimalId = null;
    });
    await animalProv.chargerAnimaux(farmId);
  }

  void _showFarmSelector(List<FermeModel> fermes) {
    if (fermes.isEmpty) return;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Row(
              children: [
                Icon(Icons.warehouse_rounded, color: Color(0xFF0277BD), size: 26),
                SizedBox(width: 10),
                Text(
                  "Choisir la ferme",
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: fermes.length,
                itemBuilder: (_, index) {
                  final f = fermes[index];
                  final isSel = f.id == _selectedFarmId;
                  return Card(
                    elevation: 0,
                    color: isSel ? const Color(0xFFE1F5FE) : const Color(0xFFF6F9F5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: BorderSide(
                        color: isSel ? const Color(0xFF0277BD) : Colors.grey.shade300,
                        width: isSel ? 2 : 1,
                      ),
                    ),
                    child: ListTile(
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.asset(
                          'assets/images/mes_fermes.jpg',
                          width: 48,
                          height: 44,
                          fit: BoxFit.cover,
                        ),
                      ),
                      title: Text(f.name, style: const TextStyle(fontWeight: FontWeight.w900)),
                      subtitle: Text(
                        f.produitLait ? "Ferme laitière • ${f.type}" : "Élevage ${f.type}",
                      ),
                      trailing: isSel
                          ? const Icon(Icons.check_circle_rounded, color: Color(0xFF0277BD))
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
      ),
    );
  }

  void _showAnimalSelector(List<AnimalModel> animaux) {
    final femellesLaitieres = animaux
        .where((a) =>
            a.sexe.toLowerCase() == 'femelle' &&
            !a.type.toLowerCase().contains('volaille'))
        .toList();

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Row(
              children: [
                Icon(Icons.pets_rounded, color: Color(0xFF0277BD), size: 26),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    "Traite pour la ferme ou un animal ?",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            // Option 1 : Toute la ferme
            Card(
              elevation: 0,
              color: _selectedAnimalId == null ? const Color(0xFFE1F5FE) : const Color(0xFFF6F9F5),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(
                  color: _selectedAnimalId == null ? const Color(0xFF0277BD) : Colors.grey.shade300,
                  width: _selectedAnimalId == null ? 2 : 1,
                ),
              ),
              child: ListTile(
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.asset(
                    'assets/images/mes_fermes.jpg',
                    width: 48,
                    height: 42,
                    fit: BoxFit.cover,
                  ),
                ),
                title: const Text(
                  "Toute la ferme (Total global)",
                  style: TextStyle(fontWeight: FontWeight.w900),
                ),
                subtitle: const Text("Production cumulée de toutes les femelles traites"),
                trailing: _selectedAnimalId == null
                    ? const Icon(Icons.check_circle_rounded, color: Color(0xFF0277BD))
                    : null,
                onTap: () {
                  setState(() => _selectedAnimalId = null);
                  Navigator.pop(ctx);
                },
              ),
            ),
            const SizedBox(height: 6),
            if (femellesLaitieres.isNotEmpty)
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: femellesLaitieres.length,
                  itemBuilder: (_, index) {
                    final a = femellesLaitieres[index];
                    final isSel = a.id == _selectedAnimalId;
                    return Card(
                      elevation: 0,
                      color: isSel ? const Color(0xFFE1F5FE) : const Color(0xFFF6F9F5),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: BorderSide(
                          color: isSel ? const Color(0xFF0277BD) : Colors.grey.shade300,
                          width: isSel ? 2 : 1,
                        ),
                      ),
                      child: ListTile(
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: _buildAnimalThumb(a),
                        ),
                        title: Text(
                          "${a.earTag} • ${a.type} (${a.race})",
                          style: const TextStyle(fontWeight: FontWeight.w900),
                        ),
                        subtitle: const Text("Femelle laitière ♀"),
                        trailing: isSel
                            ? const Icon(Icons.check_circle_rounded, color: Color(0xFF0277BD))
                            : null,
                        onTap: () {
                          setState(() => _selectedAnimalId = a.id);
                          Navigator.pop(ctx);
                        },
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) => Theme(
        data: ThemeData.light().copyWith(
          colorScheme: const ColorScheme.light(primary: Color(0xFF0277BD)),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _submit(
    ProductionLaitProvider laitProvider,
    FermeProvider fermeProvider,
    List<FermeModel> fermes,
  ) async {
    if (_selectedFarmId == null) return;
    final quantite =
        double.tryParse(_quantiteController.text.trim().replaceAll(',', '.')) ?? 0.0;
    if (quantite <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Veuillez saisir une quantité de lait supérieure à 0 litre."),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    // Si la ferme n'était pas encore marquée comme laitière, on l'active automatiquement
    for (final f in fermes) {
      if (f.id == _selectedFarmId && !f.produitLait) {
        await fermeProvider.mettreAJourProduitLait(f.id, f.farmerId, true);
        break;
      }
    }

    final traite = ProductionLaitModel(
      id: const Uuid().v4(),
      farmId: _selectedFarmId!,
      animalId: _selectedAnimalId,
      dateTraite: _selectedDate,
      periode: _selectedPeriode,
      quantiteLitres: quantite,
      destination: _selectedDestination,
      observations: _observationsController.text.trim().isNotEmpty
          ? _observationsController.text.trim()
          : null,
      isSynced: false,
      updatedAt: DateTime.now(),
    );

    final ok = await laitProvider.ajouterTraite(traite);
    if (ok) {
      messenger.showSnackBar(
        SnackBar(
          content: Text("Traite enregistrée : $quantite L ($_selectedPeriode) !"),
          backgroundColor: const Color(0xFF0277BD),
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
        Icon(icon, color: const Color(0xFF0277BD), size: 20),
        const SizedBox(width: 8),
        Expanded(
          child: RichText(
            text: TextSpan(
              text: title,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: Color(0xFF14361C),
              ),
              children: [
                if (required)
                  const TextSpan(
                    text: " *",
                    style: TextStyle(color: Color(0xFFC62828), fontWeight: FontWeight.w900),
                  ),
                if (optional)
                  const TextSpan(
                    text: " (Optionnel)",
                    style: TextStyle(
                      fontSize: 13,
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
    final laitProvider = context.watch<ProductionLaitProvider>();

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
      body: Column(
        children: [
          _buildCurvedHeader(context),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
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
                                    width: 54,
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
                                const Icon(Icons.keyboard_arrow_down_rounded, size: 24),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),

                        // 2. SOURCE : TOUTE LA FERME OU ANIMAL PRÉCIS
                        _buildFieldHeader(
                          icon: Icons.pets_rounded,
                          title: "Animal trait",
                          optional: true,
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
                                  child: currentAnimal != null
                                      ? _buildAnimalThumb(currentAnimal)
                                      : Image.asset(
                                          'assets/images/production_lait.jpg',
                                          width: 48,
                                          height: 42,
                                          fit: BoxFit.cover,
                                        ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    currentAnimal != null
                                        ? "${currentAnimal.earTag} (${currentAnimal.type} - ${currentAnimal.race})"
                                        : "Toute la ferme (Total global)",
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF1A251D),
                                    ),
                                  ),
                                ),
                                const Icon(Icons.keyboard_arrow_down_rounded, size: 24),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),

                        // 3. QUANTITÉ DE LAIT (LITRES) *
                        _buildFieldHeader(
                          icon: Icons.water_drop_rounded,
                          title: "Quantité de lait (Litres)",
                          required: true,
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE1F5FE),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: const Color(0xFF81D4FA)),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              IconButton(
                                onPressed: () => _ajusterQuantite(-0.5),
                                style: IconButton.styleFrom(
                                  backgroundColor: const Color(0xFF0277BD),
                                  minimumSize: const Size(46, 46),
                                ),
                                icon: const Icon(Icons.remove, color: Colors.white, size: 26),
                              ),
                              const SizedBox(width: 14),
                              SizedBox(
                                width: 96,
                                child: TextField(
                                  controller: _quantiteController,
                                  textAlign: TextAlign.center,
                                  keyboardType:
                                      const TextInputType.numberWithOptions(decimal: true),
                                  inputFormatters: [
                                    FilteringTextInputFormatter.allow(RegExp(r'^\d*[\.,]?\d*')),
                                  ],
                                  style: const TextStyle(
                                    fontSize: 28,
                                    fontWeight: FontWeight.w900,
                                    color: Color(0xFF01579B),
                                  ),
                                  decoration: InputDecoration(
                                    filled: true,
                                    fillColor: Colors.white,
                                    contentPadding: const EdgeInsets.symmetric(vertical: 6),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(14),
                                      borderSide: const BorderSide(color: Color(0xFF81D4FA)),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Text(
                                "L",
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w900,
                                  color: Color(0xFF01579B),
                                ),
                              ),
                              const SizedBox(width: 14),
                              IconButton(
                                onPressed: () => _ajusterQuantite(0.5),
                                style: IconButton.styleFrom(
                                  backgroundColor: const Color(0xFF0277BD),
                                  minimumSize: const Size(46, 46),
                                ),
                                icon: const Icon(Icons.add, color: Colors.white, size: 26),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),

                        // 4. MOMENT DE LA TRAITE *
                        _buildFieldHeader(
                          icon: Icons.wb_sunny_outlined,
                          title: "Moment de la traite",
                          required: true,
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: _periodes.map((p) {
                            final String label = p['label'] as String;
                            final bool isSel = _selectedPeriode == label;
                            return Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 3),
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(14),
                                  onTap: () => setState(() => _selectedPeriode = label),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(vertical: 10),
                                    decoration: BoxDecoration(
                                      color: isSel
                                          ? const Color(0xFFE1F5FE)
                                          : const Color(0xFFF6F8F6),
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                        color: isSel
                                            ? const Color(0xFF0277BD)
                                            : Colors.grey.shade300,
                                        width: isSel ? 2 : 1,
                                      ),
                                    ),
                                    child: Column(
                                      children: [
                                        Icon(
                                          p['icon'] as IconData,
                                          size: 20,
                                          color: isSel
                                              ? const Color(0xFF0277BD)
                                              : Colors.grey.shade600,
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          label,
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w900,
                                            color: isSel
                                                ? const Color(0xFF01579B)
                                                : Colors.grey.shade700,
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
                        const SizedBox(height: 14),

                        // 5. DATE DE LA TRAITE
                        _buildFieldHeader(
                          icon: Icons.calendar_month_rounded,
                          title: "Date de la traite",
                        ),
                        const SizedBox(height: 6),
                        InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: _pickDate,
                          child: Container(
                            height: 48,
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF6F8F6),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: Colors.grey.shade300),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  DateFormat('dd/MM/yyyy').format(_selectedDate),
                                  style: const TextStyle(
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF1A251D),
                                  ),
                                ),
                                const Icon(Icons.calendar_today_rounded,
                                    color: Color(0xFF0277BD), size: 20),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),

                        // 6. DESTINATION DU LAIT
                        _buildFieldHeader(
                          icon: Icons.storefront_rounded,
                          title: "Utilisation du lait",
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: _destinations.map((dest) {
                            final isSel = _selectedDestination == dest;
                            return Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 3),
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(14),
                                  onTap: () => setState(() => _selectedDestination = dest),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 4),
                                    decoration: BoxDecoration(
                                      color: isSel
                                          ? const Color(0xFFE5F3E6)
                                          : const Color(0xFFF6F8F6),
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                        color: isSel
                                            ? const Color(0xFF157A2E)
                                            : Colors.grey.shade300,
                                        width: isSel ? 2 : 1,
                                      ),
                                    ),
                                    child: Center(
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Text(
                                          dest,
                                          style: TextStyle(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w900,
                                            color: isSel
                                                ? const Color(0xFF154D26)
                                                : Colors.grey.shade700,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 14),

                        // 7. OBSERVATIONS (OPTIONNEL)
                        _buildFieldHeader(
                          icon: Icons.notes_rounded,
                          title: "Observations",
                          optional: true,
                        ),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _observationsController,
                          decoration: InputDecoration(
                            hintText: "Ex : Lait vendu à la laiterie locale...",
                            filled: true,
                            fillColor: const Color(0xFFF6F8F6),
                            contentPadding:
                                const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide(color: Colors.grey.shade300),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide(color: Colors.grey.shade300),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),

                  // BOUTON ENREGISTRER LA TRAITE
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        color: const Color(0xFF81D4FA),
                        borderRadius: BorderRadius.circular(34),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF01579B).withValues(alpha: 0.28),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: SizedBox(
                        width: double.infinity,
                        height: 54,
                        child: ElevatedButton.icon(
                          onPressed: (laitProvider.isLoading || fermes.isEmpty)
                              ? null
                              : () => _submit(laitProvider, fermeProvider, fermes),
                          icon: const Icon(Icons.check_circle_outline_rounded,
                              color: Colors.white, size: 26),
                          label: laitProvider.isLoading
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                      color: Colors.white, strokeWidth: 2.5),
                                )
                              : const Text(
                                  "Enregistrer la traite",
                                  style: TextStyle(
                                    fontSize: 17.5,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.white,
                                  ),
                                ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF0277BD),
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
    );
  }

  Widget _buildCurvedHeader(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;
    return SizedBox(
      height: topPadding + 100,
      child: Stack(
        children: [
          Positioned.fill(child: CustomPaint(painter: _AjouterLaitHeaderPainter())),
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
                          "Enregistrer une Traite",
                          style: TextStyle(
                            fontSize: 20.5,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        "Saisissez la quantité de lait collectée",
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12.5,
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
                    audioKey: 'ajouter_lait',
                    fallbackText:
                        "Choisissez votre ferme, toute la ferme ou une femelle précise, indiquez les litres avec moins ou plus, choisissez Matin ou Soir, puis appuyez sur Enregistrer la traite.",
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
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AjouterLaitHeaderPainter extends CustomPainter {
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
