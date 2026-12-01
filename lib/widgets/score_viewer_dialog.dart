import 'package:material_ui/material_ui.dart';
import '../core/app_constants.dart';
import '../models/hymn.dart';
import '../state/app_controller.dart';

class ScoreViewerDialog extends StatefulWidget {
  const ScoreViewerDialog({
    super.key,
    required this.hymn,
    required this.controller,
  });

  final Hymn hymn;
  final AppController controller;

  @override
  State<ScoreViewerDialog> createState() => _ScoreViewerDialogState();
}

class _ScoreViewerDialogState extends State<ScoreViewerDialog> {
  final TransformationController _transformController =
      TransformationController();
  double _currentScale = 1.0;
  int _reloadAttempt = 0;

  @override
  void initState() {
    super.initState();
    _transformController.addListener(_syncScale);
  }

  void _syncScale() {
    final s = _transformController.value.getMaxScaleOnAxis();
    if ((s - _currentScale).abs() > 0.01 && mounted) {
      setState(() => _currentScale = s.clamp(0.5, 3.5));
    }
  }

  void _applyScale(double target) {
    final clamped = target.clamp(0.5, 3.5);
    _transformController.value = Matrix4.diagonal3Values(clamped, clamped, 1.0);
  }

  @override
  void dispose() {
    _transformController.removeListener(_syncScale);
    _transformController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final scoreUrl =
        '${AppConstants.getHymnScoreUrl(widget.hymn.number)}?v=$_reloadAttempt';

    return Material(
      color: const Color(0xF5070C17),
      child: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: const BoxDecoration(
                color: Color(0xFA0C1222),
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
                          'Partitura · Himno ${widget.hymn.number}: ${widget.hymn.title}',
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
                          widget.hymn.musicNote != null &&
                                  widget.hymn.musicNote!.isNotEmpty
                              ? 'Tonalidad y compás: ${widget.hymn.musicNote}'
                              : 'Pentagrama musical',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFFE2BC6B),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  AnimatedBuilder(
                    animation: c,
                    builder: (_, _) {
                      final hasAudio = c.audioContext == AudioPlaybackContext.hymn &&
                          c.playerHymnNumber != null;
                      if (!hasAudio) return const SizedBox.shrink();
                      return Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: _toolBtn(
                          icon: c.isPlaying
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                          tooltip: 'Reproducir / Pausar audio',
                          onTap: c.togglePlayPause,
                        ),
                      );
                    },
                  ),
                  _toolBtn(
                    icon: Icons.zoom_out_rounded,
                    tooltip: 'Reducir tamaño',
                    onTap: () => _applyScale(_currentScale - 0.25),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Text(
                      '${(_currentScale * 100).round()}%',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFE2BC6B),
                      ),
                    ),
                  ),
                  _toolBtn(
                    icon: Icons.zoom_in_rounded,
                    tooltip: 'Ampliar tamaño',
                    onTap: () => _applyScale(_currentScale + 0.25),
                  ),
                  const SizedBox(width: 6),
                  _toolBtn(
                    icon: Icons.fit_screen_rounded,
                    tooltip: 'Ajustar a pantalla',
                    onTap: () => _applyScale(1.0),
                  ),
                  const SizedBox(width: 6),
                  _toolBtn(
                    icon: Icons.close_rounded,
                    tooltip: 'Cerrar partitura',
                    isClose: true,
                    onTap: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            Expanded(
              child: InteractiveViewer(
                transformationController: _transformController,
                minScale: 0.5,
                maxScale: 3.5,
                boundaryMargin: const EdgeInsets.all(80),
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0xA6000000),
                            blurRadius: 48,
                            offset: Offset(0, 14),
                          ),
                        ],
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Image.network(
                        scoreUrl,
                        fit: BoxFit.contain,
                        loadingBuilder: (_, child, progress) {
                          if (progress == null) return child;
                          return const SizedBox(
                            width: 280,
                            height: 360,
                            child: ColoredBox(
                              color: Color(0xFF0C1222),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  CircularProgressIndicator(
                                    color: Color(0xFFD4A853),
                                  ),
                                  SizedBox(height: 14),
                                  Text(
                                    'Cargando partitura...',
                                    style: TextStyle(color: Color(0xFFCBD5E1)),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                        errorBuilder: (_, _, _) {
                          return Container(
                            width: 300,
                            padding: const EdgeInsets.all(24),
                            color: const Color(0xFF0C1222),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.image_not_supported_outlined,
                                  color: Color(0xFFE05D5D),
                                  size: 44,
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  'No se pudo cargar la partitura del Himno ${widget.hymn.number}.',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Color(0xFFF8FAFC),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                const Text(
                                  'Verifica tu conexión a internet o intenta nuevamente.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Color(0xFF9AA8BC),
                                    fontSize: 12.5,
                                  ),
                                ),
                                const SizedBox(height: 14),
                                ElevatedButton.icon(
                                  onPressed: () {
                                    setState(() => _reloadAttempt++);
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFFD4A853),
                                    foregroundColor: const Color(0xFF0B1120),
                                  ),
                                  icon: const Icon(Icons.refresh_rounded, size: 18),
                                  label: const Text('Reintentar'),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _toolBtn({
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
    bool isClose = false,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Tooltip(
        message: tooltip,
        child: Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: isClose
                ? const Color(0x33E05D5D)
                : const Color(0x14FFFFFF),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isClose
                  ? const Color(0x73E05D5D)
                  : const Color(0x2EFFFFFF),
            ),
          ),
          child: Icon(
            icon,
            size: 18,
            color: isClose ? const Color(0xFFFFD5D5) : const Color(0xFFF8FAFC),
          ),
        ),
      ),
    );
  }
}
