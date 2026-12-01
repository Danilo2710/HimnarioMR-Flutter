import 'package:material_ui/material_ui.dart';
import '../core/app_constants.dart';
import '../core/app_theme.dart';
import '../state/app_controller.dart';

class ProjectionSettingsDialog extends StatelessWidget {
  const ProjectionSettingsDialog({
    super.key,
    required this.controller,
    required this.palette,
  });

  final AppController controller;
  final AppPalette palette;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (_, _) {
        final c = controller;
        return Dialog(
          backgroundColor: palette.bgCardSolid,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(color: palette.inputBorder),
          ),
          insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560, maxHeight: 680),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.fromLTRB(18, 14, 10, 14),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: palette.borderSubtle),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.collections_rounded,
                          color: palette.gold, size: 22),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Fondos y Opciones de Proyección',
                          style: TextStyle(
                            fontFamily: 'serif',
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: palette.textPrimary,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: Icon(Icons.close_rounded, color: palette.danger),
                      ),
                    ],
                  ),
                ),
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Elige un fondo suave y delicado',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14.5,
                            color: palette.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'Se aplicará a todas las vistas de proyección estilo presentación.',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: palette.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 10,
                            crossAxisSpacing: 10,
                            childAspectRatio: 1.48,
                          ),
                          itemCount: AppConstants.projectionBackgrounds.length,
                          itemBuilder: (_, idx) {
                            final bg = AppConstants.projectionBackgrounds[idx];
                            final selected = bg.id == c.projBgId;
                            return InkWell(
                              onTap: () => c.setProjectionBg(bg.id),
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: selected
                                        ? palette.gold
                                        : palette.borderSubtle,
                                    width: selected ? 2 : 1,
                                  ),
                                ),
                                clipBehavior: Clip.antiAlias,
                                child: Column(
                                  children: [
                                    Expanded(
                                      child: Stack(
                                        fit: StackFit.expand,
                                        children: [
                                          DecoratedBox(
                                            decoration: BoxDecoration(
                                              gradient: bg.gradient,
                                              image: bg.assetPath != null
                                                  ? DecorationImage(
                                                      image: AssetImage(
                                                          bg.assetPath!),
                                                      fit: BoxFit.cover,
                                                    )
                                                  : null,
                                            ),
                                          ),
                                          Center(
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 8,
                                                vertical: 4,
                                              ),
                                              decoration: BoxDecoration(
                                                color: bg.isDarkTheme
                                                    ? const Color(0x61080D1A)
                                                    : const Color(0x73FFFDF8),
                                                borderRadius:
                                                    BorderRadius.circular(6),
                                              ),
                                              child: Text(
                                                'Aa · Himno',
                                                style: TextStyle(
                                                  fontFamily: 'serif',
                                                  fontWeight: FontWeight.w700,
                                                  fontSize: 11.5,
                                                  color: bg.isDarkTheme
                                                      ? const Color(0xFFF8FAFC)
                                                      : const Color(0xFF162238),
                                                ),
                                              ),
                                            ),
                                          ),
                                          if (selected)
                                            Positioned(
                                              top: 6,
                                              right: 6,
                                              child: Container(
                                                width: 22,
                                                height: 22,
                                                decoration: BoxDecoration(
                                                  color: palette.gold,
                                                  shape: BoxShape.circle,
                                                ),
                                                child: Icon(
                                                  Icons.check_rounded,
                                                  size: 14,
                                                  color: palette.textOnGold,
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                    Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 5,
                                      ),
                                      color: palette.inputBg,
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            bg.name,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w700,
                                              color: palette.textPrimary,
                                            ),
                                          ),
                                          Text(
                                            bg.tag,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 10,
                                              color: palette.textMuted,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 18),
                        _prefRow(
                          title: 'Color del texto',
                          subtitle: 'Automático según el fondo o forzado',
                          trailing: Wrap(
                            spacing: 6,
                            children: [
                              _chip(
                                'Automático',
                                c.projTextMode == ProjectionTextMode.auto,
                                () => c.setProjectionTextMode(
                                    ProjectionTextMode.auto),
                              ),
                              _chip(
                                'Oscuro',
                                c.projTextMode == ProjectionTextMode.dark,
                                () => c.setProjectionTextMode(
                                    ProjectionTextMode.dark),
                              ),
                              _chip(
                                'Blanco',
                                c.projTextMode == ProjectionTextMode.light,
                                () => c.setProjectionTextMode(
                                    ProjectionTextMode.light),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        _prefRow(
                          title: 'Tamaño de letra en proyección',
                          subtitle: '${(c.projFontScale * 100).round()}%',
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _chip('-', false,
                                  () => c.changeProjectionFontScale(-0.1)),
                              const SizedBox(width: 6),
                              _chip('Normal', c.projFontScale == 1.0,
                                  c.resetProjectionFontScale),
                              const SizedBox(width: 6),
                              _chip('+', false,
                                  () => c.changeProjectionFontScale(0.1)),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        SwitchListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(color: palette.borderSubtle),
                          ),
                          tileColor: palette.inputBg,
                          activeThumbColor: palette.gold,
                          title: Text(
                            'Incluir diapositiva de portada',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 13.5,
                              color: palette.textPrimary,
                            ),
                          ),
                          subtitle: Text(
                            'Muestra el número y título antes de la estrofa 1',
                            style: TextStyle(
                              fontSize: 12,
                              color: palette.textSecondary,
                            ),
                          ),
                          value: c.projShowCover,
                          onChanged: c.setProjectionShowCover,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _prefRow({
    required String title,
    required String subtitle,
    required Widget trailing,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: palette.inputBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: palette.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 13.5,
              color: palette.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: TextStyle(fontSize: 12, color: palette.textSecondary),
          ),
          const SizedBox(height: 10),
          trailing,
        ],
      ),
    );
  }

  Widget _chip(String label, bool active, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
        decoration: BoxDecoration(
          color: active ? palette.gold : palette.bgCardSolid,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: active ? palette.gold : palette.borderSubtle,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: active ? palette.textOnGold : palette.textPrimary,
          ),
        ),
      ),
    );
  }
}
