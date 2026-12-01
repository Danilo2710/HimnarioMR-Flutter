import 'package:material_ui/material_ui.dart';

class AppPalette {
  const AppPalette({
    required this.isDark,
    required this.bgPrimary,
    required this.bgSecondary,
    required this.bgCard,
    required this.bgCardSolid,
    required this.bgHeader,
    required this.bgChorus,
    required this.primary,
    required this.gold,
    required this.goldHover,
    required this.goldSoft,
    required this.accentBlue,
    required this.accentBlueSoft,
    required this.danger,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.textOnGold,
    required this.borderSubtle,
    required this.inputBg,
    required this.inputBorder,
  });

  final bool isDark;
  final Color bgPrimary;
  final Color bgSecondary;
  final Color bgCard;
  final Color bgCardSolid;
  final Color bgHeader;
  final Color bgChorus;
  final Color primary;
  final Color gold;
  final Color goldHover;
  final Color goldSoft;
  final Color accentBlue;
  final Color accentBlueSoft;
  final Color danger;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color textOnGold;
  final Color borderSubtle;
  final Color inputBg;
  final Color inputBorder;

  static const AppPalette dark = AppPalette(
    isDark: true,
    bgPrimary: Color(0xFF0B1120),
    bgSecondary: Color(0xFF131C31),
    bgCard: Color(0xE011192C),
    bgCardSolid: Color(0xFF11192C),
    bgHeader: Color(0xF50B1120),
    bgChorus: Color(0x1CD4A853),
    primary: Color(0xFF1E3A5F),
    gold: Color(0xFFD4A853),
    goldHover: Color(0xFFE2BC6B),
    goldSoft: Color(0x24D4A853),
    accentBlue: Color(0xFF4F86C6),
    accentBlueSoft: Color(0x264F86C6),
    danger: Color(0xFFE05D5D),
    textPrimary: Color(0xFFF1F5F9),
    textSecondary: Color(0xFF9AA8BC),
    textMuted: Color(0xFF6C7C93),
    textOnGold: Color(0xFF0B1120),
    borderSubtle: Color(0x14FFFFFF),
    inputBg: Color(0x8C0B1120),
    inputBorder: Color(0x40D4A853),
  );

  static const AppPalette light = AppPalette(
    isDark: false,
    bgPrimary: Color(0xFFF5F1E8),
    bgSecondary: Color(0xFFEBE4D5),
    bgCard: Color(0xECFFFDF8),
    bgCardSolid: Color(0xFFFFFDF8),
    bgHeader: Color(0xFAFFFDF8),
    bgChorus: Color(0x1A9E7022),
    primary: Color(0xFF1C3554),
    gold: Color(0xFF9E7022),
    goldHover: Color(0xFFB5832D),
    goldSoft: Color(0x1F9E7022),
    accentBlue: Color(0xFF1E4B7A),
    accentBlueSoft: Color(0x1E1E4B7A),
    danger: Color(0xFFC0392B),
    textPrimary: Color(0xFF1A2433),
    textSecondary: Color(0xFF4E5D70),
    textMuted: Color(0xFF768496),
    textOnGold: Color(0xFFFFFDF8),
    borderSubtle: Color(0x1C1C3554),
    inputBg: Color(0xEBFFFDF8),
    inputBorder: Color(0x479E7022),
  );

  static ThemeData buildThemeData(bool isDark) {
    final p = isDark ? dark : light;
    return ThemeData(
      useMaterial3: true,
      brightness: isDark ? Brightness.dark : Brightness.light,
      scaffoldBackgroundColor: p.bgPrimary,
      colorScheme: ColorScheme(
        brightness: isDark ? Brightness.dark : Brightness.light,
        primary: p.gold,
        onPrimary: p.textOnGold,
        secondary: p.accentBlue,
        onSecondary: Colors.white,
        error: p.danger,
        onError: Colors.white,
        surface: p.bgCardSolid,
        onSurface: p.textPrimary,
      ),
      dividerColor: p.borderSubtle,
      appBarTheme: AppBarTheme(
        backgroundColor: p.bgHeader,
        foregroundColor: p.textPrimary,
        elevation: 0,
      ),
      drawerTheme: DrawerThemeData(
        backgroundColor: p.bgCardSolid,
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: p.gold,
        inactiveTrackColor: p.borderSubtle,
        thumbColor: p.gold,
        overlayColor: p.goldSoft,
        trackHeight: 4,
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
      ),
    );
  }
}
