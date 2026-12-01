import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/app_constants.dart';
import '../core/app_theme.dart';
import '../state/app_controller.dart';

class InfoTab extends StatefulWidget {
  const InfoTab({
    super.key,
    required this.controller,
    required this.palette,
  });

  final AppController controller;
  final AppPalette palette;

  @override
  State<InfoTab> createState() => _InfoTabState();
}

class _InfoTabState extends State<InfoTab> {
  final TextEditingController _feedbackController = TextEditingController();
  bool _showYapeQr = false;
  bool _showEmailPrepared = false;

  @override
  void dispose() {
    _feedbackController.dispose();
    super.dispose();
  }

  Future<void> _sendFeedback() async {
    final bodyText = _feedbackController.text.trim();
    if (bodyText.isEmpty) {
      widget.controller.showToast('Escribe tu comentario antes de enviar');
      return;
    }
    final mailto = Uri.parse(
      'mailto:${AppConstants.supportEmail}?subject=${Uri.encodeComponent('Sugerencia HimnarioMR')}&body=${Uri.encodeComponent(bodyText)}',
    );
    await launchUrl(mailto, mode: LaunchMode.externalApplication);
    if (mounted) {
      setState(() => _showEmailPrepared = true);
      Future.delayed(const Duration(seconds: 4), () {
        if (mounted) setState(() => _showEmailPrepared = false);
      });
    }
  }

  void _openYapeZoomDialog() {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: widget.palette.bgCardSolid,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: widget.palette.inputBorder),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Yape — Daniel Sandoval',
                    style: TextStyle(
                      fontFamily: 'serif',
                      fontWeight: FontWeight.w700,
                      color: widget.palette.textPrimary,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(Icons.close_rounded, color: widget.palette.danger),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  'assets/images/yape.jpg',
                  fit: BoxFit.contain,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final p = widget.palette;
    final scale = c.fontSizeScale.factor;
    final hasBottomBar = c.audioContext == AudioPlaybackContext.hymn ||
        c.audioContext == AudioPlaybackContext.library;

    const features = [
      (Icons.menu_book_rounded, 'Acceso completo a todos los himnos del himnario.'),
      (Icons.search_rounded, 'Búsqueda rápida por número, título o letra.'),
      (
        Icons.headphones_rounded,
        'Reproductor flotante para audio cantado (con opción alternativa) y pista instrumental.'
      ),
      (
        Icons.music_note_rounded,
        'Visor de partituras en pantalla completa con controles de ampliación y reducción.'
      ),
      (
        Icons.tv_rounded,
        'Modo proyección tipo presentación por estrofas con repetición automática del coro y fondos configurables.'
      ),
      (Icons.star_rounded, 'Lista personal de himnos favoritos y categorías temáticas.'),
      (
        Icons.contrast_rounded,
        'Modo nocturno y modo lectura claro, con tamaño de fuente ajustable.'
      ),
    ];

    return ListView(
      padding: EdgeInsets.fromLTRB(16, 16, 16, hasBottomBar ? 140 : 32),
      children: [
        Container(
          padding: const EdgeInsets.only(bottom: 12),
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: p.inputBorder)),
          ),
          child: Text(
            'Información',
            style: TextStyle(
              fontFamily: 'serif',
              fontSize: 22 * scale,
              fontWeight: FontWeight.w700,
              color: p.textPrimary,
            ),
          ),
        ),
        _heading('Acerca de esta Aplicación', scale),
        const SizedBox(height: 8),
        Text(
          'Esta aplicación está diseñada para facilitar el acceso al Himnario Adventista del Movimiento de Reforma, brindando una lectura reverente, clara y herramientas musicales completas para la adoración congregacional y devocional.',
          style: TextStyle(
            fontSize: 14.5 * scale,
            height: 1.6,
            color: p.textSecondary,
          ),
        ),
        const SizedBox(height: 22),
        _heading('Características Principales', scale),
        const SizedBox(height: 10),
        ...features.map((f) => Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: p.bgCard,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: p.borderSubtle),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(f.$1, size: 20, color: p.gold),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      f.$2,
                      style: TextStyle(
                        color: p.textPrimary,
                        fontSize: 13.8 * scale,
                        height: 1.45,
                      ),
                    ),
                  ),
                ],
              ),
            )),
        const SizedBox(height: 20),
        _heading('Actualizaciones', scale),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: p.bgCard,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: p.borderSubtle),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.sync_rounded, color: p.gold, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Estado de la Aplicación y Letras',
                      style: TextStyle(
                        fontFamily: 'serif',
                        fontSize: 16.5,
                        fontWeight: FontWeight.w700,
                        color: p.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Las correcciones de himnos se actualizan automáticamente por internet; las mejoras de diseño o funciones se descargan directamente desde aquí.',
                style: TextStyle(
                  color: p.textSecondary,
                  fontSize: 13.5,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _chip(
                    'App: v${c.installedVersionName}',
                    p.textPrimary,
                  ),
                  _chip(
                    'Base de himnos: Rev. ${c.activeDataVersion}',
                    p.gold,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                c.updateStatusText,
                style: TextStyle(fontSize: 13, color: p.textSecondary),
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: c.isCheckingUpdates
                    ? null
                    : () => c.checkForUpdates(manual: true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: p.gold,
                  foregroundColor: p.textOnGold,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                icon: c.isCheckingUpdates
                    ? SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: p.textOnGold,
                        ),
                      )
                    : const Icon(Icons.cloud_download_outlined, size: 18),
                label: Text(
                  c.isCheckingUpdates ? 'Buscando...' : 'Buscar actualizaciones',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        _heading('Contacto', scale),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: p.bgCard,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: p.borderSubtle),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(Icons.forum_outlined, color: p.gold, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Comunícame tu opinión y sugerencias',
                      style: TextStyle(
                        fontFamily: 'serif',
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: p.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _feedbackController,
                minLines: 4,
                maxLines: 6,
                style: TextStyle(color: p.textPrimary, fontSize: 14),
                decoration: InputDecoration(
                  hintText: 'Escribe aquí tus comentarios, opiniones o sugerencias...',
                  hintStyle: TextStyle(color: p.textMuted),
                  filled: true,
                  fillColor: p.inputBg,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: p.borderSubtle),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: p.borderSubtle),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: p.gold),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton.icon(
                    onPressed: () {
                      _feedbackController.clear();
                      setState(() => _showEmailPrepared = false);
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: p.textSecondary,
                      side: BorderSide(color: p.borderSubtle),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    icon: const Icon(Icons.close_rounded, size: 17),
                    label: const Text('Limpiar'),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton.icon(
                    onPressed: _sendFeedback,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: p.gold,
                      foregroundColor: p.textOnGold,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    icon: const Icon(Icons.send_rounded, size: 17),
                    label: const Text(
                      'Enviar Mensaje',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
              if (_showEmailPrepared) ...[
                const SizedBox(height: 10),
                Row(
                  children: [
                    Icon(Icons.check_circle_rounded, color: p.gold, size: 18),
                    const SizedBox(width: 6),
                    Text(
                      'Mensaje preparado para enviar',
                      style: TextStyle(color: p.gold, fontSize: 13),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: p.bgCard,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: p.borderSubtle),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.coffee_rounded, color: p.gold),
                  const SizedBox(width: 8),
                  Text(
                    'Invítame un café',
                    style: TextStyle(
                      fontFamily: 'serif',
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: p.textPrimary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'En forma de apoyo al desarrollo y mantenimiento',
                textAlign: TextAlign.center,
                style: TextStyle(color: p.textSecondary, fontSize: 13.5),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                alignment: WrapAlignment.center,
                children: [
                  Container(
                    width: 260,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: p.inputBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: p.borderSubtle),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.location_on_rounded,
                                color: p.gold, size: 18),
                            const SizedBox(width: 6),
                            Text(
                              'Para Perú',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: p.textPrimary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Usa Yape para apoyar:',
                          style:
                              TextStyle(color: p.textSecondary, fontSize: 13),
                        ),
                        if (_showYapeQr) ...[
                          const SizedBox(height: 12),
                          GestureDetector(
                            onTap: _openYapeZoomDialog,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Image.asset(
                                'assets/images/yape.jpg',
                                width: 200,
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Toca el QR para ampliar',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: p.textMuted,
                            ),
                          ),
                        ],
                        const SizedBox(height: 12),
                        ElevatedButton.icon(
                          onPressed: () =>
                              setState(() => _showYapeQr = !_showYapeQr),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: p.gold,
                            foregroundColor: p.textOnGold,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          icon: const Icon(Icons.qr_code_rounded, size: 18),
                          label: Text(
                            _showYapeQr ? 'Ocultar QR de Yape' : 'Ver QR de Yape',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 260,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: p.inputBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: p.borderSubtle),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.public_rounded, color: p.gold, size: 18),
                            const SizedBox(width: 6),
                            Text(
                              'Otros Países',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: p.textPrimary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Usa PayPal para apoyar:',
                          style:
                              TextStyle(color: p.textSecondary, fontSize: 13),
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton.icon(
                          onPressed: () async {
                            await launchUrl(
                              Uri.parse(AppConstants.paypalUrl),
                              mode: LaunchMode.externalApplication,
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF0070BA),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          icon: const Icon(Icons.payment_rounded, size: 18),
                          label: const Text(
                            'Apoyar con PayPal',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _heading(String text, double scale) {
    return Text(
      text,
      style: TextStyle(
        fontFamily: 'serif',
        fontSize: 18 * scale,
        fontWeight: FontWeight.w700,
        color: widget.palette.gold,
      ),
    );
  }

  Widget _chip(String text, Color textColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: widget.palette.inputBg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: widget.palette.borderSubtle),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: textColor,
        ),
      ),
    );
  }
}
