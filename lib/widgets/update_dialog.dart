import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/app_theme.dart';
import '../models/update_manifest.dart';
import '../services/native_bridge.dart';
import '../state/app_controller.dart';

class UpdateDialog extends StatefulWidget {
  const UpdateDialog({
    super.key,
    required this.release,
    required this.controller,
    required this.palette,
  });

  final PlatformRelease release;
  final AppController controller;
  final AppPalette palette;

  @override
  State<UpdateDialog> createState() => _UpdateDialogState();
}

class _UpdateDialogState extends State<UpdateDialog> {
  StreamSubscription<ApkUpdateProgressEvent>? _sub;
  bool _isDownloading = false;
  bool _installerOpened = false;
  double _progress = 0.0;
  String _progressLabel = 'Preparando descarga...';
  String? _errorMsg;

  @override
  void initState() {
    super.initState();
    _sub = NativeBridge.updateEventsStream.listen((ev) {
      if (!mounted) return;
      setState(() {
        if (ev.status == 'downloading') {
          if (ev.percent >= 0) {
            _progress = ev.percent / 100.0;
            _progressLabel = 'Descargando actualización... ${ev.percent}%';
          } else {
            final mb = (ev.downloadedBytes / (1024 * 1024)).toStringAsFixed(1);
            _progressLabel = 'Descargando actualización... $mb MB';
          }
        } else if (ev.status == 'needs_permission') {
          _progress = 1.0;
          _progressLabel =
              'Activa "Permitir desde esta fuente" en Ajustes para instalar la actualización.';
        } else if (ev.status == 'installer_opened') {
          _isDownloading = false;
          _installerOpened = true;
          _progress = 1.0;
          _progressLabel =
              'Instalador abierto. Toca "Actualizar" para finalizar.';
        } else if (ev.status == 'error') {
          _isDownloading = false;
          _errorMsg = ev.message ?? 'No se pudo completar la descarga.';
        }
      });
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  Future<void> _startUpdate() async {
    if (_isDownloading) return;
    final isIos = !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;
    final url = isIos ? widget.release.ipaUrl : widget.release.apkUrl;
    if (url.isEmpty) {
      setState(() => _errorMsg = 'No se encontró la ruta de descarga en esta versión.');
      return;
    }

    setState(() {
      _errorMsg = null;
      _installerOpened = false;
    });

    if (NativeBridge.isAndroid) {
      setState(() {
        _isDownloading = true;
        _progress = 0.05;
        _progressLabel = 'Conectando con el servidor...';
      });
      try {
        await NativeBridge.downloadAndInstallApk(url);
      } catch (e) {
        if (mounted) {
          setState(() {
            _isDownloading = false;
            _errorMsg = e.toString();
          });
        }
      }
      return;
    }

    setState(() {
      _progress = 1.0;
      _progressLabel = isIos
          ? 'Se abrió la descarga de HimnarioMR.ipa. Luego instálalo en tu dispositivo usando AltStore o Sideloadly.'
          : 'Abriendo enlace de descarga directa...';
    });
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    final rel = widget.release;

    return PopScope(
      canPop: !rel.forceUpdate && !_isDownloading,
      child: Dialog(
        backgroundColor: p.bgCardSolid,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: p.inputBorder),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(Icons.system_update_rounded, color: p.gold),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Nueva Actualización',
                        style: TextStyle(
                          fontFamily: 'serif',
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: p.textPrimary,
                        ),
                      ),
                    ),
                    if (!rel.forceUpdate && !_isDownloading)
                      IconButton(
                        onPressed: () {
                          widget.controller.dismissUpdateVersion(rel.versionName);
                          Navigator.of(context).pop();
                        },
                        icon: Icon(Icons.close_rounded, color: p.danger),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: p.goldSoft,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: p.inputBorder),
                    ),
                    child: Text(
                      'Actual: v${widget.controller.installedVersionName} → Nueva: v${rel.versionName}',
                      style: TextStyle(
                        color: p.gold,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: p.inputBg,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: p.borderSubtle),
                  ),
                  child: Text(
                    rel.notes.isNotEmpty
                        ? rel.notes
                        : 'Mejoras generales de estabilidad y contenido en el himnario.',
                    style: TextStyle(
                      color: p.textPrimary,
                      fontSize: 13.5,
                      height: 1.5,
                    ),
                  ),
                ),
                if (_isDownloading || _installerOpened) ...[
                  const SizedBox(height: 14),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: _progress,
                      minHeight: 9,
                      backgroundColor: p.inputBg,
                      color: p.gold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _progressLabel,
                    style: TextStyle(fontSize: 12.5, color: p.textSecondary),
                  ),
                ],
                if (_errorMsg != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0x24DC2626),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0x59DC2626)),
                    ),
                    child: Text(
                      _errorMsg!,
                      style: TextStyle(color: p.danger, fontSize: 12.5),
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                Wrap(
                  alignment: WrapAlignment.end,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (!rel.forceUpdate && !_isDownloading)
                      TextButton(
                        onPressed: () {
                          widget.controller.dismissUpdateVersion(rel.versionName);
                          Navigator.of(context).pop();
                        },
                        child: Text(
                          'Más tarde',
                          style: TextStyle(color: p.textSecondary),
                        ),
                      ),
                    ElevatedButton.icon(
                      onPressed: _isDownloading ? null : _startUpdate,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: p.gold,
                        foregroundColor: p.textOnGold,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      icon: _isDownloading
                          ? SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: p.textOnGold,
                              ),
                            )
                          : Icon(
                              _installerOpened
                                  ? Icons.refresh_rounded
                                  : Icons.download_rounded,
                              size: 18,
                            ),
                      label: Text(
                        _isDownloading
                            ? 'Descargando...'
                            : (_installerOpened
                                ? 'Volver a instalar'
                                : (_errorMsg != null
                                    ? 'Reintentar'
                                    : 'Descargar y Actualizar')),
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
