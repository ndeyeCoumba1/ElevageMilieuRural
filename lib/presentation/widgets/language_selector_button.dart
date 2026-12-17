import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/services/audio_guide_service.dart';
import '../providers/language_provider.dart';

/// Bouton pilule permettant de choisir la langue de guidage (Wolof, Pulaar, Sérère, Français).
class LanguageSelectorButton extends StatelessWidget {
  final bool darkStyle;

  const LanguageSelectorButton({
    super.key,
    this.darkStyle = true,
  });

  void _openLanguageSheet(BuildContext context) {
    final langProv = context.read<LanguageProvider>();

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
              const Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: Color(0xFF176030),
                    child: Icon(Icons.translate_rounded, color: Colors.white, size: 20),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      "Choisir la langue des consignes",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF143D1D),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              ...LanguageProvider.languesDisponibles.map((lang) {
                final isSelected = lang.code == langProv.languageCode;
                return Card(
                  elevation: 0,
                  margin: const EdgeInsets.only(bottom: 8),
                  color: isSelected ? const Color(0xFFE5F4E7) : const Color(0xFFF6F9F5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: BorderSide(
                      color: isSelected ? const Color(0xFF157A2E) : Colors.grey.shade300,
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor:
                          isSelected ? const Color(0xFF157A2E) : const Color(0xFFDDEBD8),
                      child: Icon(
                        lang.hasAudio ? Icons.volume_up_rounded : Icons.menu_book_rounded,
                        color: isSelected ? Colors.white : const Color(0xFF157A2E),
                        size: 20,
                      ),
                    ),
                    title: Text(
                      lang.label,
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF143D1D),
                      ),
                    ),
                    subtitle: Text(
                      lang.subtitle,
                      style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                    ),
                    trailing: isSelected
                        ? const Icon(Icons.check_circle_rounded, color: Color(0xFF157A2E), size: 26)
                        : null,
                    onTap: () async {
                      await AudioGuideService.stop();
                      await langProv.changerLangue(lang.code);
                      if (ctx.mounted) Navigator.pop(ctx);
                    },
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final current = context.watch<LanguageProvider>().currentLangue;

    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () => _openLanguageSheet(context),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: darkStyle
              ? Colors.white.withValues(alpha: 0.18)
              : const Color(0xFFE6F4E8),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: darkStyle
                ? Colors.white.withValues(alpha: 0.45)
                : const Color(0xFF157A2E),
            width: 1.2,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              current.hasAudio ? Icons.record_voice_over_rounded : Icons.menu_book_rounded,
              size: 16,
              color: darkStyle ? Colors.white : const Color(0xFF157A2E),
            ),
            const SizedBox(width: 5),
            Text(
              current.label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w900,
                color: darkStyle ? Colors.white : const Color(0xFF157A2E),
              ),
            ),
            const SizedBox(width: 2),
            Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 16,
              color: darkStyle ? Colors.white : const Color(0xFF157A2E),
            ),
          ],
        ),
      ),
    );
  }
}
