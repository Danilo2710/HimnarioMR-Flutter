import 'package:material_ui/material_ui.dart';
import '../core/app_theme.dart';
import '../models/hymn.dart';
import '../state/app_controller.dart';
import '../widgets/score_viewer_dialog.dart';

class HymnDetailView extends StatelessWidget {
  const HymnDetailView({
    super.key,
    required this.hymn,
    required this.controller,
    required this.palette,
  });

  final Hymn hymn;
  final AppController controller;
  final AppPalette palette;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final p = palette;
    final scale = c.fontSizeScale.factor;

    final idx = c.allHymns.indexWhere((h) => h.number == hymn.number);
    final prevHymn = idx > 0 ? c.allHymns[idx - 1] : null;
    final nextHymn =
        idx >= 0 && idx < c.allHymns.length - 1 ? c.allHymns[idx + 1] : null;
    final isFav = c.favorites.contains(hymn.number);
    final hasBottomPlayer = c.audioContext == AudioPlaybackContext.hymn ||
        c.audioContext == AudioPlaybackContext.library;
    final double floatingBottomOffset = hasBottomPlayer
        ? (c.isPlayerMinimized || c.audioContext == AudioPlaybackContext.library
            ? 88
            : 180)
        : 18;

    return Stack(
      children: [
        ListView(
          padding: EdgeInsets.fromLTRB(
            16,
            16,
            16,
            hasBottomPlayer ? 220 : 92,
          ),
          children: [
            // Toolbar: Volver | < Himno N > | Favorito
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                OutlinedButton.icon(
                  onPressed: c.closeHymn,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: p.textPrimary,
                    backgroundColor: p.inputBg,
                    side: BorderSide(color: p.borderSubtle),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  icon: const Icon(Icons.arrow_back_rounded, size: 18),
                  label: const Text('Volver'),
                ),
                Row(
                  children: [
                    _navIconBtn(
                      p,
                      icon: Icons.chevron_left_rounded,
                      enabled: prevHymn != null,
                      onTap: () =>
                          prevHymn != null ? c.openHymn(prevHymn.number) : null,
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: p.goldSoft,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: p.inputBorder),
                      ),
                      child: Text(
                        'Himno ${hymn.number}',
                        style: TextStyle(
                          fontFamily: 'serif',
                          fontWeight: FontWeight.w700,
                          color: p.gold,
                          fontSize: 14.5,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    _navIconBtn(
                      p,
                      icon: Icons.chevron_right_rounded,
                      enabled: nextHymn != null,
                      onTap: () =>
                          nextHymn != null ? c.openHymn(nextHymn.number) : null,
                    ),
                  ],
                ),
                InkWell(
                  onTap: () => c.toggleFavorite(hymn.number),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: isFav ? const Color(0x24E5B84B) : p.inputBg,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color:
                            isFav ? const Color(0x73E5B84B) : p.borderSubtle,
                      ),
                    ),
                    child: Icon(
                      isFav ? Icons.star_rounded : Icons.star_outline_rounded,
                      color: isFav ? const Color(0xFFE5B84B) : p.textMuted,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),

            // Header centrado del himno
            Center(
              child: Container(
                constraints: const BoxConstraints(maxWidth: 700),
                padding: const EdgeInsets.only(bottom: 20),
                margin: const EdgeInsets.only(bottom: 22),
                decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: p.inputBorder)),
                ),
                child: Column(
                  children: [
                    Text(
                      '${hymn.number}. ${hymn.title}',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'serif',
                        fontSize: 28 * scale,
                        fontWeight: FontWeight.w700,
                        height: 1.22,
                        color: p.textPrimary,
                      ),
                    ),
                    if (hymn.musicNote != null &&
                        hymn.musicNote!.trim().isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.music_note_rounded,
                              size: 16, color: p.gold),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              hymn.musicNote!,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 14 * scale,
                                fontStyle: FontStyle.italic,
                                color: p.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 10,
                      runSpacing: 8,
                      alignment: WrapAlignment.center,
                      children: [
                        _mediaPill(
                          p,
                          icon: Icons.headphones_rounded,
                          label: 'Audio',
                          active: c.audioContext == AudioPlaybackContext.hymn &&
                              c.playerHymnNumber == hymn.number,
                          onTap: () => c.playHymnAudio(
                            hymn.number,
                            hymn.title,
                            mode: c.playerMode,
                            option: 1,
                          ),
                        ),
                        _mediaPill(
                          p,
                          icon: Icons.description_outlined,
                          label: 'Partitura',
                          isScore: true,
                          onTap: () => showDialog(
                            context: context,
                            useSafeArea: false,
                            builder: (_) => ScoreViewerDialog(
                              hymn: hymn,
                              controller: c,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Cuerpo legible del himno
            Center(
              child: Container(
                constraints: const BoxConstraints(maxWidth: 680),
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 24,
                ),
                decoration: BoxDecoration(
                  color: p.isDark
                      ? const Color(0x8F0B1120)
                      : const Color(0xB8FFFDF8),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: p.isDark
                        ? p.borderSubtle
                        : const Color(0x339E7022),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ...hymn.content.map((item) {
                      if (item.type == 'chorus' || item.type == 'coda') {
                        final label =
                            item.type == 'coda' ? 'FINAL' : 'CORO';
                        return Container(
                          margin: const EdgeInsets.only(bottom: 22),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 16,
                          ),
                          decoration: BoxDecoration(
                            color: p.bgChorus,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: p.inputBorder),
                          ),
                          foregroundDecoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            border: Border(
                              left: BorderSide(color: p.gold, width: 4),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                label,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.8,
                                  color: p.gold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                item.text,
                                style: TextStyle(
                                  fontFamily: 'serif',
                                  fontSize: 17.5 * scale,
                                  height: 1.78,
                                  color: p.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        );
                      }

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 22),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 30,
                              height: 30,
                              margin: const EdgeInsets.only(top: 4),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: p.goldSoft,
                                shape: BoxShape.circle,
                                border: Border.all(color: p.inputBorder),
                              ),
                              child: Text(
                                '${item.number ?? ''}',
                                style: TextStyle(
                                  fontFamily: 'serif',
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13.5 * scale,
                                  color: p.gold,
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Text(
                                item.text,
                                style: TextStyle(
                                  fontFamily: 'serif',
                                  fontSize: 17.5 * scale,
                                  height: 1.78,
                                  color: p.textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                    if ((hymn.author != null && hymn.author!.isNotEmpty) ||
                        (hymn.translator != null &&
                            hymn.translator!.isNotEmpty))
                      Container(
                        padding: const EdgeInsets.only(top: 14),
                        decoration: BoxDecoration(
                          border: Border(
                            top: BorderSide(color: p.borderSubtle),
                          ),
                        ),
                        child: Wrap(
                          spacing: 20,
                          runSpacing: 6,
                          children: [
                            if (hymn.author != null &&
                                hymn.author!.isNotEmpty)
                              Text.rich(
                                TextSpan(
                                  children: [
                                    TextSpan(
                                      text: 'Autor: ',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        color: p.textPrimary,
                                      ),
                                    ),
                                    TextSpan(
                                      text: hymn.author!,
                                      style: TextStyle(color: p.textSecondary),
                                    ),
                                  ],
                                ),
                                style: const TextStyle(fontSize: 13.5),
                              ),
                            if (hymn.translator != null &&
                                hymn.translator!.isNotEmpty)
                              Text.rich(
                                TextSpan(
                                  children: [
                                    TextSpan(
                                      text: 'Traductor: ',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        color: p.textPrimary,
                                      ),
                                    ),
                                    TextSpan(
                                      text: hymn.translator!,
                                      style: TextStyle(color: p.textSecondary),
                                    ),
                                  ],
                                ),
                                style: const TextStyle(fontSize: 13.5),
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

        // Controles flotantes + / - para tamaño de texto
        Positioned(
          right: 16,
          bottom: floatingBottomOffset,
          child: Row(
            children: [
              _fontCircleBtn(
                p,
                icon: Icons.add_rounded,
                tooltip: 'Aumentar tamaño de fuente',
                onTap: c.increaseFontSize,
              ),
              const SizedBox(width: 8),
              _fontCircleBtn(
                p,
                icon: Icons.remove_rounded,
                tooltip: 'Disminuir tamaño de fuente',
                onTap: c.decreaseFontSize,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _navIconBtn(
    AppPalette p, {
    required IconData icon,
    required bool enabled,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(10),
      child: Opacity(
        opacity: enabled ? 1.0 : 0.35,
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: p.inputBg,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: p.borderSubtle),
          ),
          child: Icon(icon, color: p.textPrimary),
        ),
      ),
    );
  }

  Widget _mediaPill(
    AppPalette p, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool active = false,
    bool isScore = false,
  }) {
    final bg = active
        ? p.gold
        : (p.isDark ? const Color(0xB811192C) : const Color(0xDEFFFDF8));
    final border = active
        ? p.gold
        : (isScore ? const Color(0x6B4F86C6) : p.inputBorder);
    final iconColor = active
        ? p.textOnGold
        : (isScore ? p.accentBlue : p.gold);
    final textColor = active
        ? p.textOnGold
        : (!p.isDark && isScore ? p.primary : p.textPrimary);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 17, color: iconColor),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13.5,
                color: textColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _fontCircleBtn(
    AppPalette p, {
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: p.bgCardSolid,
        shape: CircleBorder(side: BorderSide(color: p.inputBorder)),
        elevation: 6,
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 42,
            height: 42,
            child: Icon(icon, color: p.textPrimary, size: 20),
          ),
        ),
      ),
    );
  }
}
