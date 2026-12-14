import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import '../core/app_constants.dart';
import '../core/app_theme.dart';
import '../models/library_item.dart';
import '../state/app_controller.dart';
import '../widgets/app_drawer.dart';
import '../widgets/background_canvas.dart';
import '../widgets/floating_hymn_player.dart';
import '../widgets/floating_library_bar.dart';
import '../widgets/projection_dialog.dart';
import '../widgets/projection_settings_dialog.dart';
import '../widgets/splash_screen.dart';
import '../widgets/update_dialog.dart';
import 'categories_tab.dart';
import 'favorites_tab.dart';
import 'hymn_detail_view.dart';
import 'info_tab.dart';
import 'library_tab.dart';
import 'search_tab.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.controller,
    this.onWakelockChanged,
  });

  final AppController controller;
  final ValueChanged<bool>? onWakelockChanged;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> with WidgetsBindingObserver {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  bool? _isScreenAwake;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _syncScreenAwake(true);
    widget.controller.onUpdateAvailablePrompt = (rel) {
      if (!mounted) return;
      final palette =
          widget.controller.isDarkMode ? AppPalette.dark : AppPalette.light;
      showDialog(
        context: context,
        barrierDismissible: !rel.forceUpdate,
        builder: (_) => UpdateDialog(
          release: rel,
          controller: widget.controller,
          palette: palette,
        ),
      );
    };
  }

  void _syncScreenAwake(bool keepOn) {
    if (_isScreenAwake == keepOn) return;
    _isScreenAwake = keepOn;
    widget.onWakelockChanged?.call(keepOn);
    WakelockPlus.toggle(enable: keepOn).catchError((_) {});
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        _syncScreenAwake(true);
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
      case AppLifecycleState.hidden:
        _syncScreenAwake(false);
      case AppLifecycleState.inactive:
        break;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _syncScreenAwake(false);
    super.dispose();
  }

  void _openProjectionSettings(AppPalette palette) {
    showDialog(
      context: context,
      builder: (_) => ProjectionSettingsDialog(
        controller: widget.controller,
        palette: palette,
      ),
    );
  }

  void _openProjection(AppPalette palette) {
    final hymn = widget.controller.currentHymn;
    if (hymn == null) return;
    showDialog(
      context: context,
      useSafeArea: false,
      builder: (_) => ProjectionDialog(
        hymn: hymn,
        controller: widget.controller,
        palette: palette,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final c = widget.controller;
        final p = c.isDarkMode ? AppPalette.dark : AppPalette.light;
        final isViewingHymn = c.currentHymn != null;

        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) {
            if (didPop) return;
            if (_scaffoldKey.currentState?.isDrawerOpen == true) {
              _scaffoldKey.currentState?.closeDrawer();
              return;
            }
            if (c.handleSystemBackAttempt()) {
              SystemNavigator.pop();
            }
          },
          child: Stack(
            children: [
              Scaffold(
                key: _scaffoldKey,
                backgroundColor: p.bgPrimary,
                drawer: AppDrawer(
                  controller: c,
                  palette: p,
                  onOpenProjectionSettings: () => _openProjectionSettings(p),
                ),
                appBar: AppBar(
                  backgroundColor: p.bgHeader,
                  elevation: 0,
                  scrolledUnderElevation: 0,
                  surfaceTintColor: Colors.transparent,
                  shape: Border(
                    bottom: BorderSide(color: p.inputBorder),
                  ),
                  leading: IconButton(
                    onPressed: () => _scaffoldKey.currentState?.openDrawer(),
                    tooltip: 'Abrir menú',
                    icon: Icon(Icons.menu_rounded, color: p.textPrimary),
                  ),
                  titleSpacing: 4,
                  title: Row(
                    children: [
                      Icon(Icons.menu_book_rounded, color: p.gold, size: 22),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Himnario Adventista',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: 'serif',
                                fontWeight: FontWeight.w700,
                                fontSize: 16.5,
                                color: p.textPrimary,
                              ),
                            ),
                            Text(
                              'Movimiento de Reforma',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: p.gold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  actions: [
                    if (isViewingHymn)
                      Padding(
                        padding: const EdgeInsets.only(right: 4),
                        child: OutlinedButton.icon(
                          onPressed: () => _openProjection(p),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: p.textPrimary,
                            backgroundColor: p.goldSoft,
                            side: BorderSide(color: p.inputBorder),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            minimumSize: Size.zero,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                          icon: Icon(Icons.tv_rounded, size: 16, color: p.gold),
                          label: const Text(
                            'Proyectar',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    IconButton(
                      onPressed: c.toggleTheme,
                      tooltip: 'Cambiar tema',
                      icon: Icon(
                        c.isDarkMode
                            ? Icons.dark_mode_rounded
                            : Icons.light_mode_rounded,
                        color: p.gold,
                      ),
                    ),
                    const SizedBox(width: 4),
                  ],
                ),
                body: Stack(
                  children: [
                    Positioned.fill(
                      child: BackgroundCanvas(
                        palette: p,
                        assetPath: isViewingHymn
                            ? 'assets/images/himno.jpg'
                            : 'assets/images/buscador.jpg',
                        isHymnView: isViewingHymn,
                        child: isViewingHymn
                            ? HymnDetailView(
                                hymn: c.currentHymn!,
                                controller: c,
                                palette: p,
                              )
                            : _buildActiveTab(c, p),
                      ),
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: c.audioContext == AudioPlaybackContext.hymn
                          ? FloatingHymnPlayer(controller: c, palette: p)
                          : FloatingLibraryBar(controller: c, palette: p),
                    ),
                    if (c.toastMessage != null)
                      Positioned(
                        top: 12,
                        left: 16,
                        right: 16,
                        child: Center(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 9,
                            ),
                            decoration: BoxDecoration(
                              color: p.bgCardSolid,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(color: p.gold),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x73000000),
                                  blurRadius: 20,
                                  offset: Offset(0, 6),
                                ),
                              ],
                            ),
                            child: Text(
                              c.toastMessage!,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: p.textPrimary,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              if (c.splashVisible)
                SplashScreen(
                  visible: c.splashVisible,
                  onTapDismiss: c.dismissSplash,
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildActiveTab(AppController c, AppPalette p) {
    switch (c.currentTab) {
      case AppTab.searchTitle:
        return SearchTab(
          controller: c,
          palette: p,
          isContentMode: false,
        );
      case AppTab.searchContent:
        return SearchTab(
          controller: c,
          palette: p,
          isContentMode: true,
        );
      case AppTab.categories:
        return CategoriesTab(controller: c, palette: p);
      case AppTab.favorites:
        return FavoritesTab(controller: c, palette: p);
      case AppTab.alabanzas:
        return LibraryTab(
          kind: LibraryKind.alabanzas,
          controller: c,
          palette: p,
        );
      case AppTab.temas:
        return LibraryTab(
          kind: LibraryKind.temas,
          controller: c,
          palette: p,
        );
      case AppTab.info:
        return InfoTab(controller: c, palette: p);
    }
  }
}
