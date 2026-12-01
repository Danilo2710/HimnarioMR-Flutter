class PlatformRelease {
  const PlatformRelease({
    required this.versionName,
    required this.versionCode,
    required this.apkUrl,
    required this.ipaUrl,
    required this.notes,
    required this.forceUpdate,
  });

  final String versionName;
  final int versionCode;
  final String apkUrl;
  final String ipaUrl;
  final String notes;
  final bool forceUpdate;

  factory PlatformRelease.fromJson(Map<String, dynamic> json) {
    final codeRaw = json['versionCode'];
    return PlatformRelease(
      versionName: (json['versionName'] ?? '').toString(),
      versionCode: codeRaw is int ? codeRaw : int.tryParse('$codeRaw') ?? 0,
      apkUrl: (json['apkUrl'] ?? '').toString(),
      ipaUrl: (json['ipaUrl'] ?? '').toString(),
      notes: (json['notes'] ?? '').toString(),
      forceUpdate: json['forceUpdate'] == true,
    );
  }
}

class UpdateManifest {
  const UpdateManifest({
    required this.dataVersion,
    required this.dataUrl,
    this.android,
    this.ios,
  });

  final int dataVersion;
  final String dataUrl;
  final PlatformRelease? android;
  final PlatformRelease? ios;

  factory UpdateManifest.fromJson(Map<String, dynamic> json) {
    final dvRaw = json['dataVersion'];
    final androidMap = json['android'];
    final iosMap = json['ios'];
    return UpdateManifest(
      dataVersion: dvRaw is int ? dvRaw : int.tryParse('$dvRaw') ?? 0,
      dataUrl: (json['dataUrl'] ?? '').toString(),
      android: androidMap is Map
          ? PlatformRelease.fromJson(Map<String, dynamic>.from(androidMap))
          : null,
      ios: iosMap is Map
          ? PlatformRelease.fromJson(Map<String, dynamic>.from(iosMap))
          : null,
    );
  }
}

int compareVersions(String vA, String vB) {
  List<int> parse(String v) => v
      .replaceAll(RegExp(r'[^0-9.]'), '')
      .split('.')
      .map((s) => int.tryParse(s) ?? 0)
      .toList();

  final pA = parse(vA);
  final pB = parse(vB);
  final len = pA.length > pB.length ? pA.length : pB.length;
  for (var i = 0; i < len; i++) {
    final a = i < pA.length ? pA[i] : 0;
    final b = i < pB.length ? pB[i] : 0;
    if (a > b) return 1;
    if (a < b) return -1;
  }
  return 0;
}
