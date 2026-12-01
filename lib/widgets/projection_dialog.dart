import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import '../core/app_theme.dart';
import '../models/hymn.dart';
import '../models/projection_slide.dart';
import '../state/app_controller.dart';
import '../utils/projection_builder.dart';
import 'projection_settings_dialog.dart';

class ProjectionDialog extends StatefulWidget {
  const ProjectionDialog({
    super.key,
    required this.hymn,
    required this.controller,
    required this.palette,
  });

  final Hymn hymn;
  final AppController controller;
  final AppPalette palette;

  @override
  State<ProjectionDialog> createState() => _ProjectionDialogState();
}

class _ProjectionDialogState extends State<ProjectionDialog> {
  int _currentIndex = 0;
  bool _cleanMode = false;
  bool _isFullscreen = false;
  final ScrollController _pillsScroll = ScrollController();

  @override
  void dispose() {
    if (_isFullscreen) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    }
    _pillsScroll.dispose();
    super.dispose();
  }

  void _toggleFullscreen() {
    setState(() => _isFullscreen = !_isFullscreen);
    if (_isFullscreen) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    } else {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    }
  }

  void _goTo(int idx, int total) {
    final clamped = idx.clamp(0, total - 1);
    if (clamped == _currentIndex) return;
    setState(() => _currentIndex = clamped);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (_, _) {
        final c = widget.controller;
        final bg = c.currentProjBackground;
        final isDarkTextBg = c.effectiveProjDarkTheme;
        final slides =
            buildProjectionSlides(widget.hymn, showCover: c.projShowCover);
        final safeIdx = _currentIndex.clamp(0, slides.length - 1);
        final slide = slides[safeIdx];

        final textColor =
            isDarkTextBg ? const Color(0xFFF8FAFC) : const Color(0xFF162238);
        final accentColor =
            isDarkTextBg ? const Color(0xFFF0CF85) : const Color(0xFF8F641C);
        final badgeBg =
            isDarkTextBg ? const Color(0x29D4A853) : const Color(0x141C3554);
        final badgeBorder =
            isDarkTextBg ? const Color(0x73D4A853) : const Color(0x668F641C);

        return Material(
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Fondo seleccionado
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: bg.gradient,
                  image: bg.assetPath != null
                      ? DecorationImage(
                          image: AssetImage(bg.assetPath!),
                          fit: BoxFit.cover,
                        )
                      : null,
                ),
              ),
              // Velo suave de contraste
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment.center,
                    radius: 1.0,
                    colors: isDarkTextBg
                        ? const [Color(0x52080D1A), Color(0x94080D1A)]
                        : const [Color(0x57FFFDF8), Color(0x8FFAFAEA)],
                  ),
                ),
              ),
              // Escenario táctil central con deslizamiento horizontal
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onHorizontalDragEnd: (details) {
                  final v = details.primaryVelocity ?? 0;
                  if (v < -220 && safeIdx < slides.length - 1) {
                    _goTo(safeIdx + 1, slides.length);
                  } else if (v > 220 && safeIdx > 0) {
                    _goTo(safeIdx - 1, slides.length);
                  }
                },
                onTapUp: _cleanMode
                    ? (details) {
                        final width = MediaQuery.of(context).size.width;
                        final relX = details.localPosition.dx / width;
                        if (relX < 0.28) {
                          if (safeIdx > 0) _goTo(safeIdx - 1, slides.length);
                        } else if (relX > 0.72) {
                          if (safeIdx < slides.length - 1) {
                            _goTo(safeIdx + 1, slides.length);
                          }
                        } else {
                          setState(() => _cleanMode = false);
                        }
                      }
                    : null,
                child: SafeArea(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      20,
                      _cleanMode ? 24 : 76,
                      20,
                      _cleanMode ? 24 : 84,
                    ),
                    child: Center(
                      child: SingleChildScrollView(
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 220),
                          child: _buildSlideContent(
                            slide,
                            key: ValueKey('${safeIdx}_${slide.badge}'),
                            textColor: textColor,
                            accentColor: accentColor,
                            badgeBg: badgeBg,
                            badgeBorder: badgeBorder,
                            fontScale: c.projFontScale,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              // Botón para restaurar controles en modo limpio
              if (_cleanMode)
                Positioned(
                  top: MediaQuery.of(context).padding.top + 12,
                  right: 14,
                  child: IconButton.filled(
                    onPressed: () => setState(() => _cleanMode = false),
                    tooltip: 'Mostrar controles',
                    style: IconButton.styleFrom(
                      backgroundColor: const Color(0x730C1222),
                      foregroundColor: const Color(0xFFF8FAFC),
                    ),
                    icon: const Icon(Icons.visibility_rounded),
                  ),
                ),
              // Barra superior
              if (!_cleanMode)
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    padding: EdgeInsets.fromLTRB(
                      14,
                      MediaQuery.of(context).padding.top + 8,
                      14,
                      10,
                    ),
                    decoration: const BoxDecoration(
                      color: Color(0xB80C1222),
                      border: Border(
                        bottom: BorderSide(color: Color(0x40D4A853)),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${widget.hymn.number}. ${widget.hymn.title}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontFamily: 'serif',
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                  color: Color(0xFFF8FAFC),
                                ),
                              ),
                              Text(
                                '${slide.badge} · Vista ${safeIdx + 1} de ${slides.length}',
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFFE2BC6B),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        if (c.audioContext == AudioPlaybackContext.hymn &&
                            c.playerHymnNumber != null)
                          Padding(
                            padding: const EdgeInsets.only(right: 4),
                            child: _topBtn(
                              icon: c.isPlaying
                                  ? Icons.pause_rounded
                                  : Icons.play_arrow_rounded,
                              onTap: c.togglePlayPause,
                            ),
                          ),
                        _topBtn(
                          icon: Icons.remove_rounded,
                          onTap: () => c.changeProjectionFontScale(-0.1),
                        ),
                        const SizedBox(width: 4),
                        _topBtn(
                          icon: Icons.add_rounded,
                          onTap: () => c.changeProjectionFontScale(0.1),
                        ),
                        const SizedBox(width: 4),
                        _topBtn(
                          icon: Icons.palette_outlined,
                          onTap: () => showDialog(
                            context: context,
                            builder: (_) => ProjectionSettingsDialog(
                              controller: c,
                              palette: widget.palette,
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        _topBtn(
                          icon: Icons.visibility_off_rounded,
                          onTap: () => setState(() => _cleanMode = true),
                        ),
                        const SizedBox(width: 4),
                        _topBtn(
                          icon: _isFullscreen
                              ? Icons.fullscreen_exit_rounded
                              : Icons.fullscreen_rounded,
                          onTap: _toggleFullscreen,
                        ),
                        const SizedBox(width: 4),
                        _topBtn(
                          icon: Icons.close_rounded,
                          isClose: true,
                          onTap: () => Navigator.of(context).pop(),
                        ),
                      ],
                    ),
                  ),
                ),
              // Barra inferior con Anterior, Pills y Siguiente
              if (!_cleanMode)
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    padding: EdgeInsets.fromLTRB(
                      12,
                      10,
                      12,
                      MediaQuery.of(context).padding.bottom + 10,
                    ),
                    decoration: const BoxDecoration(
                      color: Color(0xC20C1222),
                      border: Border(
                        top: BorderSide(color: Color(0x40D4A853)),
                      ),
                    ),
                    child: Row(
                      children: [
                        _navBtn(
                          icon: Icons.chevron_left_rounded,
                          enabled: safeIdx > 0,
                          onTap: () => _goTo(safeIdx - 1, slides.length),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: SingleChildScrollView(
                            controller: _pillsScroll,
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: List.generate(slides.length, (idx) {
                                final s = slides[idx];
                                final active = idx == safeIdx;
                                final isChorus =
                                    s.kind == ProjectionSlideKind.chorus;
                                return Padding(
                                  padding: const EdgeInsets.only(right: 6),
                                  child: InkWell(
                                    onTap: () => _goTo(idx, slides.length),
                                    borderRadius: BorderRadius.circular(999),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 7,
                                      ),
                                      decoration: BoxDecoration(
                                        color: active
                                            ? const Color(0xFFD4A853)
                                            : (isChorus
                                                ? const Color(0x24D4A853)
                                                : const Color(0x14FFFFFF)),
                                        borderRadius: BorderRadius.circular(999),
                                        border: Border.all(
                                          color: active
                                              ? const Color(0xFFD4A853)
                                              : const Color(0x33FFFFFF),
                                        ),
                                      ),
                                      child: Text(
                                        s.pillLabel,
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w700,
                                          color: active
                                              ? const Color(0xFF0B1120)
                                              : (isChorus
                                                  ? const Color(0xFFE2BC6B)
                                                  : const Color(0xFFF8FAFC)),
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              }),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        _navBtn(
                          icon: Icons.chevron_right_rounded,
                          enabled: safeIdx < slides.length - 1,
                          onTap: () => _goTo(safeIdx + 1, slides.length),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSlideContent(
    ProjectionSlide slide, {
    required Key key,
    required Color textColor,
    required Color accentColor,
    required Color badgeBg,
    required Color badgeBorder,
    required double fontScale,
  }) {
    if (slide.kind == ProjectionSlideKind.cover) {
      return Container(
        key: key,
        constraints: const BoxConstraints(maxWidth: 760),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              slide.badge.toUpperCase(),
              style: TextStyle(
                fontSize: 16 * fontScale,
                fontWeight: FontWeight.w700,
                letterSpacing: 3.2,
                color: accentColor,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              slide.title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'serif',
                fontSize: 36 * fontScale,
                fontWeight: FontWeight.w700,
                height: 1.18,
                color: textColor,
              ),
            ),
            const SizedBox(height: 18),
            Container(
              width: 96,
              height: 3,
              decoration: BoxDecoration(
                color: accentColor,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            if (slide.subtitle.isNotEmpty) ...[
              const SizedBox(height: 18),
              Text(
                slide.subtitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16 * fontScale,
                  fontStyle: FontStyle.italic,
                  color: textColor.withValues(alpha: 0.85),
                ),
              ),
            ],
            if (slide.credits.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                slide.credits,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14 * fontScale,
                  color: textColor.withValues(alpha: 0.78),
                ),
              ),
            ],
          ],
        ),
      );
    }

    final isChorus = slide.kind == ProjectionSlideKind.chorus;
    return Container(
      key: key,
      constraints: const BoxConstraints(maxWidth: 820),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
            decoration: BoxDecoration(
              color: badgeBg,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: badgeBorder),
            ),
            child: Text(
              slide.badge.toUpperCase(),
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                letterSpacing: 2.2,
                color: accentColor,
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            slide.text,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'serif',
              fontSize: 27 * fontScale,
              fontWeight: FontWeight.w600,
              fontStyle: isChorus ? FontStyle.italic : FontStyle.normal,
              height: 1.55,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _topBtn({
    required IconData icon,
    required VoidCallback onTap,
    bool isClose = false,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color:
              isClose ? const Color(0x38E05D5D) : const Color(0x1AFFFFFF),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color:
                isClose ? const Color(0x80E05D5D) : const Color(0x2EFFFFFF),
          ),
        ),
        child: Icon(
          icon,
          size: 18,
          color: isClose ? const Color(0xFFFFD5D5) : const Color(0xFFF8FAFC),
        ),
      ),
    );
  }

  Widget _navBtn({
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
          width: 42,
          height: 38,
          decoration: BoxDecoration(
            color: const Color(0x1FFFFFFF),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0x33FFFFFF)),
          ),
          child: Icon(icon, color: const Color(0xFFF8FAFC)),
        ),
      ),
    );
  }
}
