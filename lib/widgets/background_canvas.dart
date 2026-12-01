import 'package:material_ui/material_ui.dart';
import '../core/app_theme.dart';

class BackgroundCanvas extends StatelessWidget {
  const BackgroundCanvas({
    super.key,
    required this.palette,
    required this.assetPath,
    required this.child,
    this.isHymnView = false,
  });

  final AppPalette palette;
  final String assetPath;
  final Widget child;
  final bool isHymnView;

  @override
  Widget build(BuildContext context) {
    final topColor = palette.isDark
        ? Color.fromRGBO(11, 17, 32, isHymnView ? 0.50 : 0.56)
        : Color.fromRGBO(252, 248, 239, isHymnView ? 0.62 : 0.65);
    final bottomColor = palette.isDark
        ? Color.fromRGBO(11, 17, 32, isHymnView ? 0.78 : 0.80)
        : Color.fromRGBO(247, 241, 228, isHymnView ? 0.80 : 0.82);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.bgPrimary,
        image: DecorationImage(
          image: AssetImage(assetPath),
          fit: BoxFit.cover,
          alignment: Alignment.center,
        ),
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [topColor, bottomColor],
          ),
        ),
        child: child,
      ),
    );
  }
}
