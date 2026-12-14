import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:himnario_mr/core/app_constants.dart';
import 'package:himnario_mr/core/app_theme.dart';
import 'package:himnario_mr/models/hymn.dart';
import 'package:himnario_mr/models/library_item.dart';
import 'package:himnario_mr/models/projection_slide.dart';
import 'package:himnario_mr/models/update_manifest.dart';
import 'package:himnario_mr/screens/home_shell.dart';
import 'package:himnario_mr/screens/library_tab.dart';
import 'package:himnario_mr/services/hymn_audio_handler.dart';
import 'package:himnario_mr/services/ota_update_service.dart';
import 'package:himnario_mr/state/app_controller.dart';
import 'package:himnario_mr/utils/projection_builder.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Hymns data & projection tests', () {
    test('loads all 1,020 bundled hymns and 48 categories', () async {
      SharedPreferences.setMockInitialValues({});
      const ota = OtaUpdateService();
      final bundle = await ota.loadBundledOrCachedHymns();
      final categories = await ota.loadBundledCategories();

      expect(bundle.hymns.length, 1020);
      expect(bundle.dataVersion, AppConstants.bundledHymnsDataVersion);
      expect(categories.length, 48);
      expect(bundle.hymns.first.number, 1);
    });

    test('buildProjectionSlides repeats chorus after each stanza and includes cover and coda', () {
      final hymn = Hymn(
        number: 100,
        title: 'Himno de prueba',
        musicNote: 'Sol Mayor',
        author: 'Autor Test',
        content: [
          HymnContentItem(type: 'stanza', number: 1, text: 'Estrofa uno'),
          HymnContentItem(type: 'chorus', text: 'Coro principal'),
          HymnContentItem(type: 'stanza', number: 2, text: 'Estrofa dos'),
          HymnContentItem(type: 'coda', text: 'Amén final'),
        ],
      );

      final slides = buildProjectionSlides(hymn, showCover: true);
      expect(slides.map((s) => s.kind).toList(), [
        ProjectionSlideKind.cover,
        ProjectionSlideKind.stanza,
        ProjectionSlideKind.chorus,
        ProjectionSlideKind.stanza,
        ProjectionSlideKind.chorus,
        ProjectionSlideKind.coda,
      ]);
      expect(slides.first.badge, 'Himno 100');
      expect(slides.last.pillLabel, 'Final');
    });

    test('buildProjectionSlides switches active chorus for multi-chorus hymns', () {
      final hymn = Hymn(
        number: 602,
        title: 'Multi coro',
        content: [
          HymnContentItem(type: 'stanza', number: 1, text: 'E1'),
          HymnContentItem(type: 'chorus', text: 'Coro 1'),
          HymnContentItem(type: 'stanza', number: 2, text: 'E2'),
          HymnContentItem(type: 'chorus', text: 'Coro 2'),
          HymnContentItem(type: 'stanza', number: 3, text: 'E3'),
        ],
      );

      final slides = buildProjectionSlides(hymn, showCover: false);
      expect(
        slides.where((s) => s.kind == ProjectionSlideKind.chorus).map((s) => s.text).toList(),
        ['Coro 1', 'Coro 2', 'Coro 2'],
      );
    });

    test('compareVersions compares semantic versions accurately', () {
      expect(compareVersions('1.1.0', '1.1.0'), 0);
      expect(compareVersions('1.2.0', '1.1.0'), 1);
      expect(compareVersions('1.1.0', '1.1.1'), -1);
      expect(compareVersions('v2.0', '1.9.9'), 1);
    });

    test('AppController search & mobile back hierarchy', () async {
      SharedPreferences.setMockInitialValues({});
      final controller = AppController(audioHandler: HymnAudioHandler());
      await controller.initialize();
      controller.dismissSplash();

      controller.setTitleSearchQuery('602');
      expect(controller.filteredTitleHymns.any((h) => h.number == 602), isTrue);

      controller.openHymn(1);
      expect(controller.currentHymn?.number, 1);

      // Back from hymn closes hymn view without exiting
      expect(controller.handleSystemBackAttempt(), isFalse);
      expect(controller.currentHymn, isNull);

      // Switch to categories, back returns to searchTitle
      controller.switchTab(AppTab.categories);
      expect(controller.handleSystemBackAttempt(), isFalse);
      expect(controller.currentTab, AppTab.searchTitle);

      // First back on searchTitle asks confirmation, second back exits
      expect(controller.handleSystemBackAttempt(), isFalse);
      expect(controller.toastMessage, isNotNull);
      expect(controller.handleSystemBackAttempt(), isTrue);

      controller.dispose();
    });

    testWidgets('LibraryTab loading omits GitHub and detail header fits narrow screens', (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(340, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final controller = AppController(audioHandler: HymnAudioHandler());
      controller.libraries[LibraryKind.temas]!.isLoading = true;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: LibraryTab(
              kind: LibraryKind.temas,
              controller: controller,
              palette: AppPalette.dark,
            ),
          ),
        ),
      );

      expect(find.text('Cargando información...'), findsOneWidget);
      expect(find.textContaining('GitHub'), findsNothing);

      await controller.openLibraryItem(LibraryItem(
        kind: LibraryKind.temas,
        carpeta: 'Predicador Demo',
        displayTitle: 'Predicador Demo',
        displaySubtitle: 'Pastor · Perú',
        portada: 'portada.png',
        cantidadAudios: 1,
        tracksLoaded: true,
        tracks: const [
          AudioTrack(
            numero: 1,
            titulo: 'Tema 1',
            archivo: '01.mp3',
            duracion: '10:00',
            url: 'https://example.com/01.mp3',
          ),
        ],
      ));
      controller.libraries[LibraryKind.temas]!.isLoading = false;

      await tester.pump();
      expect(find.text('Reproducir temas'), findsOneWidget);
      expect(tester.takeException(), isNull);
      controller.dispose();
    });

    testWidgets('HomeShell keeps screen awake while active and updates on lifecycle', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final controller = AppController(audioHandler: HymnAudioHandler());
      controller.splashVisible = false;
      final wakeLog = <bool>[];

      await tester.pumpWidget(
        MaterialApp(
          home: HomeShell(
            controller: controller,
            onWakelockChanged: wakeLog.add,
          ),
        ),
      );
      expect(wakeLog, [true]);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      expect(wakeLog, [true]);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump();
      expect(wakeLog, [true, false]);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      expect(wakeLog, [true, false, true]);

      await tester.pumpWidget(const SizedBox.shrink());
      expect(wakeLog, [true, false, true, false]);
      expect(tester.takeException(), isNull);

      controller.dispose();
    });
  });
}
