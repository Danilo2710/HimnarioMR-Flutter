import 'package:material_ui/material_ui.dart';
import '../core/app_constants.dart';
import '../core/app_theme.dart';
import '../state/app_controller.dart';

class FloatingHymnPlayer extends StatefulWidget {
  const FloatingHymnPlayer({
    super.key,
    required this.controller,
    required this.palette,
  });

  final AppController controller;
  final AppPalette palette;

  @override
  State<FloatingHymnPlayer> createState() => _FloatingHymnPlayerState();
}

class _FloatingHymnPlayerState extends State<FloatingHymnPlayer> {
  double? _dragSeconds;

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    if (c.audioContext != AudioPlaybackContext.hymn ||
        c.playerHymnNumber == null) {
      return const SizedBox.shrink();
    }

    final p = widget.palette;
    final durSec = c.audioDuration.inSeconds > 0
        ? c.audioDuration.inSeconds.toDouble()
        : 1.0;
    final posSec = (_dragSeconds ?? c.audioPosition.inSeconds.toDouble())
        .clamp(0.0, durSec);

    return SafeArea(
      top: false,
      child: Center(
        heightFactor: 1,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 640),
          margin: const EdgeInsets.fromLTRB(10, 0, 10, 10),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: p.bgCardSolid,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: p.inputBorder),
            boxShadow: const [
              BoxShadow(
                color: Color(0x73000000),
                blurRadius: 24,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  if (c.isPlayerMinimized) ...[
                    _circlePlayBtn(c, p, size: 36),
                    const SizedBox(width: 10),
                  ] else ...[
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: p.goldSoft,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: p.inputBorder),
                      ),
                      child: Icon(Icons.music_note_rounded, color: p.gold, size: 20),
                    ),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Himno ${c.playerHymnNumber}: ${c.playerHymnTitle}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13.5,
                            color: p.textPrimary,
                          ),
                        ),
                        Text(
                          c.playerStatusText,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11.5,
                            color: p.gold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: c.togglePlayerMinimized,
                    tooltip: c.isPlayerMinimized
                        ? 'Expandir reproductor'
                        : 'Minimizar reproductor',
                    icon: Icon(
                      c.isPlayerMinimized
                          ? Icons.keyboard_arrow_up_rounded
                          : Icons.keyboard_arrow_down_rounded,
                      color: p.textSecondary,
                    ),
                  ),
                  IconButton(
                    onPressed: c.closeHymnAudioPlayer,
                    tooltip: 'Cerrar reproductor',
                    icon: Icon(Icons.close_rounded, color: p.danger, size: 20),
                  ),
                ],
              ),
              if (!c.isPlayerMinimized) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    _segmentedGroup(
                      p,
                      children: [
                        _segBtn(
                          p,
                          icon: Icons.mic_rounded,
                          label: 'Cantado',
                          active: c.playerMode == 'cantado',
                          onTap: () => c.playHymnAudio(
                            c.playerHymnNumber!,
                            c.playerHymnTitle,
                            mode: 'cantado',
                            option: 1,
                          ),
                        ),
                        _segBtn(
                          p,
                          icon: Icons.music_note_rounded,
                          label: 'Pista',
                          active: c.playerMode == 'pista',
                          onTap: () => c.playHymnAudio(
                            c.playerHymnNumber!,
                            c.playerHymnTitle,
                            mode: 'pista',
                            option: 1,
                          ),
                        ),
                      ],
                    ),
                    if (c.playerMode == 'cantado')
                      _segmentedGroup(
                        p,
                        children: [
                          _segBtn(
                            p,
                            label: 'Opción 1',
                            active: c.playerOption == 1,
                            altStyle: true,
                            onTap: () => c.playHymnAudio(
                              c.playerHymnNumber!,
                              c.playerHymnTitle,
                              mode: 'cantado',
                              option: 1,
                            ),
                          ),
                          _segBtn(
                            p,
                            label: 'Opción 2',
                            active: c.playerOption == 2,
                            altStyle: true,
                            onTap: () => c.playHymnAudio(
                              c.playerHymnNumber!,
                              c.playerHymnTitle,
                              mode: 'cantado',
                              option: 2,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _circlePlayBtn(c, p, size: 38),
                    const SizedBox(width: 8),
                    Text(
                      AppConstants.formatDuration(
                        Duration(seconds: posSec.round()),
                      ),
                      style: TextStyle(
                        fontSize: 12,
                        color: p.textSecondary,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    Expanded(
                      child: Slider(
                        min: 0,
                        max: durSec,
                        value: posSec,
                        onChanged: (v) => setState(() => _dragSeconds = v),
                        onChangeEnd: (v) async {
                          await c.seekAudio(Duration(seconds: v.round()));
                          if (mounted) setState(() => _dragSeconds = null);
                        },
                      ),
                    ),
                    Text(
                      AppConstants.formatDuration(c.audioDuration),
                      style: TextStyle(
                        fontSize: 12,
                        color: p.textSecondary,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    IconButton(
                      onPressed: c.toggleMute,
                      tooltip: c.isMuted ? 'Activar sonido' : 'Silenciar',
                      icon: Icon(
                        c.isMuted
                            ? Icons.volume_off_rounded
                            : Icons.volume_up_rounded,
                        color: p.textSecondary,
                        size: 20,
                      ),
                    ),
                  ],
                ),
                if (c.playerErrorText != null) ...[
                  const SizedBox(height: 6),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0x24E05D5D),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0x59E05D5D)),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            c.playerErrorText!,
                            style: TextStyle(
                              fontSize: 12,
                              color: p.danger,
                            ),
                          ),
                        ),
                        if (c.canRetryOption2) ...[
                          const SizedBox(width: 8),
                          TextButton(
                            onPressed: () => c.playHymnAudio(
                              c.playerHymnNumber!,
                              c.playerHymnTitle,
                              mode: 'cantado',
                              option: 2,
                              autoFallback: true,
                            ),
                            style: TextButton.styleFrom(
                              backgroundColor: p.gold,
                              foregroundColor: p.textOnGold,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: const Text(
                              'Probar Opción 2',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _circlePlayBtn(
    AppController c,
    AppPalette p, {
    required double size,
  }) {
    return SizedBox(
      width: size,
      height: size,
      child: ElevatedButton(
        onPressed: c.togglePlayPause,
        style: ElevatedButton.styleFrom(
          padding: EdgeInsets.zero,
          shape: const CircleBorder(),
          backgroundColor: p.gold,
          foregroundColor: p.textOnGold,
          elevation: 2,
        ),
        child: c.isBuffering
            ? SizedBox(
                width: size * 0.45,
                height: size * 0.45,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: p.textOnGold,
                ),
              )
            : Icon(
                c.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                size: size * 0.56,
              ),
      ),
    );
  }

  Widget _segmentedGroup(
    AppPalette p, {
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: p.inputBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: p.borderSubtle),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: children,
      ),
    );
  }

  Widget _segBtn(
    AppPalette p, {
    IconData? icon,
    required String label,
    required bool active,
    bool altStyle = false,
    required VoidCallback onTap,
  }) {
    final activeColor = altStyle ? p.accentBlue : p.gold;
    final activeText = altStyle ? Colors.white : p.textOnGold;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: active ? activeColor : Colors.transparent,
          borderRadius: BorderRadius.circular(7),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 13.5,
                color: active ? activeText : p.textSecondary,
              ),
              const SizedBox(width: 5),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: active ? activeText : p.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
