import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/services/audio_guide_service.dart';
import '../../../data/datasources/local/dao/animal_dao.dart';
import '../../../data/datasources/local/dao/ferme_dao.dart';
import '../../../data/datasources/local/dao/naissance_dao.dart';
import '../../../data/datasources/local/dao/production_lait_dao.dart';
import '../../../data/datasources/local/dao/vaccination_dao.dart';
import '../../../data/datasources/remote/api_client.dart';
import '../../providers/auth_provider.dart';
import '../../providers/language_provider.dart';
import '../../providers/sync_provider.dart';
import '../../widgets/language_selector_button.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final FermeDao _fermeDao = FermeDao();
  final AnimalDao _animalDao = AnimalDao();
  final NaissanceDao _naissanceDao = NaissanceDao();
  final VaccinationDao _vaccinationDao = VaccinationDao();
  final ProductionLaitDao _laitDao = ProductionLaitDao();
  final ImagePicker _picker = ImagePicker();

  int _nbAnimaux = 0;
  int _nbNaissances = 0;
  int _nbVaccinations = 0;
  int _nbFermes = 0;
  double _totalLitresLait = 0.0;
  String? _userGenre; // 'homme' ou 'femme'
  String? _userPhotoPath;

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      await _chargerAvatarUtilisateur();
      await _chargerStatistiques();
    });
  }

  bool _estPrenomFeminin(String nom) {
    final n = nom.trim().toLowerCase();
    const prenomsFeminins = [
      'ndeye', 'ndèye', 'fatou', 'aminata', 'aissatou', 'aïssatou', 'mariama',
      'awa', 'khady', 'coumba', 'bineta', 'binta', 'astou', 'rokhy', 'rokhaya',
      'sokhna', 'maimouna', 'maïmouna', 'oumou', 'dieynaba', 'fama', 'adama',
      'ramatoulaye', 'rama', 'nabou', 'zeynab', 'yaye', 'amy', 'dior', 'kine',
      'kiné', 'mame', 'seyna', 'seynabou', 'penda', 'khadija', 'salimata',
    ];
    for (final p in prenomsFeminins) {
      if (n.contains(p)) return true;
    }
    return false;
  }

  Future<void> _chargerAvatarUtilisateur() async {
    if (!mounted) return;
    final user = context.read<AuthProvider>().currentUser;
    if (user == null) return;
    final prefs = await SharedPreferences.getInstance();
    final savedGenre = prefs.getString('user_genre_${user.id}');
    final savedPhoto = prefs.getString('user_photo_${user.id}');
    if (mounted) {
      setState(() {
        _userGenre = savedGenre ?? (_estPrenomFeminin(user.username) ? 'femme' : 'homme');
        _userPhotoPath = savedPhoto;
      });
    }
  }

  void _showAvatarPickerSheet(BuildContext context, String userId) {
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
              const Text(
                "Avatar / Photo de profil",
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF173D22),
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                "Choisissez l'avatar de l'éleveur ou une photo depuis le téléphone :",
                style: TextStyle(fontSize: 13, color: Colors.black54),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () async {
                        final prefs = await SharedPreferences.getInstance();
                        await prefs.setString('user_genre_$userId', 'homme');
                        await prefs.remove('user_photo_$userId');
                        if (mounted) {
                          setState(() {
                            _userGenre = 'homme';
                            _userPhotoPath = null;
                          });
                        }
                        if (ctx.mounted) Navigator.pop(ctx);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          color: (_userGenre == 'homme' && _userPhotoPath == null)
                              ? const Color(0xFFE3F3E4)
                              : const Color(0xFFF6F9F5),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: (_userGenre == 'homme' && _userPhotoPath == null)
                                ? const Color(0xFF1B7237)
                                : Colors.grey.shade300,
                            width: 2,
                          ),
                        ),
                        child: const Column(
                          children: [
                            Text("👨🏾‍🌾", style: TextStyle(fontSize: 42)),
                            SizedBox(height: 6),
                            Text(
                              "Éleveur (Homme)",
                              style: TextStyle(
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF173D22),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () async {
                        final prefs = await SharedPreferences.getInstance();
                        await prefs.setString('user_genre_$userId', 'femme');
                        await prefs.remove('user_photo_$userId');
                        if (mounted) {
                          setState(() {
                            _userGenre = 'femme';
                            _userPhotoPath = null;
                          });
                        }
                        if (ctx.mounted) Navigator.pop(ctx);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          color: (_userGenre == 'femme' && _userPhotoPath == null)
                              ? const Color(0xFFE3F3E4)
                              : const Color(0xFFF6F9F5),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: (_userGenre == 'femme' && _userPhotoPath == null)
                                ? const Color(0xFF1B7237)
                                : Colors.grey.shade300,
                            width: 2,
                          ),
                        ),
                        child: const Column(
                          children: [
                            Text("👩🏾‍🌾", style: TextStyle(fontSize: 42)),
                            SizedBox(height: 6),
                            Text(
                              "Éleveuse (Femme)",
                              style: TextStyle(
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF173D22),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () async {
                  Navigator.pop(ctx);
                  final XFile? image = await _picker.pickImage(
                    source: ImageSource.gallery,
                    maxWidth: 500,
                    maxHeight: 500,
                    imageQuality: 65,
                    requestFullMetadata: false,
                  );
                  if (image != null && mounted) {
                    final prefs = await SharedPreferences.getInstance();
                    await prefs.setString('user_photo_$userId', image.path);
                    setState(() {
                      _userPhotoPath = image.path;
                    });
                  }
                },
                icon: const Icon(Icons.photo_library_rounded, color: Color(0xFF1B7237)),
                label: const Text(
                  "Choisir une photo dans la galerie",
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF1B7237),
                  side: const BorderSide(color: Color(0xFF1B7237), width: 1.5),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _chargerStatistiques() async {
    if (!mounted) return;
    final user = context.read<AuthProvider>().currentUser;
    if (user == null) return;

    final fermes = await _fermeDao.recupererFermesParEleveur(user.id);
    int totalAnimaux = 0;
    int totalNaissances = 0;
    int totalVaccinations = 0;
    double totalLitres = 0.0;

    for (final f in fermes) {
      totalLitres += await _laitDao.totalLitresParFerme(f.id);
      final animaux = await _animalDao.recupererAnimauxParFerme(f.id);
      final naissances = await _naissanceDao.recupererNaissancesParFerme(f.id);
      totalAnimaux += animaux.length;
      for (final n in naissances) {
        totalNaissances += n.nombreEnfants;
      }
      for (final a in animaux) {
        final vaccinations = await _vaccinationDao.recupererVaccinationsParAnimal(a.id);
        totalVaccinations += vaccinations.length;
      }
    }

    if (mounted) {
      setState(() {
        _nbFermes = fermes.length;
        _nbAnimaux = totalAnimaux;
        _nbNaissances = totalNaissances;
        _nbVaccinations = totalVaccinations;
        _totalLitresLait = totalLitres;
      });
    }
  }

  Future<void> _naviguerEtRafraichir(String route) async {
    await Navigator.pushNamed(context, route);
    await _chargerStatistiques();
  }

  Future<void> _showServerConfigDialog(BuildContext context) async {
    final currentUrl = await ApiClient.getBaseUrl();
    final ctrl = TextEditingController(text: currentUrl);
    if (!context.mounted) return;

    await showDialog(
      context: context,
      builder: (dialogCtx) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Row(
            children: [
              Icon(Icons.dns_rounded, color: Color(0xFF176030)),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  "Serveur de Synchronisation",
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                "Adresse URL du Backend FastAPI :",
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: ctrl,
                decoration: InputDecoration(
                  hintText: "http://192.168.1.35:8000",
                  filled: true,
                  fillColor: const Color(0xFFF3F7F3),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                "Raccourcis rapides :",
                style: TextStyle(fontSize: 12, color: Colors.black54, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  ActionChip(
                    label: const Text("Wi-Fi PC (192.168.1.35)", style: TextStyle(fontSize: 11.5)),
                    onPressed: () => ctrl.text = "http://192.168.1.35:8000",
                  ),
                  ActionChip(
                    label: const Text("USB adb reverse (127.0.0.1)", style: TextStyle(fontSize: 11.5)),
                    onPressed: () => ctrl.text = "http://127.0.0.1:8000",
                  ),
                  ActionChip(
                    label: const Text("Émulateur (10.0.2.2)", style: TextStyle(fontSize: 11.5)),
                    onPressed: () => ctrl.text = "http://10.0.2.2:8000",
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogCtx),
              child: const Text("Annuler", style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF176030),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () async {
                final messenger = ScaffoldMessenger.of(context);
                await ApiClient.saveBaseUrl(ctrl.text);
                if (dialogCtx.mounted) Navigator.pop(dialogCtx);
                messenger.showSnackBar(
                  SnackBar(
                    content: Text("Serveur configuré sur : ${ctrl.text.trim()}"),
                    backgroundColor: const Color(0xFF176030),
                  ),
                );
              },
              child: const Text("Enregistrer", style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  void _playAudioInstructions(BuildContext context) {
    AudioGuideService.play(
      context,
      audioKey: 'accueil',
      fallbackText:
          "Bienvenue ! Touchez Mes fermes pour vos exploitations, Mon cheptel pour vos animaux, Naissances pour déclarer un petit, Vaccinations pour le carnet de santé, ou Production de lait pour la traite.",
    );
  }

  String _formatPhoneSenegal(String rawPhone) {
    final clean = rawPhone.trim();
    if (clean.isEmpty) return "+221 77 123 45 67";
    if (clean.startsWith('+221')) return clean;
    if (clean.length == 9) {
      return "+221 ${clean.substring(0, 2)} ${clean.substring(2, 5)} ${clean.substring(5, 7)} ${clean.substring(7, 9)}";
    }
    return "+221 $clean";
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final user = authProvider.currentUser;

    final String userName = user?.username ?? "ndeye";
    final String userRole = (user?.role ?? "ÉLEVEUR").toUpperCase();
    final String userPhone = _formatPhoneSenegal(user?.telephone ?? "");

    return Scaffold(
      backgroundColor: const Color(0xFFF6F6F0),
      // ====================================================
      // 1. BARRE SUPÉRIEURE VERTE AVEC LOGO, SÉPARATEUR & SORTIE
      // ====================================================
      appBar: AppBar(
        backgroundColor: const Color(0xFF176030),
        toolbarHeight: 68,
        elevation: 2,
        automaticallyImplyLeading: false,
        title: Row(
          children: [
            const Icon(Icons.agriculture_rounded, color: Colors.white, size: 32),
            const SizedBox(width: 8),
            Container(
              width: 1.5,
              height: 26,
              color: Colors.white54,
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  "Suivi de l'élevage",
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 21,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
        actions: [
          const Center(
            child: LanguageSelectorButton(darkStyle: true),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 6.0),
            child: IconButton(
              icon: const Icon(Icons.logout_rounded, color: Colors.white, size: 26),
              tooltip: "Se déconnecter",
              onPressed: () {
                AudioGuideService.stop();
                authProvider.logout();
                Navigator.pushReplacementNamed(context, '/');
              },
            ),
          ),
        ],
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ====================================================
              // 2. CARTE DE PROFIL UTILISATEUR
              // ====================================================
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: const Color(0xFFEDF4EC),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: const Color(0xFFD5E5D4), width: 1.5),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    // Avatar illustré rond (cliquable pour choisir Homme 👨🏾‍🌾 / Femme 👩🏾‍🌾 / Photo)
                    GestureDetector(
                      onTap: () {
                        if (user != null) {
                          _showAvatarPickerSheet(context, user.id);
                        }
                      },
                      child: Stack(
                        children: [
                          Container(
                            width: 78,
                            height: 78,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: const Color(0xFFC5E3C4),
                              border: Border.all(color: Colors.white, width: 2.5),
                            ),
                            child: ClipOval(
                              child: (_userPhotoPath != null &&
                                      File(_userPhotoPath!).existsSync())
                                  ? Image.file(
                                      File(_userPhotoPath!),
                                      width: 78,
                                      height: 78,
                                      fit: BoxFit.cover,
                                    )
                                  : Center(
                                      child: Text(
                                        (_userGenre == 'femme') ? "👩🏾‍🌾" : "👨🏾‍🌾",
                                        style: const TextStyle(fontSize: 44),
                                      ),
                                    ),
                            ),
                          ),
                          Positioned(
                            right: 0,
                            bottom: 0,
                            child: Container(
                              width: 24,
                              height: 24,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: const Color(0xFF1B7237),
                                border: Border.all(color: Colors.white, width: 1.5),
                              ),
                              child: const Icon(
                                Icons.edit_rounded,
                                color: Colors.white,
                                size: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),

                    // Informations Nom, Rôle, Téléphone
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            userName,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF173D22),
                            ),
                          ),
                          const SizedBox(height: 6),

                          // Badge vert ÉLEVEUR
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1B7237),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.person, color: Colors.white, size: 15),
                                const SizedBox(width: 6),
                                Text(
                                  userRole,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.white,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),

                          // Numéro de téléphone avec icône
                          Row(
                            children: [
                              const Icon(Icons.phone_in_talk_rounded, color: Color(0xFF1B7237), size: 18),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  userPhone,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF173D22),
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
              ),
              const SizedBox(height: 18),

              // ====================================================
              // 3. TITRE : "🍃 Que voulez-vous faire ?"
              // ====================================================
              const Row(
                children: [
                  Icon(Icons.eco_rounded, color: Color(0xFF388E3C), size: 28),
                  SizedBox(width: 8),
                  Text(
                    "Que voulez-vous faire ?",
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF173D22),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // ====================================================
              // 4. GRILLE 2x2 DES MODULES ILLUSTRÉS
              // ====================================================
              Row(
                children: [
                  // Carte 1 : Mes fermes
                  Expanded(
                    child: _buildVisualActionCard(
                      context,
                      title: "Mes fermes",
                      emojis: "🏡🌳☀️",
                      imageAsset: 'assets/images/mes_fermes.jpg',
                      bannerColor: const Color(0xFF1B7844),
                      buttonIcon: Icons.home_rounded,
                      skyTop: const Color(0xFFB3E5FC),
                      grassBottom: const Color(0xFF81C784),
                      onTap: () => _naviguerEtRafraichir('/fermes'),
                    ),
                  ),
                  const SizedBox(width: 14),
                  // Carte 2 : Mon cheptel
                  Expanded(
                    child: _buildVisualActionCard(
                      context,
                      title: "Mon cheptel",
                      emojis: "🐄🐑🐐",
                      imageAsset: 'assets/images/mon_cheptel.jpg',
                      bannerColor: const Color(0xFF3E9C43),
                      buttonIcon: Icons.pets_rounded,
                      skyTop: const Color(0xFFB3E5FC),
                      grassBottom: const Color(0xFF9CCC65),
                      onTap: () => _naviguerEtRafraichir('/animaux'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  // Carte 3 : Naissances
                  Expanded(
                    child: _buildVisualActionCard(
                      context,
                      title: "Naissances",
                      emojis: "🐑🐏🌿",
                      imageAsset: 'assets/images/naissances.jpg',
                      bannerColor: const Color(0xFFF39C12),
                      buttonIcon: Icons.child_friendly_rounded,
                      skyTop: const Color(0xFFB3E5FC),
                      grassBottom: const Color(0xFF81C784),
                      onTap: () => _naviguerEtRafraichir('/naissances'),
                    ),
                  ),
                  const SizedBox(width: 14),
                  // Carte 4 : Vaccinations
                  Expanded(
                    child: _buildVisualActionCard(
                      context,
                      title: "Vaccinations",
                      emojis: "🐄💉🛡️",
                      imageAsset: 'assets/images/vaccinations.png',
                      bannerColor: const Color(0xFF00838F),
                      buttonIcon: Icons.add_box_rounded,
                      skyTop: const Color(0xFFB3E5FC),
                      grassBottom: const Color(0xFF81C784),
                      onTap: () => _naviguerEtRafraichir('/vaccinations'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              // Carte 5 : Production de lait (même format et proportions exactes que les 4 autres cartes)
              Center(
                child: FractionallySizedBox(
                  widthFactor: 0.50,
                  child: _buildVisualActionCard(
                    context,
                    title: _totalLitresLait > 0
                        ? "Lait (${_totalLitresLait == _totalLitresLait.roundToDouble() ? _totalLitresLait.toInt() : _totalLitresLait.toStringAsFixed(1)} L)"
                        : "Production de lait",
                    emojis: "🥛🐄💧",
                    imageAsset: 'assets/images/production_lait.jpg',
                    bannerColor: const Color(0xFF0277BD),
                    buttonIcon: Icons.water_drop_rounded,
                    skyTop: const Color(0xFFB3E5FC),
                    grassBottom: const Color(0xFF81C784),
                    onTap: () => _naviguerEtRafraichir('/lait'),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // ====================================================
              // 4-BIS. COMPTEURS RÉCAPITULATIFS DE L'ÉLEVEUR
              // ====================================================
              Row(
                children: [
                  Expanded(
                    child: _buildStatMiniCard(
                      count: _nbAnimaux,
                      label: "Animaux",
                      mainIcon: Icons.pets_rounded,
                      badgeIcon: Icons.trending_up_rounded,
                      onTap: () => _naviguerEtRafraichir('/animaux'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildStatMiniCard(
                      count: _nbNaissances,
                      label: "Naissances",
                      mainIcon: Icons.child_friendly_rounded,
                      badgeIcon: Icons.calendar_month_rounded,
                      onTap: () => _naviguerEtRafraichir('/naissances'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildStatMiniCard(
                      count: _nbVaccinations,
                      label: "Vaccinations",
                      mainIcon: Icons.vaccines_rounded,
                      badgeIcon: Icons.verified_user_rounded,
                      onTap: () => _naviguerEtRafraichir('/vaccinations'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildStatMiniCard(
                      count: _nbFermes,
                      label: "Ferme(s)",
                      mainIcon: Icons.warehouse_rounded,
                      badgeIcon: Icons.park_rounded,
                      onTap: () => _naviguerEtRafraichir('/fermes'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // ====================================================
              // 5. BOUTON DE SYNCHRONISATION
              // ====================================================
              Consumer<SyncProvider>(
                builder: (context, sync, _) {
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: sync.enCours
                          ? const Color(0xFFE8F5E9)
                          : sync.dernierResultat == null
                              ? const Color(0xFFF1F8E9)
                              : sync.dernierResultat!.estSucces
                                  ? const Color(0xFFE8F5E9)
                                  : const Color(0xFFFFF3E0),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: sync.dernierResultat?.estSucces == false
                            ? const Color(0xFFFFB74D)
                            : const Color(0xFFA5D6A7),
                        width: 1.5,
                      ),
                    ),
                    child: Row(
                      children: [
                        // Icône animée pendant la sync
                        sync.enCours
                            ? const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: Color(0xFF2E7D32),
                                ),
                              )
                            : Icon(
                                sync.dernierResultat?.estSucces == false
                                    ? Icons.wifi_off_rounded
                                    : Icons.cloud_done_rounded,
                                color: sync.dernierResultat?.estSucces == false
                                    ? const Color(0xFFF57C00)
                                    : const Color(0xFF2E7D32),
                                size: 24,
                              ),
                        const SizedBox(width: 10),
                        // Message de statut
                        Expanded(
                          child: Text(
                            sync.messageStatut,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: sync.dernierResultat?.estSucces == false
                                  ? const Color(0xFFF57C00)
                                  : const Color(0xFF2E7D32),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        // Bouton Réglage IP Serveur
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          tooltip: "Configurer l'IP du serveur",
                          onPressed: () => _showServerConfigDialog(context),
                          icon: const Icon(
                            Icons.settings_ethernet_rounded,
                            color: Color(0xFF2E7D32),
                            size: 20,
                          ),
                        ),
                        // Bouton Synchroniser
                        ElevatedButton.icon(
                          onPressed: sync.enCours
                              ? null
                              : () async {
                                  final result = await sync.synchroniser(currentUser: user);
                                  await _chargerStatistiques();
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        backgroundColor: result.estSucces
                                            ? const Color(0xFF2E7D32)
                                            : const Color(0xFFF57C00),
                                        behavior: SnackBarBehavior.floating,
                                        shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(16)),
                                        content: Text(
                                          result.estSucces
                                              ? '✓ Sync réussie : ${result.envoyes} envoyés, ${result.recus} reçus'
                                              : '⚠ ${result.erreur}',
                                          style: const TextStyle(fontWeight: FontWeight.bold),
                                        ),
                                        duration: const Duration(seconds: 4),
                                      ),
                                    );
                                  }
                                },
                          icon: const Icon(Icons.sync_rounded, size: 18),
                          label: const Text(
                            'Sync',
                            style: TextStyle(fontWeight: FontWeight.w900),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF2E7D32),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),

              // ====================================================
              // 6. GROS BOUTON VERT "ÉCOUTER LES CONSIGNES"
              // ====================================================
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12.0),
                child: SizedBox(
                  height: 58,
                  child: ElevatedButton(
                    onPressed: () => _playAudioInstructions(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF218838),
                      foregroundColor: Colors.white,
                      elevation: 3,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(32),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Color(0xFF155D27),
                          ),
                          child: const Icon(Icons.volume_up_rounded, color: Colors.white, size: 24),
                        ),
                        const SizedBox(width: 12),
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              "Écouter les consignes (${context.watch<LanguageProvider>().currentLangue.label})",
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // ====================================================
              // 6. BOUTON BORDURE ROUGE "SE DÉCONNECTER"
              // ====================================================
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12.0),
                child: SizedBox(
                  height: 52,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      authProvider.logout();
                      Navigator.pushReplacementNamed(context, '/');
                    },
                    icon: const Icon(Icons.logout_rounded, color: Color(0xFFC0392B), size: 22),
                    label: const Text(
                      "Se déconnecter",
                      style: TextStyle(
                        color: Color(0xFFC0392B),
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: const Color(0xFFFDF8F6),
                      side: const BorderSide(color: Color(0xFFC0392B), width: 1.5),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(28),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatMiniCard({
    required int count,
    required String label,
    required IconData mainIcon,
    required IconData badgeIcon,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      elevation: 1.5,
      shadowColor: Colors.black.withValues(alpha: 0.08),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE3ECE2), width: 1.2),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    mainIcon,
                    color: const Color(0xFF1E8238),
                    size: 26,
                  ),
                  const SizedBox(width: 4),
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        "$count",
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF102A1E),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        label,
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF3E5448),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 2),
                  Icon(
                    badgeIcon,
                    color: const Color(0xFF2E8B47),
                    size: 14,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVisualActionCard(
    BuildContext context, {
    required String title,
    required String emojis,
    String? imageAsset,
    required Color bannerColor,
    required IconData buttonIcon,
    required Color skyTop,
    required Color grassBottom,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(22),
      elevation: 2,
      shadowColor: Colors.black.withValues(alpha: 0.08),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Partie haute illustrée (image dédiée ou ciel + pâturage + emojis)
              if (imageAsset != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.asset(
                    imageAsset,
                    height: 104,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                )
              else
                Container(
                  height: 104,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        skyTop,
                        const Color(0xFFE1F5FE),
                        grassBottom,
                        const Color(0xFF4CAF50),
                      ],
                      stops: const [0.0, 0.48, 0.65, 1.0],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Center(
                    child: FittedBox(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: Text(
                          emojis,
                          style: const TextStyle(fontSize: 44),
                        ),
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 8),

              // Bandeau d'action coloré en bas de la carte
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                decoration: BoxDecoration(
                  color: bannerColor,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    // Icône ronde blanche à gauche
                    CircleAvatar(
                      radius: 14,
                      backgroundColor: Colors.white,
                      child: Icon(buttonIcon, color: bannerColor, size: 18),
                    ),
                    const SizedBox(width: 6),
                    // Titre au centre
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14.5,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    // Petite flèche ronde blanche à droite (>)
                    CircleAvatar(
                      radius: 10,
                      backgroundColor: Colors.white,
                      child: Icon(Icons.chevron_right_rounded, color: bannerColor, size: 16),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
