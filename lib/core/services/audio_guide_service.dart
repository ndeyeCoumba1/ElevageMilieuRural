import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../presentation/providers/language_provider.dart';

/// Service centralisé de guidage vocal hors-ligne (Wolof, Pulaar, Sérère).
/// Affiche un bandeau compact en HAUT de l'écran pendant la lecture
/// pour ne jamais masquer les boutons du bas (S'inscrire, Enregistrer, etc.).
class AudioGuideService {
  static final AudioPlayer _player = AudioPlayer();
  static OverlayEntry? _overlayEntry;
  static StreamSubscription<void>? _completeSub;

  static void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  static Future<void> stop() async {
    _removeOverlay();
    await _completeSub?.cancel();
    _completeSub = null;
    try {
      await _player.stop();
    } catch (_) {}
  }

  static Future<String?> _trouverCheminAsset(String langCode, String audioKey) async {
    const extensions = ['wav', 'mp3', 'm4a'];
    for (final ext in extensions) {
      final relative = 'audio/$langCode/$audioKey.$ext';
      final fullPath = 'assets/$relative';
      try {
        await rootBundle.load(fullPath);
        return relative;
      } catch (_) {}
    }
    return null;
  }

  static void _showTopPlayingBanner(BuildContext context, String langueLabel) {
    _removeOverlay();
    final overlay = Overlay.maybeOf(context);
    if (overlay == null) return;

    final topPadding = MediaQuery.of(context).padding.top;

    _overlayEntry = OverlayEntry(
      builder: (_) => Positioned(
        top: topPadding + 8,
        left: 14,
        right: 14,
        child: Material(
          color: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFF15732B),
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.22),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                const Icon(Icons.volume_up_rounded, color: Colors.white, size: 24),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    "Lecture des consignes ($langueLabel)...",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => stop(),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                    decoration: BoxDecoration(
                      color: const Color(0xFFC62828),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.stop_rounded, color: Colors.white, size: 16),
                        SizedBox(width: 4),
                        Text(
                          "STOP",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    overlay.insert(_overlayEntry!);
  }

  /// Joue l'audio dans la langue sélectionnée (Wolof / Pulaar / Sérère).
  static Future<void> play(
    BuildContext context, {
    required String audioKey,
    required String fallbackText,
  }) async {
    final langProvider = context.read<LanguageProvider>();
    final langue = langProvider.currentLangue;
    final messenger = ScaffoldMessenger.of(context);

    final assetRelativePath = await _trouverCheminAsset(langue.code, audioKey);

    if (assetRelativePath != null) {
      try {
        await stop();
        await _player.play(AssetSource(assetRelativePath));
        if (context.mounted) {
          _showTopPlayingBanner(context, langue.label);
        }
        _completeSub = _player.onPlayerComplete.listen((_) {
          _removeOverlay();
        });
        return;
      } catch (_) {}
    }

    // Fallback propre si le fichier audio n'est pas encore enregistré dans cette langue
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFF2E6B3E),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        content: Row(
          children: [
            const Icon(Icons.info_outline_rounded, color: Colors.white, size: 24),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                "Audio ${langue.label} bientôt disponible pour cet écran.\n$fallbackText",
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        duration: const Duration(seconds: 4),
      ),
    );
  }
}
