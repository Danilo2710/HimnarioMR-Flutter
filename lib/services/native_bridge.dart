import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class ApkUpdateProgressEvent {
  const ApkUpdateProgressEvent({
    required this.status,
    required this.percent,
    required this.downloadedBytes,
    required this.totalBytes,
    this.message,
  });

  final String status; // downloading | needs_permission | installer_opened | error
  final int percent;
  final int downloadedBytes;
  final int totalBytes;
  final String? message;

  factory ApkUpdateProgressEvent.fromDynamic(dynamic raw) {
    final map = raw is Map ? Map<String, dynamic>.from(raw) : <String, dynamic>{};
    return ApkUpdateProgressEvent(
      status: (map['status'] ?? '').toString(),
      percent: (map['percent'] as num?)?.toInt() ?? -1,
      downloadedBytes: (map['downloadedBytes'] as num?)?.toInt() ?? 0,
      totalBytes: (map['totalBytes'] as num?)?.toInt() ?? -1,
      message: map['message']?.toString(),
    );
  }
}

class NativeBridge {
  static const MethodChannel _method =
      MethodChannel('com.daniel.himnario_mr/native');
  static const EventChannel _events =
      EventChannel('com.daniel.himnario_mr/update_events');

  static bool get isAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  static Stream<ApkUpdateProgressEvent> get updateEventsStream {
    if (!isAndroid) return const Stream.empty();
    return _events
        .receiveBroadcastStream()
        .map(ApkUpdateProgressEvent.fromDynamic);
  }

  static Future<void> requestNotificationPermission() async {
    if (!isAndroid) return;
    try {
      await _method.invokeMethod('requestNotificationPermission');
    } catch (_) {}
  }

  static Future<bool> downloadAudioFile({
    required String url,
    required String filename,
    required String title,
  }) async {
    if (!isAndroid) return false;
    try {
      await _method.invokeMethod('downloadAudioFile', {
        'url': url,
        'filename': filename,
        'title': title,
      });
      return true;
    } catch (_) {
      return false;
    }
  }

  static Future<void> downloadAndInstallApk(String url) async {
    if (!isAndroid) {
      throw UnsupportedError('Instalación directa solo disponible en Android.');
    }
    await _method.invokeMethod('downloadAndInstallApk', {'url': url});
  }
}
