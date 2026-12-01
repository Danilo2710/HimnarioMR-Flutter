import 'package:material_ui/material_ui.dart';
import '../core/app_constants.dart';
import '../core/app_theme.dart';
import '../state/app_controller.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({
    super.key,
    required this.controller,
    required this.palette,
    required this.onOpenProjectionSettings,
  });

  final AppController controller;
  final AppPalette palette;
  final VoidCallback onOpenProjectionSettings;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: palette.bgCardSolid,
      child: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
                children: [
                  _sectionLabel('NAVEGACIÓN'),
                  _navTile(
                    context,
                    icon: Icons.search_rounded,
                    label: 'Buscar por título / número',
                    selected: controller.currentHymn == null &&
                        controller.currentTab == AppTab.searchTitle,
                    onTap: () {
                      Navigator.pop(context);
                      controller.switchTab(AppTab.searchTitle);
                    },
                  ),
                  _navTile(
                    context,
                    icon: Icons.article_outlined,
                    label: 'Buscar por letra',
                    selected: controller.currentHymn == null &&
                        controller.currentTab == AppTab.searchContent,
                    onTap: () {
                      Navigator.pop(context);
                      controller.switchTab(AppTab.searchContent);
                    },
                  ),
                  _navTile(
                    context,
                    icon: Icons.folder_open_rounded,
                    label: 'Categorías',
                    selected: controller.currentHymn == null &&
                        controller.currentTab == AppTab.categories,
                    onTap: () {
                      Navigator.pop(context);
                      controller.switchTab(AppTab.categories);
                    },
                  ),
                  _navTile(
                    context,
                    icon: Icons.star_rounded,
                    label: 'Mis favoritos',
                    selected: controller.currentHymn == null &&
                        controller.currentTab == AppTab.favorites,
                    onTap: () {
                      Navigator.pop(context);
                      controller.switchTab(AppTab.favorites);
                    },
                  ),
                  _navTile(
                    context,
                    icon: Icons.info_outline_rounded,
                    label: 'Información',
                    selected: controller.currentHymn == null &&
                        controller.currentTab == AppTab.info,
                    onTap: () {
                      Navigator.pop(context);
                      controller.switchTab(AppTab.info);
                    },
                  ),
                  const SizedBox(height: 16),
                  _sectionLabel('MÚSICA'),
                  _navTile(
                    context,
                    icon: Icons.album_rounded,
                    label: 'Nuestras Alabanzas',
                    selected: controller.currentHymn == null &&
                        controller.currentTab == AppTab.alabanzas,
                    onTap: () {
                      Navigator.pop(context);
                      controller.switchTab(AppTab.alabanzas);
                    },
                  ),
                  const SizedBox(height: 16),
                  _sectionLabel('PREDICACIONES'),
                  _navTile(
                    context,
                    icon: Icons.menu_book_rounded,
                    label: 'Temas Bíblicos',
                    selected: controller.currentHymn == null &&
                        controller.currentTab == AppTab.temas,
                    onTap: () {
                      Navigator.pop(context);
                      controller.switchTab(AppTab.temas);
                    },
                  ),
                  const SizedBox(height: 16),
                  _sectionLabel('PROYECCIÓN'),
                  _navTile(
                    context,
                    icon: Icons.collections_rounded,
                    label: 'Fondos de proyección',
                    selected: false,
                    onTap: () {
                      Navigator.pop(context);
                      onOpenProjectionSettings();
                    },
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: palette.borderSubtle)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: palette.inputBg,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: palette.borderSubtle),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.star_rounded,
                                size: 18, color: palette.gold),
                            const SizedBox(width: 8),
                            Text(
                              'Favoritos',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: palette.textPrimary,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          '${controller.favorites.length}',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                            color: palette.gold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '«Cantad al Señor cántico nuevo; cantad al Señor, toda la tierra.» — Sal. 96:1',
                    style: TextStyle(
                      fontFamily: 'serif',
                      fontStyle: FontStyle.italic,
                      fontSize: 12.5,
                      height: 1.45,
                      color: palette.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 10, bottom: 8),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11.5,
          letterSpacing: 1.4,
          fontWeight: FontWeight.w700,
          color: palette.textMuted,
        ),
      ),
    );
  }

  Widget _navTile(
    BuildContext context, {
    required IconData icon,
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: selected ? palette.goldSoft : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: selected ? palette.inputBorder : Colors.transparent,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 19,
                  color: selected ? palette.gold : palette.textSecondary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      color: selected ? palette.gold : palette.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
