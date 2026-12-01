import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/library_item.dart';

class GitHubLibraryService {
  const GitHubLibraryService();

  Future<dynamic> _fetchJsonSafe(String url) async {
    final res = await http
        .get(Uri.parse(url), headers: {'Cache-Control': 'no-store'})
        .timeout(const Duration(seconds: 20));
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception('HTTP ${res.statusCode}');
    }
    return jsonDecode(utf8.decode(res.bodyBytes));
  }

  Future<List<LibraryItem>> loadCachedCatalog(LibraryKind kind) async {
    final cfg = LibraryConfig.of(kind);
    final prefs = await SharedPreferences.getInstance();
    final rawStr = prefs.getString(cfg.cacheKey);
    if (rawStr == null || rawStr.isEmpty) return const [];
    try {
      final decoded = jsonDecode(rawStr);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map>()
          .map((e) => LibraryItem.fromRawJson(
                kind,
                Map<String, dynamic>.from(e),
              ))
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> saveCatalogCache(LibraryKind kind, List<LibraryItem> items) async {
    final cfg = LibraryConfig.of(kind);
    final prefs = await SharedPreferences.getInstance();
    final payload = items.map((e) => e.toCacheJson()).toList();
    await prefs.setString(cfg.cacheKey, jsonEncode(payload));
  }

  Future<List<LibraryItem>> fetchRemoteCatalog(LibraryKind kind) async {
    final cfg = LibraryConfig.of(kind);
    final ts = DateTime.now().millisecondsSinceEpoch;
    List<LibraryItem>? items;

    try {
      final catalog = await _fetchJsonSafe('${cfg.baseUrl}/catalogo.json?t=$ts');
      if (catalog is Map) {
        final rawList = (catalog[cfg.catalogArrayKey] ??
            catalog['albumes'] ??
            catalog['predicadores']) as List<dynamic>?;
        if (rawList != null) {
          items = rawList
              .whereType<Map>()
              .map((e) => LibraryItem.fromRawJson(
                    kind,
                    Map<String, dynamic>.from(e),
                  ))
              .toList();
        }
      }
    } catch (_) {}

    if (items == null) {
      try {
        final apiFile = await _fetchJsonSafe('${cfg.apiUrl}/catalogo.json');
        if (apiFile is Map && apiFile['content'] != null) {
          final b64 = apiFile['content'].toString().replaceAll('\n', '');
          final decodedStr = utf8.decode(base64Decode(b64));
          final catalog = jsonDecode(decodedStr);
          if (catalog is Map) {
            final rawList = (catalog[cfg.catalogArrayKey] ??
                catalog['albumes'] ??
                catalog['predicadores']) as List<dynamic>?;
            if (rawList != null) {
              items = rawList
                  .whereType<Map>()
                  .map((e) => LibraryItem.fromRawJson(
                        kind,
                        Map<String, dynamic>.from(e),
                      ))
                  .toList();
            }
          }
        }
      } catch (_) {}
    }

    if (items == null) {
      final rootEntries = await _fetchJsonSafe(cfg.apiUrl);
      if (rootEntries is List) {
        final dirs = rootEntries
            .whereType<Map>()
            .where((e) => e['type'] == 'dir' && (e['name'] ?? '') != '')
            .toList();
        final resolved = <LibraryItem>[];
        for (final d in dirs) {
          final folderName = d['name'].toString();
          resolved.add(await fetchFolderDatosAndTracks(kind, folderName));
        }
        items = resolved;
      }
    }

    final result = items ?? const <LibraryItem>[];
    await saveCatalogCache(kind, result);
    return result;
  }

  Future<LibraryItem> fetchFolderDatosAndTracks(
    LibraryKind kind,
    String folderName,
  ) async {
    final cfg = LibraryConfig.of(kind);
    final ts = DateTime.now().millisecondsSinceEpoch;
    Map<String, dynamic>? datos;

    try {
      final decoded =
          await _fetchJsonSafe('${cfg.assetUrl(folderName, 'datos.json')}?t=$ts');
      if (decoded is Map) datos = Map<String, dynamic>.from(decoded);
    } catch (_) {
      try {
        final apiFile =
            await _fetchJsonSafe('${cfg.apiUrl}/${Uri.encodeComponent(folderName)}/datos.json');
        if (apiFile is Map && apiFile['content'] != null) {
          final b64 = apiFile['content'].toString().replaceAll('\n', '');
          final decoded = jsonDecode(utf8.decode(base64Decode(b64)));
          if (decoded is Map) datos = Map<String, dynamic>.from(decoded);
        }
      } catch (_) {}
    }

    final normalized =
        LibraryItem.fromRawJson(kind, datos, folderFallback: folderName);
    var tracks = normalized.tracks;

    if (tracks.isEmpty) {
      try {
        final folderItems =
            await _fetchJsonSafe('${cfg.apiUrl}/${Uri.encodeComponent(folderName)}');
        if (folderItems is List) {
          final mp3s = folderItems
              .whereType<Map>()
              .where((f) =>
                  f['type'] == 'file' &&
                  RegExp(r'\.mp3$', caseSensitive: false)
                      .hasMatch((f['name'] ?? '').toString()))
              .toList()
            ..sort((a, b) =>
                (a['name'] ?? '').toString().compareTo((b['name'] ?? '').toString()));

          tracks = [
            for (var idx = 0; idx < mp3s.length; idx++)
              AudioTrack(
                numero: idx + 1,
                titulo: mp3s[idx]['name']
                    .toString()
                    .replaceAll(RegExp(r'\.mp3$', caseSensitive: false), '')
                    .replaceAll(RegExp(r'^\d+[\s._-]+'), ''),
                archivo: mp3s[idx]['name'].toString(),
                duracion: '',
                url: cfg.assetUrl(folderName, mp3s[idx]['name'].toString()),
              ),
          ];
        }
      } catch (_) {}
    }

    return normalized.copyWith(
      tracks: tracks,
      tracksLoaded: true,
      cantidadAudios: tracks.length,
    );
  }
}
