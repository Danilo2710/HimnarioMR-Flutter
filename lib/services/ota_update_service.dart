import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../core/app_constants.dart';
import '../models/category.dart';
import '../models/hymn.dart';
import '../models/update_manifest.dart';

class LoadedHymnsBundle {
  const LoadedHymnsBundle({
    required this.hymns,
    required this.dataVersion,
  });

  final List<Hymn> hymns;
  final int dataVersion;
}

class OtaCheckOutcome {
  const OtaCheckOutcome({
    this.newDataVersion,
    this.updatedHymns,
    this.availableRelease,
    this.errorMessage,
  });

  final int? newDataVersion;
  final List<Hymn>? updatedHymns;
  final PlatformRelease? availableRelease;
  final String? errorMessage;
}

class OtaUpdateService {
  const OtaUpdateService();

  static bool isValidHymnsList(List<dynamic>? rawList) {
    if (rawList == null || rawList.length < 1000) return false;
    final first = rawList.first;
    if (first is! Map) return false;
    return first['number'] is num &&
        first['title'] is String &&
        first['content'] is List;
  }

  Future<LoadedHymnsBundle> loadBundledOrCachedHymns() async {
    final bundledStr = await rootBundle.loadString('assets/data/hymns.json');
    final bundledRaw = jsonDecode(bundledStr) as List<dynamic>;
    var hymns = bundledRaw
        .whereType<Map>()
        .map((e) => Hymn.fromJson(Map<String, dynamic>.from(e)))
        .toList();
    var dataVersion = AppConstants.bundledHymnsDataVersion;

    try {
      final prefs = await SharedPreferences.getInstance();
      final cachedStr = prefs.getString(AppConstants.prefRemoteHymns);
      if (cachedStr != null && cachedStr.isNotEmpty) {
        final parsed = jsonDecode(cachedStr);
        if (parsed is Map) {
          final cachedVer = (parsed['dataVersion'] as num?)?.toInt() ?? 0;
          final rawHymns = parsed['hymns'] as List<dynamic>?;
          if (cachedVer > dataVersion && isValidHymnsList(rawHymns)) {
            hymns = rawHymns!
                .whereType<Map>()
                .map((e) => Hymn.fromJson(Map<String, dynamic>.from(e)))
                .toList();
            dataVersion = cachedVer;
          } else {
            await prefs.remove(AppConstants.prefRemoteHymns);
          }
        }
      }
    } catch (_) {}

    return LoadedHymnsBundle(hymns: hymns, dataVersion: dataVersion);
  }

  Future<List<HymnCategory>> loadBundledCategories() async {
    final rawStr = await rootBundle.loadString('assets/data/categories.json');
    final raw = jsonDecode(rawStr) as List<dynamic>;
    return raw
        .whereType<Map>()
        .map((e) => HymnCategory.fromJson(Map<String, dynamic>.from(e)))
        .toList(growable: false);
  }

  Future<OtaCheckOutcome> checkForUpdates({
    required int currentDataVersion,
    required String installedVersionName,
    required int installedVersionCode,
    required bool isIos,
  }) async {
    try {
      final ts = DateTime.now().millisecondsSinceEpoch;
      final res = await http
          .get(
            Uri.parse('${AppConstants.appUpdateManifestUrl}?t=$ts'),
            headers: {'Cache-Control': 'no-store'},
          )
          .timeout(const Duration(seconds: 15));
      if (res.statusCode < 200 || res.statusCode >= 300) {
        return OtaCheckOutcome(errorMessage: 'HTTP ${res.statusCode}');
      }

      final manifestJson = jsonDecode(utf8.decode(res.bodyBytes));
      if (manifestJson is! Map) {
        return const OtaCheckOutcome(errorMessage: 'Manifiesto inválido');
      }
      final manifest =
          UpdateManifest.fromJson(Map<String, dynamic>.from(manifestJson));

      int? newDataVer;
      List<Hymn>? updatedHymns;

      if (manifest.dataVersion > currentDataVersion &&
          manifest.dataUrl.isNotEmpty) {
        try {
          final dataRes = await http
              .get(
                Uri.parse('${manifest.dataUrl}?t=${DateTime.now().millisecondsSinceEpoch}'),
                headers: {'Cache-Control': 'no-store'},
              )
              .timeout(const Duration(seconds: 25));
          if (dataRes.statusCode >= 200 && dataRes.statusCode < 300) {
            final payload = jsonDecode(utf8.decode(dataRes.bodyBytes));
            if (payload is Map && isValidHymnsList(payload['hymns'] as List?)) {
              final resolvedVer =
                  (payload['dataVersion'] as num?)?.toInt() ?? manifest.dataVersion;
              final prefs = await SharedPreferences.getInstance();
              await prefs.setString(
                AppConstants.prefRemoteHymns,
                jsonEncode({
                  'dataVersion': resolvedVer,
                  'updatedAt': payload['updatedAt'] ?? '',
                  'hymns': payload['hymns'],
                }),
              );
              newDataVer = resolvedVer;
              updatedHymns = (payload['hymns'] as List<dynamic>)
                  .whereType<Map>()
                  .map((e) => Hymn.fromJson(Map<String, dynamic>.from(e)))
                  .toList();
            }
          }
        } catch (_) {}
      }

      final rel = isIos ? manifest.ios : manifest.android;
      var hasNewApp = false;
      if (rel != null && rel.versionName.isNotEmpty) {
        if (!isIos && rel.versionCode > 0) {
          hasNewApp = rel.versionCode > installedVersionCode ||
              compareVersions(rel.versionName, installedVersionName) > 0;
        } else {
          hasNewApp =
              compareVersions(rel.versionName, installedVersionName) > 0;
        }
      }

      return OtaCheckOutcome(
        newDataVersion: newDataVer,
        updatedHymns: updatedHymns,
        availableRelease: hasNewApp ? rel : null,
      );
    } catch (e) {
      return OtaCheckOutcome(errorMessage: e.toString());
    }
  }
}
