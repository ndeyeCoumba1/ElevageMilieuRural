import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../../../core/constants/senegal_localites.dart';
import '../../../core/services/audio_guide_service.dart';
import '../../../data/models/ferme/ferme_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/ferme_provider.dart';

class AjouterFermeScreen extends StatefulWidget {
  const AjouterFermeScreen({super.key});

  @override
  State<AjouterFermeScreen> createState() => _AjouterFermeScreenState();
}

class _AjouterFermeScreenState extends State<AjouterFermeScreen> {
  final _nomController = TextEditingController();
  final _localisationController = TextEditingController();

  String _selectedType = 'Bovins';
  int _superficieHa = 5;
  bool _produitLait = true;
  double? _latitude;
  double? _longitude;
  bool _photoAjoutee = false;
  String? _fermePhotoPath;
  final ImagePicker _picker = ImagePicker();

  Future<void> _choisirPhotoFerme() async {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt_rounded, color: Color(0xFF157A2E)),
                title: const Text("Prendre une photo", style: TextStyle(fontWeight: FontWeight.bold)),
                onTap: () async {
                  Navigator.pop(ctx);
                  final f = await _picker.pickImage(
                    source: ImageSource.camera,
                    imageQuality: 60,
                    maxWidth: 600,
                    maxHeight: 600,
                    requestFullMetadata: false,
                  );
                  if (f != null && mounted) {
                    setState(() {
                      _fermePhotoPath = f.path;
                      _photoAjoutee = true;
                    });
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_rounded, color: Color(0xFF157A2E)),
                title: const Text("Choisir dans la galerie", style: TextStyle(fontWeight: FontWeight.bold)),
                onTap: () async {
                  Navigator.pop(ctx);
                  final f = await _picker.pickImage(
                    source: ImageSource.gallery,
                    imageQuality: 60,
                    maxWidth: 600,
                    maxHeight: 600,
                    requestFullMetadata: false,
                  );
                  if (f != null && mounted) {
                    setState(() {
                      _fermePhotoPath = f.path;
                      _photoAjoutee = true;
                    });
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  final List<Map<String, String>> _typesElevage = [
    {
      'label': 'Bovins',
      'value': 'Bovins',
      'emoji': '🐄',
      'image': 'assets/images/type_bovins.jpg',
    },
    {
      'label': 'Caprins',
      'value': 'Caprins',
      'emoji': '🐐',
      'image': 'assets/images/type_caprins.jpg',
    },
    {
      'label': 'Ovins',
      'value': 'Ovins',
      'emoji': '🐑',
      'image': 'assets/images/type_ovins.jpg',
    },
    {
      'label': 'Volailles',
      'value': 'Volailles',
      'emoji': '🐓',
      'image': 'assets/images/type_avicoles.jpg',
    },
    {
      'label': 'Mixte',
      'value': 'Mixte',
      'emoji': '🐄🐐🐓',
      'image': 'assets/images/type_mixte.jpg',
    },
  ];

  @override
  void dispose() {
    _nomController.dispose();
    _localisationController.dispose();
    super.dispose();
  }

  void _playAudioHint(String message) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFF176030),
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

  void _showVillageSelector() {
    RegionSenegal? regionSelectionnee;
    String recherche = '';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            // Filtrage si recherche active
            final List<LocaliteSenegal> resultatsRecherche = recherche.trim().isEmpty
                ? (regionSelectionnee?.localites ?? [])
                : SenegalLocalites.toutesLesLocalites
                    .where((l) =>
                        l.village.toLowerCase().contains(recherche.toLowerCase()) ||
                        l.departement.toLowerCase().contains(recherche.toLowerCase()) ||
                        l.region.toLowerCase().contains(recherche.toLowerCase()))
                    .toList();

            return DraggableScrollableSheet(
              expand: false,
              initialChildSize: 0.82,
              minChildSize: 0.55,
              maxChildSize: 0.94,
              builder: (_, scrollController) {
                return Padding(
                  padding: EdgeInsets.only(
                    left: 16,
                    right: 16,
                    top: 14,
                    bottom: MediaQuery.of(ctx).viewInsets.bottom + 14,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Poignée supérieure
                      Center(
                        child: Container(
                          width: 46,
                          height: 5,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade300,
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // En-tête avec bouton vocal d'aide
                      Row(
                        children: [
                          if (regionSelectionnee != null && recherche.isEmpty)
                            IconButton(
                              icon: const Icon(Icons.arrow_back_rounded, color: Color(0xFF157A2E), size: 28),
                              onPressed: () {
                                setModalState(() {
                                  regionSelectionnee = null;
                                });
                              },
                            )
                          else
                            const Icon(Icons.location_on_rounded, color: Color(0xFF157A2E), size: 28),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              regionSelectionnee == null
                                  ? "Choisir votre Région ou GPS"
                                  : "Villages — Région de ${regionSelectionnee!.nom}",
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF123C1E),
                              ),
                            ),
                          ),
                          IconButton(
                            style: IconButton.styleFrom(
                              backgroundColor: const Color(0xFFE7F6E8),
                            ),
                            icon: const Icon(Icons.volume_up_rounded, color: Color(0xFF157A2E)),
                            onPressed: () => _playAudioHint(
                              regionSelectionnee == null
                                  ? "Appuyez sur le gros bouton vert Ma position GPS automatique si vous ne savez pas lire, ou touchez votre région."
                                  : "Touchez le haut-parleur à droite d'un village pour écouter son nom, ou touchez le village pour le choisir.",
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      // ====================================================
                      // BOUTON ZÉRO LECTURE : POSITION GPS AUTOMATIQUE
                      // ====================================================
                      SizedBox(
                        height: 50,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            setState(() {
                              _latitude = 15.3484;
                              _longitude = -15.4799;
                              _localisationController.text = "Position GPS (Dahra Djoloff, Linguère, Louga)";
                            });
                            Navigator.pop(ctx);
                            _playAudioHint("Position GPS automatique enregistrée !");
                          },
                          icon: const Icon(Icons.my_location_rounded, color: Colors.white, size: 22),
                          label: const FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              "Ma position GPS automatique",
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF157A2E),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Barre de recherche rapide parmi les +180 villages
                      TextField(
                        onChanged: (val) {
                          setModalState(() {
                            recherche = val;
                          });
                        },
                        decoration: InputDecoration(
                          hintText: "Rechercher un village (ex: Barkédji, Ranérou, Pata...)",
                          hintStyle: TextStyle(fontSize: 13.5, color: Colors.grey.shade500),
                          prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFF157A2E)),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          filled: true,
                          fillColor: const Color(0xFFF5F8F5),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide(color: Colors.grey.shade300),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),

                      // ====================================================
                      // ÉTAPE 1 : GRILLE VISUELLE DES 14 RÉGIONS DU SÉNÉGAL
                      // ====================================================
                      if (regionSelectionnee == null && recherche.trim().isEmpty)
                        Expanded(
                          child: GridView.builder(
                            controller: scrollController,
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              mainAxisExtent: 96,
                              crossAxisSpacing: 10,
                              mainAxisSpacing: 10,
                            ),
                            itemCount: SenegalLocalites.regions.length,
                            itemBuilder: (context, index) {
                              final reg = SenegalLocalites.regions[index];
                              return Material(
                                color: const Color(0xFFF1F8E9),
                                borderRadius: BorderRadius.circular(16),
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(16),
                                  onTap: () {
                                    setModalState(() {
                                      regionSelectionnee = reg;
                                    });
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(color: const Color(0xFFA5D6A7), width: 1.4),
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(reg.emoji, style: const TextStyle(fontSize: 20)),
                                            InkWell(
                                              borderRadius: BorderRadius.circular(12),
                                              onTap: () => _playAudioHint(
                                                "Région de ${reg.nom} (${reg.zonePastorale}). Touchez la carte pour voir ses villages.",
                                              ),
                                              child: const Icon(
                                                Icons.volume_up_rounded,
                                                color: Color(0xFF157A2E),
                                                size: 20,
                                              ),
                                            ),
                                          ],
                                        ),
                                        FittedBox(
                                          fit: BoxFit.scaleDown,
                                          alignment: Alignment.centerLeft,
                                          child: Text(
                                            reg.nom,
                                            style: const TextStyle(
                                              fontSize: 15.5,
                                              fontWeight: FontWeight.w900,
                                              color: Color(0xFF123C1E),
                                            ),
                                          ),
                                        ),
                                        Text(
                                          "${reg.localites.length} villages ruraux",
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w700,
                                            color: Colors.green.shade800,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        )
                      // ====================================================
                      // ÉTAPE 2 : LISTE DES VILLAGES RURAUX + ÉCOUTE VOCALE
                      // ====================================================
                      else
                        Expanded(
                          child: ListView.separated(
                            controller: scrollController,
                            itemCount: resultatsRecherche.length,
                            separatorBuilder: (_, _) => const SizedBox(height: 8),
                            itemBuilder: (context, i) {
                              final loc = resultatsRecherche[i];
                              return ListTile(
                                tileColor: const Color(0xFFF1F8E9),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  side: const BorderSide(color: Color(0xFFC8E6C9)),
                                ),
                                leading: const CircleAvatar(
                                  backgroundColor: Color(0xFF157A2E),
                                  child: Icon(Icons.holiday_village_rounded, color: Colors.white, size: 20),
                                ),
                                title: Text(
                                  loc.village,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w900,
                                    color: Color(0xFF123C1E),
                                  ),
                                ),
                                subtitle: Text(
                                  "Dép. ${loc.departement} • Région de ${loc.region}",
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.grey.shade700,
                                  ),
                                ),
                                trailing: IconButton(
                                  icon: const Icon(Icons.volume_up_rounded, color: Color(0xFF157A2E), size: 24),
                                  tooltip: "Écouter le nom du village",
                                  onPressed: () => _playAudioHint(
                                    "Village de ${loc.village}, département de ${loc.departement}, région de ${loc.region}.",
                                  ),
                                ),
                                onTap: () {
                                  setState(() {
                                    _localisationController.text = loc.nomComplet;
                                    _latitude = loc.latitude;
                                    _longitude = loc.longitude;
                                  });
                                  Navigator.pop(ctx);
                                  _playAudioHint("Village ${loc.village} sélectionné !");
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
          },
        );
      },
    );
  }

  Future<void> _submit(FermeProvider fermeProvider, AuthProvider authProvider) async {
    final user = authProvider.currentUser;
    if (user == null) {
      _playAudioHint("Session expirée. Veuillez vous reconnecter.");
      return;
    }

    final nomText = _nomController.text.trim();
    if (nomText.isEmpty) {
      _playAudioHint("Veuillez entrer le nom de la ferme.");
      return;
    }

    final locText = _localisationController.text.trim();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    final newFerme = FermeModel(
      id: const Uuid().v4(),
      farmerId: user.id,
      name: nomText,
      description: locText.isNotEmpty ? locText : "Exploitation rurale",
      latitude: _latitude ?? 14.6928,
      longitude: _longitude ?? -16.4529,
      totalArea: _superficieHa.toDouble(),
      type: _selectedType,
      produitLait: _produitLait,
      isSynced: false,
      updatedAt: DateTime.now(),
    );

    final success = await fermeProvider.ajouterFerme(newFerme);

    if (success) {
      if (_fermePhotoPath != null) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('ferme_photo_${newFerme.id}', _fermePhotoPath!);
      }
      messenger.showSnackBar(
        const SnackBar(
          content: Text("Ferme enregistrée avec succès !"),
          backgroundColor: Color(0xFF176030),
        ),
      );
      navigator.pop();
    }
  }

  Widget _buildGreenCircleIcon(IconData icon) {
    return Container(
      width: 44,
      height: 44,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: Color(0xFF157A2E),
      ),
      child: Icon(icon, color: Colors.white, size: 24),
    );
  }

  Widget _buildRequiredTitle(String title, {bool required = true}) {
    return RichText(
      text: TextSpan(
        text: title,
        style: const TextStyle(
          fontSize: 16.5,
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
    final authProvider = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFF3F4EE),
      // ====================================================
      // BARRE SUPÉRIEURE VERTE (← | 🚜 | Ajouter une ferme | 🔊)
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
            const Icon(Icons.agriculture_rounded, color: Colors.white, size: 30),
            const SizedBox(width: 10),
            Container(width: 1.2, height: 26, color: Colors.white54),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                "Ajouter une ferme",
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
                audioKey: 'ajouter_ferme',
                fallbackText:
                    "Entrez le nom de votre ferme, choisissez le type d'élevage, indiquez votre village, ajustez la superficie avec moins ou plus, indiquez si vous trayez du lait, puis appuyez sur Enregistrer.",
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
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.asset(
                  'assets/images/ajouter_ferme_banner.jpg',
                  height: 118,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 10),

              // ====================================================
              // 2. CARTE : NOM DE LA FERME *
              // ====================================================
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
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
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    _buildGreenCircleIcon(Icons.home_rounded),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildRequiredTitle("Nom de la ferme"),
                          const SizedBox(height: 6),
                          SizedBox(
                            height: 40,
                            child: TextField(
                              controller: _nomController,
                              style: const TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF173D22),
                              ),
                              decoration: InputDecoration(
                                hintText: "Ex : Ferme de Ndiaye",
                                hintStyle: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey.shade500,
                                  fontWeight: FontWeight.w500,
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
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
              ),
              const SizedBox(height: 10),

              // ====================================================
              // 3. CARTE : TYPE D'ÉLEVAGE * (4 CARTES AVEC COCHE VERTE)
              // ====================================================
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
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
                        _buildRequiredTitle("Type d'élevage"),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: _typesElevage.map((item) {
                        final String val = item['value']!;
                        final bool isSelected = _selectedType == val;
                        return Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 2.5),
                            child: GestureDetector(
                              onTap: () {
                                setState(() {
                                  _selectedType = val;
                                  if (val == 'Volailles' || val == 'Avicoles') {
                                    _produitLait = false;
                                  }
                                });
                              },
                              child: Container(
                                height: 96,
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
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        crossAxisAlignment: CrossAxisAlignment.stretch,
                                        children: [
                                          Expanded(
                                            child: ClipRRect(
                                              borderRadius: BorderRadius.circular(9),
                                              child: Image.asset(
                                                item['image']!,
                                                fit: BoxFit.cover,
                                                errorBuilder: (_, _, _) => Center(
                                                  child: Text(
                                                    item['emoji']!,
                                                    style: const TextStyle(fontSize: 26),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          FittedBox(
                                            fit: BoxFit.scaleDown,
                                            child: Text(
                                              item['label']!,
                                              textAlign: TextAlign.center,
                                              style: TextStyle(
                                                fontSize: 11,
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
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),

              // ====================================================
              // 4. CARTE : LOCALISATION * (CHAMP + ICÔNE CARTE GPS)
              // ====================================================
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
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
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    _buildGreenCircleIcon(Icons.location_on_rounded),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildRequiredTitle("Localisation"),
                          const SizedBox(height: 6),
                          SizedBox(
                            height: 40,
                            child: TextField(
                              controller: _localisationController,
                              readOnly: true,
                              onTap: _showVillageSelector,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF173D22),
                              ),
                              decoration: InputDecoration(
                                hintText: "Village, Département, Région",
                                hintStyle: TextStyle(
                                  fontSize: 13.5,
                                  color: Colors.grey.shade500,
                                  fontWeight: FontWeight.w500,
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                                suffixIcon: IconButton(
                                  icon: const Icon(
                                    Icons.map_rounded,
                                    color: Color(0xFF157A2E),
                                    size: 22,
                                  ),
                                  tooltip: "Choisir un village",
                                  onPressed: _showVillageSelector,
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
              ),
              const SizedBox(height: 10),

              // ====================================================
              // 5. CARTE : SUPERFICIE DE LA FERME * (SANS OVERFLOW)
              // ====================================================
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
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
                child: Row(
                  children: [
                    _buildGreenCircleIcon(Icons.open_in_full_rounded),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildRequiredTitle("Superficie de la ferme"),
                    ),
                    const SizedBox(width: 6),
                    // Vignette champ
                    Container(
                      width: 40,
                      height: 34,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF90CAF9), Color(0xFF66BB6A)],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Center(
                        child: Text("🏞️", style: TextStyle(fontSize: 18)),
                      ),
                    ),
                    const SizedBox(width: 6),
                    // Compteur (- 5 +)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 3),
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
                            onTap: () {
                              if (_superficieHa > 1) {
                                setState(() {
                                  _superficieHa--;
                                });
                              }
                            },
                            child: Container(
                              width: 28,
                              height: 28,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: Color(0xFF157A2E),
                              ),
                              child: const Icon(Icons.remove, color: Colors.white, size: 17),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            child: Text(
                              "$_superficieHa",
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF123C1E),
                              ),
                            ),
                          ),
                          InkWell(
                            borderRadius: BorderRadius.circular(18),
                            onTap: () {
                              setState(() {
                                _superficieHa++;
                              });
                            },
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
                    const SizedBox(width: 4),
                    const Text(
                      "ha",
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF123C1E),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),

              // ====================================================
              // 5-BIS. CARTE : PRODUCTION DE LAIT (TRAITE)
              // ====================================================
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: _produitLait ? const Color(0xFF0288D1) : Colors.transparent,
                    width: 1.4,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _produitLait
                            ? const Color(0xFF0288D1)
                            : Colors.grey.shade400,
                      ),
                      child: const Icon(
                        Icons.water_drop_rounded,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Production de lait (Traite)",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF123C1E),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _produitLait
                                ? "Oui — Suivi quotidien des litres de lait activé"
                                : "Non — Activez si vous trayez du lait dans cette ferme",
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: _produitLait
                                  ? const Color(0xFF0277BD)
                                  : Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: _produitLait,
                      activeThumbColor: Colors.white,
                      activeTrackColor: const Color(0xFF0288D1),
                      onChanged: (val) {
                        setState(() {
                          _produitLait = val;
                        });
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),

              // ====================================================
              // 6. CARTE : PHOTO DE LA FERME + CONSEIL
              // ====================================================
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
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
                        _buildRequiredTitle("Photo de la ferme", required: false),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        // Zone Ajouter une photo
                        Expanded(
                          flex: 5,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: _choisirPhotoFerme,
                            child: Container(
                              height: 76,
                              decoration: BoxDecoration(
                                color: _photoAjoutee
                                    ? const Color(0xFFE7F6E8)
                                    : const Color(0xFFF5F6F5),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: _photoAjoutee
                                      ? const Color(0xFF157A2E)
                                      : Colors.grey.shade400,
                                  width: 1.3,
                                ),
                              ),
                              child: _fermePhotoPath != null && File(_fermePhotoPath!).existsSync()
                                  ? ClipRRect(
                                      borderRadius: BorderRadius.circular(13),
                                      child: Image.file(
                                        File(_fermePhotoPath!),
                                        fit: BoxFit.cover,
                                        width: double.infinity,
                                      ),
                                    )
                                  : Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          _photoAjoutee
                                              ? Icons.check_circle_rounded
                                              : Icons.camera_alt_rounded,
                                          color: _photoAjoutee
                                              ? const Color(0xFF157A2E)
                                              : Colors.blueGrey.shade400,
                                          size: 30,
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          _photoAjoutee ? "Photo ajoutée ✓" : "Ajouter une photo",
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                            color: _photoAjoutee
                                                ? const Color(0xFF157A2E)
                                                : Colors.blueGrey.shade600,
                                          ),
                                        ),
                                      ],
                                    ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Container(
                          width: 1.5,
                          height: 64,
                          color: const Color(0xFF157A2E).withValues(alpha: 0.4),
                        ),
                        const SizedBox(width: 10),
                        // Zone Conseil
                        Expanded(
                          flex: 6,
                          child: Container(
                            height: 76,
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE6F4E7),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Row(
                              children: [
                                Icon(
                                  Icons.tips_and_updates_outlined,
                                  color: Color(0xFF123C1E),
                                  size: 28,
                                ),
                                SizedBox(width: 8),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        "Conseil",
                                        style: TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w900,
                                          color: Color(0xFF123C1E),
                                        ),
                                      ),
                                      SizedBox(height: 2),
                                      Text(
                                        "Ajoutez une photo pour mieux identifier votre ferme.",
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w600,
                                          color: Color(0xFF173D22),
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
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // ====================================================
              // 7. BOUTONS DU BAS : (✖ Annuler)  &  (✓ Enregistrer)
              // ====================================================
              Row(
                children: [
                  // Bouton Annuler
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
                  // Bouton Enregistrer
                  Expanded(
                    child: SizedBox(
                      height: 54,
                      child: ElevatedButton(
                        onPressed: fermeProvider.isLoading
                            ? null
                            : () => _submit(fermeProvider, authProvider),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF157A2E),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          elevation: 3,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(28),
                          ),
                        ),
                        child: fermeProvider.isLoading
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
}
