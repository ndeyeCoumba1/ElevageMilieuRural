import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/services/audio_guide_service.dart';
import '../../../data/models/ferme/ferme_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/ferme_provider.dart';

class FermeListScreen extends StatefulWidget {
  const FermeListScreen({super.key});

  @override
  State<FermeListScreen> createState() => _FermeListScreenState();
}

class _FermeListScreenState extends State<FermeListScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(_rafraichir);
  }

  Future<void> _rafraichir() async {
    if (!mounted) return;
    final userId = context.read<AuthProvider>().currentUser?.id;
    if (userId != null) {
      await context.read<FermeProvider>().chargerFermes(userId);
    }
  }

  String _getImageForType(String type) {
    final t = type.toLowerCase();
    if (t.contains('bovin') && !t.contains('caprin') && !t.contains('mixte')) {
      return 'assets/images/type_bovins.jpg';
    }
    if (t.contains('caprin') || t.contains('chèvre')) {
      return 'assets/images/type_caprins.jpg';
    }
    if (t.contains('ovin') || t.contains('mouton')) {
      return 'assets/images/type_ovins.jpg';
    }
    if (t.contains('avicole') || t.contains('volaille')) {
      return 'assets/images/type_avicoles.jpg';
    }
    if (t.contains('mixte')) {
      return 'assets/images/type_mixte.jpg';
    }
    return 'assets/images/type_bovins.jpg';
  }

  String _cleanLocalisation(String? desc) {
    if (desc == null || desc.trim().isEmpty) {
      return 'Zone rurale, Sénégal';
    }
    return desc.replaceFirst(RegExp(r'^Village\s*:\s*', caseSensitive: false), '');
  }

  @override
  Widget build(BuildContext context) {
    final fermeProvider = context.watch<FermeProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFF6F7F4),
      body: Stack(
        children: [
          // ====================================================
          // 1. DÉCOR COLLINES VERTES EN BAS DE L'ÉCRAN
          // ====================================================
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: IgnorePointer(
              child: SizedBox(
                height: 110,
                child: CustomPaint(
                  painter: _BottomHillsPainter(),
                  child: Align(
                    alignment: Alignment.bottomLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(left: 22, bottom: 48),
                      child: Transform.rotate(
                        angle: -0.15,
                        child: const Icon(
                          Icons.spa_rounded,
                          color: Color(0xFF43A047),
                          size: 38,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),

          // ====================================================
          // 2. CONTENU PRINCIPAL (EN-TÊTE COURBÉ + LISTE)
          // ====================================================
          Column(
            children: [
              _buildCurvedHeader(context),
              Expanded(
                child: fermeProvider.isLoading
                    ? const Center(
                        child: CircularProgressIndicator(color: Color(0xFF19742E)),
                      )
                    : RefreshIndicator(
                        color: const Color(0xFF19742E),
                        onRefresh: _rafraichir,
                        child: ListView(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 120),
                          children: [
                            // Cartes des fermes enregistrées
                            ...fermeProvider.fermes.map(
                              (ferme) => _buildFermeCard(context, ferme),
                            ),

                            const SizedBox(height: 18),

                            // Illustration centrale pastorale ("Aucune autre ferme")
                            _buildIllustrationSection(
                              hasFarms: fermeProvider.fermes.isNotEmpty,
                            ),
                          ],
                        ),
                      ),
              ),
            ],
          ),

          // ====================================================
          // 3. GROS BOUTON PILULE "+ Nouvelle Ferme" EN BAS À DROITE
          // ====================================================
          Positioned(
            right: 18,
            bottom: 26,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(34),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF145A23).withValues(alpha: 0.35),
                    blurRadius: 12,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: ElevatedButton.icon(
                onPressed: () async {
                  await Navigator.pushNamed(context, '/ajouter-ferme');
                  await _rafraichir();
                },
                icon: const Icon(Icons.add_rounded, color: Colors.white, size: 28),
                label: const Text(
                  "Nouvelle Ferme",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17.5,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1C7C31),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(34),
                  ),
                  elevation: 0,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ====================================================
  // EN-TÊTE VERT COURBÉ AVEC SILHOUETTE DE FERME
  // ====================================================
  Widget _buildCurvedHeader(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;
    return SizedBox(
      height: topPadding + 102,
      child: Stack(
        children: [
          // Fond courbé avec collines et grange
          Positioned.fill(
            child: CustomPaint(
              painter: _HeaderWavePainter(),
            ),
          ),
          // Petite silhouette de grange et arbres à droite sur la colline
          Positioned(
            right: 20,
            bottom: 10,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Icon(
                  Icons.park_rounded,
                  color: const Color(0xFF1B6E2B).withValues(alpha: 0.75),
                  size: 22,
                ),
                const SizedBox(width: 2),
                Icon(
                  Icons.warehouse_rounded,
                  color: const Color(0xFF1B6E2B).withValues(alpha: 0.85),
                  size: 30,
                ),
                const SizedBox(width: 2),
                Icon(
                  Icons.park_rounded,
                  color: const Color(0xFF1B6E2B).withValues(alpha: 0.75),
                  size: 24,
                ),
              ],
            ),
          ),
          // Barre de boutons (← | Grange + Mes Fermes | ↻)
          Padding(
            padding: EdgeInsets.only(
              top: topPadding + 10,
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
                const SizedBox(width: 16),
                // Icône grange blanche
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.warehouse_outlined,
                    color: Colors.white,
                    size: 30,
                  ),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      "Mes Fermes",
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ),
                ),
                // Bouton audio consignes (Mes fermes)
                InkWell(
                  borderRadius: BorderRadius.circular(24),
                  onTap: () => AudioGuideService.play(
                    context,
                    audioKey: 'mes_fermes',
                    fallbackText:
                        "Ici vous voyez la liste de vos fermes. Touchez une ferme pour voir ses animaux ou appuyez sur Nouvelle Ferme en bas.",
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
                  onTap: _rafraichir,
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.black.withValues(alpha: 0.18),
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
  // CARTE D'UNE FERME (STYLE MAQUETTE)
  // ====================================================
  Widget _buildFermeCard(BuildContext context, FermeModel ferme) {
    final bool isSynced = ferme.isSynced;
    final String imagePath = _getImageForType(ferme.type);
    final String localisation = _cleanLocalisation(ferme.description);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: const Border(
          bottom: BorderSide(color: Color(0xFF217F37), width: 3.5),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: () => Navigator.pushNamed(context, '/animaux'),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Vignette photo à gauche + badge grange vert en bas à gauche
                SizedBox(
                  width: 86,
                  height: 88,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Image.asset(
                            imagePath,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => Container(
                              color: const Color(0xFFDCEFD8),
                              child: const Center(
                                child: Text("🐄🌿", style: TextStyle(fontSize: 30)),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        left: 4,
                        bottom: 4,
                        child: Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: const Color(0xFF228B3B),
                            border: Border.all(color: Colors.white, width: 1.5),
                          ),
                          child: const Icon(
                            Icons.warehouse_outlined,
                            color: Colors.white,
                            size: 16,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),

                // Informations à droite
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Ligne 1 : Nom de la ferme + Badge Hors-ligne / Synchronisé
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              ferme.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF144521),
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: isSynced
                                  ? const Color(0xFFE6F6EC)
                                  : const Color(0xFFFDEBD2),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: isSynced
                                    ? const Color(0xFF81C784)
                                    : const Color(0xFFF5CBA7),
                                width: 1,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  isSynced
                                      ? Icons.cloud_done_rounded
                                      : Icons.cloud_upload_rounded,
                                  size: 14,
                                  color: isSynced
                                      ? const Color(0xFF1E7E34)
                                      : const Color(0xFFD97706),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  isSynced ? "Synchronisé" : "Hors-ligne",
                                  style: TextStyle(
                                    fontSize: 11.5,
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

                      // Ligne 2 : Pilule Type d'élevage | Superficie ha + Flèche >
                      Row(
                        children: [
                          Flexible(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE3F3E6),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.pets_rounded,
                                    size: 14,
                                    color: Color(0xFF17692B),
                                  ),
                                  const SizedBox(width: 5),
                                  Flexible(
                                    child: Text(
                                      "Élevage ${ferme.type}",
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                        color: Color(0xFF17692B),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            width: 1,
                            height: 16,
                            color: Colors.grey.shade300,
                          ),
                          const SizedBox(width: 8),
                          const Icon(
                            Icons.timelapse_rounded,
                            size: 16,
                            color: Color(0xFF17692B),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            "${ferme.totalArea ?? 0} ha",
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF2C3E2F),
                            ),
                          ),
                          const Spacer(),
                          Icon(
                            Icons.chevron_right_rounded,
                            color: Colors.grey.shade500,
                            size: 24,
                          ),
                        ],
                      ),
                      const SizedBox(height: 7),

                      // Ligne 3 : Pin GPS vert + Village, Département, Région
                      Row(
                        children: [
                          const Icon(
                            Icons.location_on_rounded,
                            size: 16,
                            color: Color(0xFF1B7A31),
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              localisation,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF3B4B3F),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),

                      // Ligne 4 : Option / Badge Traite du Lait (sans débordement)
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (ferme.produitLait) ...[
                            InkWell(
                              borderRadius: BorderRadius.circular(14),
                              onTap: () => Navigator.pushNamed(context, '/lait'),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE1F5FE),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: const Color(0xFF81D4FA)),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.water_drop_rounded,
                                      size: 14,
                                      color: Color(0xFF0277BD),
                                    ),
                                    SizedBox(width: 4),
                                    Text(
                                      "Lait • Suivi",
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w900,
                                        color: Color(0xFF01579B),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            InkWell(
                              borderRadius: BorderRadius.circular(12),
                              onTap: () async {
                                await context
                                    .read<FermeProvider>()
                                    .mettreAJourProduitLait(ferme.id, ferme.farmerId, false);
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade100,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  "Désactiver",
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.grey.shade700,
                                  ),
                                ),
                              ),
                            ),
                          ] else
                            InkWell(
                              borderRadius: BorderRadius.circular(14),
                              onTap: () async {
                                await context
                                    .read<FermeProvider>()
                                    .mettreAJourProduitLait(ferme.id, ferme.farmerId, true);
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF3F5F3),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: Colors.grey.shade300),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.add_circle_outline_rounded,
                                      size: 14,
                                      color: Colors.blueGrey.shade600,
                                    ),
                                    const SizedBox(width: 5),
                                    Text(
                                      "Activer traite de lait",
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w800,
                                        color: Colors.blueGrey.shade700,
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
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ====================================================
  // ILLUSTRATION PASTORALE CENTRALE ("Aucune autre ferme")
  // ====================================================
  Widget _buildIllustrationSection({required bool hasFarms}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Column(
        children: [
          // Médaillon illustré (grange + animaux de la ferme)
          Container(
            width: 250,
            height: 185,
            decoration: BoxDecoration(
              gradient: const RadialGradient(
                colors: [
                  Color(0xFFE3F4DE),
                  Color(0xFFF0F8EC),
                  Color(0x00F6F7F4),
                ],
                radius: 0.75,
              ),
              borderRadius: BorderRadius.circular(120),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Image bannière de ferme recadrée sur la grange et les animaux
                ClipRRect(
                  borderRadius: BorderRadius.circular(28),
                  child: Image.asset(
                    'assets/images/ajouter_ferme_banner.jpg',
                    width: 235,
                    height: 145,
                    fit: BoxFit.cover,
                    alignment: Alignment.centerLeft,
                    errorBuilder: (_, _, _) => const Center(
                      child: Text(
                        "🏡🐄🐑🐓🐐",
                        style: TextStyle(fontSize: 44),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            hasFarms ? "Aucune autre ferme" : "Aucune ferme enregistrée",
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w900,
              color: Color(0xFF144521),
            ),
          ),
          const SizedBox(height: 8),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 18),
            child: Text(
              "Commencez par ajouter votre première ferme pour gérer votre élevage.",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: Color(0xFF5A655D),
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ====================================================
// PAINTER : EN-TÊTE VERT COURBÉ AVEC COLLINES DOUCES
// ====================================================
class _HeaderWavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    // Dégradé vert principal
    final bgPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF146326), Color(0xFF288437), Color(0xFF3E9E47)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(rect);

    final mainPath = Path()
      ..lineTo(0, size.height - 22)
      ..quadraticBezierTo(
        size.width * 0.28,
        size.height + 6,
        size.width * 0.58,
        size.height - 14,
      )
      ..quadraticBezierTo(
        size.width * 0.82,
        size.height - 28,
        size.width,
        size.height - 10,
      )
      ..lineTo(size.width, 0)
      ..close();

    canvas.drawPath(mainPath, bgPaint);

    // Colline vert clair à droite
    final hillPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF9CD468), Color(0xFF68B647)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(rect);

    final hillPath = Path()
      ..moveTo(size.width * 0.42, size.height - 8)
      ..quadraticBezierTo(
        size.width * 0.72,
        size.height - 42,
        size.width,
        size.height - 18,
      )
      ..lineTo(size.width, size.height - 6)
      ..quadraticBezierTo(
        size.width * 0.75,
        size.height + 2,
        size.width * 0.42,
        size.height - 8,
      )
      ..close();

    canvas.drawPath(hillPath, hillPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ====================================================
// PAINTER : COLLINES VERTES EN BAS DE L'ÉCRAN
// ====================================================
class _BottomHillsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Colline arrière vert tendre
    final lightHillPaint = Paint()..color = const Color(0xFFA6D96A);
    final lightPath = Path()
      ..moveTo(0, size.height * 0.55)
      ..quadraticBezierTo(
        size.width * 0.25,
        size.height * 0.35,
        size.width * 0.55,
        size.height * 0.65,
      )
      ..quadraticBezierTo(
        size.width * 0.80,
        size.height * 0.85,
        size.width,
        size.height * 0.60,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(lightPath, lightHillPaint);

    // Colline avant vert profond
    final darkHillPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF1E7E34), Color(0xFF125B22)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Offset.zero & size);

    final darkPath = Path()
      ..moveTo(0, size.height * 0.74)
      ..quadraticBezierTo(
        size.width * 0.28,
        size.height * 0.56,
        size.width * 0.62,
        size.height * 0.80,
      )
      ..quadraticBezierTo(
        size.width * 0.84,
        size.height * 0.94,
        size.width,
        size.height * 0.75,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(darkPath, darkHillPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
