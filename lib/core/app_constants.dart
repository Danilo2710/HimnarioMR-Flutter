import 'package:material_ui/material_ui.dart';

enum AppTab {
  searchTitle,
  searchContent,
  categories,
  favorites,
  alabanzas,
  temas,
  info,
}

enum FontSizeScale {
  small(0.88, 'Pequeño'),
  medium(1.00, 'Normal'),
  large(1.15, 'Grande'),
  xlarge(1.32, 'Muy grande');

  const FontSizeScale(this.factor, this.label);
  final double factor;
  final String label;

  static FontSizeScale fromStorage(String? value) {
    return FontSizeScale.values.firstWhere(
      (e) => e.name == value,
      orElse: () => FontSizeScale.medium,
    );
  }
}

enum ProjectionTextMode { auto, dark, light }

class ProjectionBackground {
  const ProjectionBackground({
    required this.id,
    required this.name,
    required this.tag,
    required this.isDarkTheme,
    this.assetPath,
    this.gradient,
  });

  final String id;
  final String name;
  final String tag;
  final bool isDarkTheme;
  final String? assetPath;
  final Gradient? gradient;
}

class AppConstants {
  static const String appVersionName = '1.2.0';
  static const int appVersionCode = 10200;
  static const int bundledHymnsDataVersion = 1;

  static const String mediaBaseUrl = 'https://danilo2710.github.io/Himnario';
  static const String appUpdateManifestUrl =
      'https://danilo2710.github.io/tv/version.json';
  static const String remoteHymnsDataUrl =
      'https://danilo2710.github.io/tv/himnos_data.json';

  static const String supportEmail = 'danielsandoval1986@gmail.com';
  static const String paypalUrl = 'https://paypal.me/DanielSandoval27';
  static const String whatsappPhone = '51989365774';

  // SharedPreferences keys (conservando los mismos identificadores logicos)
  static const String prefFavorites = 'hymnFavorites';
  static const String prefTheme = 'hymnTheme';
  static const String prefFontSize = 'hymnFontSize';
  static const String prefProjBg = 'hymnProjBg';
  static const String prefProjTextMode = 'hymnProjTextMode';
  static const String prefProjFontScale = 'hymnProjFontScale';
  static const String prefProjShowCover = 'hymnProjShowCover';
  static const String prefRemoteHymns = 'himnario_remote_hymns_v1';
  static const String prefAlabanzasCatalog = 'himnario_alabanzas_catalog_v2';
  static const String prefTemasCatalog = 'himnario_temas_catalog_v2';

  static const List<ProjectionBackground> projectionBackgrounds = [
    ProjectionBackground(
      id: 'cielo-alba',
      name: 'Cielo del Alba',
      tag: 'Suave · Claro',
      isDarkTheme: false,
      assetPath: 'assets/images/proj/cielo_alba.jpg',
    ),
    ProjectionBackground(
      id: 'pergamino',
      name: 'Pergamino Dorado',
      tag: 'Clásico · Claro',
      isDarkTheme: false,
      assetPath: 'assets/images/proj/pergamino.jpg',
    ),
    ProjectionBackground(
      id: 'pradera-paz',
      name: 'Pradera de Paz',
      tag: 'Acuarela · Claro',
      isDarkTheme: false,
      assetPath: 'assets/images/proj/pradera_paz.jpg',
    ),
    ProjectionBackground(
      id: 'zafiro-luz',
      name: 'Luz Celestial',
      tag: 'Solemne · Oscuro',
      isDarkTheme: true,
      assetPath: 'assets/images/proj/zafiro_luz.jpg',
    ),
    ProjectionBackground(
      id: 'santuario',
      name: 'Santuario Clásico',
      tag: 'Templo · Oscuro',
      isDarkTheme: true,
      assetPath: 'assets/images/himno.jpg',
    ),
    ProjectionBackground(
      id: 'piano-suave',
      name: 'Piano y Pentagrama',
      tag: 'Musical · Oscuro',
      isDarkTheme: true,
      assetPath: 'assets/images/buscador.jpg',
    ),
    ProjectionBackground(
      id: 'marfil-puro',
      name: 'Marfil Delicado',
      tag: 'Liso · Claro',
      isDarkTheme: false,
      gradient: RadialGradient(
        center: Alignment.topRight,
        radius: 1.4,
        colors: [
          Color(0xFFFFF8E7),
          Color(0xFFF4EDE0),
          Color(0xFFE8DFD0),
        ],
        stops: [0.0, 0.52, 1.0],
      ),
    ),
    ProjectionBackground(
      id: 'azul-solemne',
      name: 'Azul Nocturno',
      tag: 'Liso · Oscuro',
      isDarkTheme: true,
      gradient: RadialGradient(
        center: Alignment.topCenter,
        radius: 1.4,
        colors: [
          Color(0xFF1C2F4F),
          Color(0xFF0E1729),
          Color(0xFF070B14),
        ],
        stops: [0.0, 0.58, 1.0],
      ),
    ),
  ];

  static String formatHymnCode(int number) => number.toString().padLeft(4, '0');

  static String getHymnAudioUrl(int number, String mode, [int option = 1]) {
    final code = formatHymnCode(number);
    if (mode == 'pista') {
      return '$mediaBaseUrl/Audios/Pista/${code}_0$option.mp3';
    }
    return '$mediaBaseUrl/Audios/Audio/${code}_0$option.mp3';
  }

  static String getHymnScoreUrl(int number) {
    final code = formatHymnCode(number);
    return '$mediaBaseUrl/Partituras/$code.png';
  }

  static String formatDuration(Duration d) {
    if (d.inSeconds < 0) return '0:00';
    final mins = d.inMinutes;
    final secs = d.inSeconds % 60;
    return '$mins:${secs < 10 ? '0' : ''}$secs';
  }
}
