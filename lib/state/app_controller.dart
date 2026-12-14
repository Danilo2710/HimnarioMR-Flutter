import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/app_constants.dart';
import '../models/category.dart';
import '../models/hymn.dart';
import '../models/library_item.dart';
import '../models/update_manifest.dart';
import '../services/github_library_service.dart';
import '../services/hymn_audio_handler.dart';
import '../services/native_bridge.dart';
import '../services/ota_update_service.dart';

enum AudioPlaybackContext { none, hymn, library }

class LibraryViewState {
  LibraryViewState({
    required this.kind,
    this.items = const [],
    this.hasLoaded = false,
    this.isLoading = false,
    this.errorMessage,
    this.searchQuery = '',
    this.viewingItem,
  });

  final LibraryKind kind;
  List<LibraryItem> items;
  bool hasLoaded;
  bool isLoading;
  String? errorMessage;
  String searchQuery;
  LibraryItem? viewingItem;

  List<LibraryItem> get filteredItems {
    final q = searchQuery.trim().toLowerCase();
    if (q.isEmpty) return items;
    return items.where((it) {
      final hay = [
        it.displayTitle,
        it.displaySubtitle,
        it.carpeta,
        it.grupo,
        it.album,
        it.nombreCompleto,
        it.lugarResidencia,
        it.cargo,
        it.genero,
        it.iglesia,
        it.anio,
        ...it.tracks.map((t) => '${t.titulo} ${t.archivo}'),
      ].join(' ').toLowerCase();
      return hay.contains(q);
    }).toList(growable: false);
  }

  List<TrackSearchMatch> searchTracks(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return const [];
    final matches = <TrackSearchMatch>[];
    for (final it in items) {
      final itemMetaHit = '${it.displayTitle} ${it.displaySubtitle} ${it.lugarResidencia} ${it.cargo}'
          .toLowerCase()
          .contains(q);
      for (final track in it.tracks) {
        if (itemMetaHit ||
            '${track.titulo} ${track.archivo}'.toLowerCase().contains(q)) {
          matches.add(TrackSearchMatch(item: it, track: track));
        }
      }
    }
    return matches;
  }
}

class AppController extends ChangeNotifier {
  AppController({
    required this.audioHandler,
    GitHubLibraryService? libraryService,
    OtaUpdateService? otaService,
  })  : _libraryService = libraryService ?? const GitHubLibraryService(),
        _otaService = otaService ?? const OtaUpdateService();

  final HymnAudioHandler audioHandler;
  final GitHubLibraryService _libraryService;
  final OtaUpdateService _otaService;
  final Random _random = Random();

  // App lifecycle & preferences
  bool isInitialized = false;
  bool splashVisible = true;
  bool isDarkMode = true;
  FontSizeScale fontSizeScale = FontSizeScale.medium;

  // Navigation
  AppTab currentTab = AppTab.searchTitle;
  Hymn? currentHymn;

  // Data
  List<Hymn> allHymns = const [];
  List<HymnCategory> categories = const [];
  final Set<int> favorites = <int>{};

  // Search
  String titleSearchQuery = '';
  String contentSearchQuery = '';
  ContentSearchScope contentSearchScope = ContentSearchScope.all;
  Timer? _remoteSearchTimer;
  bool _isWarmingRemoteSearch = false;

  // Libraries
  final Map<LibraryKind, LibraryViewState> libraries = {
    LibraryKind.alabanzas: LibraryViewState(kind: LibraryKind.alabanzas),
    LibraryKind.temas: LibraryViewState(kind: LibraryKind.temas),
  };

  // Projection settings
  String projBgId = AppConstants.projectionBackgrounds.first.id;
  ProjectionTextMode projTextMode = ProjectionTextMode.auto;
  double projFontScale = 1.0;
  bool projShowCover = true;

  // Audio playback shared state
  AudioPlaybackContext audioContext = AudioPlaybackContext.none;
  bool isPlaying = false;
  bool isBuffering = false;
  Duration audioPosition = Duration.zero;
  Duration audioDuration = Duration.zero;
  bool isMuted = false;

  // Hymn audio player specifics
  int? playerHymnNumber;
  String playerHymnTitle = '';
  String playerMode = 'cantado'; // cantado | pista
  int playerOption = 1; // 1 | 2
  bool isPlayerMinimized = false;
  bool _triedHymnFallback = false;
  String? playerErrorText;
  bool canRetryOption2 = false;
  String playerStatusText = 'Listo para reproducir';

  // Library audio player specifics
  LibraryItem? playingLibraryItem;
  int currentLibraryTrackIndex = -1;
  bool albumShuffle = false;
  LibraryRepeatMode albumRepeat = LibraryRepeatMode.all;
  String? libraryErrorText;

  // OTA Update manager
  String installedVersionName = AppConstants.appVersionName;
  int installedVersionCode = AppConstants.appVersionCode;
  int activeDataVersion = AppConstants.bundledHymnsDataVersion;
  String updateStatusText =
      'Presiona para verificar si existe una nueva versión disponible.';
  bool isCheckingUpdates = false;
  PlatformRelease? pendingRelease;
  final Set<String> _dismissedVersions = <String>{};
  void Function(PlatformRelease release)? onUpdateAvailablePrompt;

  // Toast & Double-back exit
  String? toastMessage;
  Timer? _toastTimer;
  DateTime? _lastBackPress;

  StreamSubscription<Duration>? _posSub;
  bool _isDisposed = false;
  Timer? _splashTimer;
  Timer? _updateCheckTimer;
  StreamSubscription<Duration?>? _durSub;
  StreamSubscription<PlayerState>? _stateSub;

  Future<void> initialize() async {
    await _loadPreferences();
    if (_isDisposed) return;
    final bundle = await _otaService.loadBundledOrCachedHymns();
    if (_isDisposed) return;
    allHymns = bundle.hymns;
    activeDataVersion = bundle.dataVersion;
    categories = await _otaService.loadBundledCategories();
    if (_isDisposed) return;

    try {
      final info = await PackageInfo.fromPlatform();
      if (info.version.isNotEmpty) installedVersionName = info.version;
      final parsedCode = int.tryParse(info.buildNumber);
      if (parsedCode != null && parsedCode > 0) installedVersionCode = parsedCode;
    } catch (_) {}
    if (_isDisposed) return;

    _wireAudioListeners();
    isInitialized = true;
    notifyListeners();

    _splashTimer?.cancel();
    _splashTimer = Timer(const Duration(milliseconds: 1650), () {
      if (!_isDisposed && splashVisible) dismissSplash();
    });

    _updateCheckTimer?.cancel();
    _updateCheckTimer = Timer(const Duration(milliseconds: 1800), () {
      if (!_isDisposed) checkForUpdates(manual: false);
    });
  }

  void dismissSplash() {
    _splashTimer?.cancel();
    if (_isDisposed || !splashVisible) return;
    splashVisible = false;
    notifyListeners();
  }

  void _wireAudioListeners() {
    audioHandler.onSkipNextCallback = () {
      if (audioContext == AudioPlaybackContext.library) {
        nextLibraryTrack(fromUser: true);
      }
    };
    audioHandler.onSkipPreviousCallback = () {
      if (audioContext == AudioPlaybackContext.library) {
        prevLibraryTrack();
      }
    };
    audioHandler.onCompletedCallback = () {
      if (audioContext == AudioPlaybackContext.hymn) {
        isPlaying = false;
        audioPosition = audioDuration;
        playerStatusText = 'Reproducción finalizada';
        notifyListeners();
      } else if (audioContext == AudioPlaybackContext.library) {
        nextLibraryTrack(fromUser: false);
      }
    };
    audioHandler.onErrorCallback = (msg) {
      _handlePlaybackFailure();
    };

    _posSub = audioHandler.positionStream.listen((pos) {
      audioPosition = pos;
      notifyListeners();
    });

    _durSub = audioHandler.durationStream.listen((dur) {
      if (dur != null) {
        audioDuration = dur;
        notifyListeners();
      }
    });

    _stateSub = audioHandler.playerStateStream.listen((state) {
      isPlaying = state.playing;
      isBuffering = state.processingState == ProcessingState.loading ||
          state.processingState == ProcessingState.buffering;

      if (audioContext == AudioPlaybackContext.hymn && playerErrorText == null) {
        final modeLabel =
            playerMode == 'pista' ? 'Pista musical' : 'Cantado · Opción $playerOption';
        if (isBuffering) {
          playerStatusText = 'Cargando $modeLabel...';
        } else if (isPlaying) {
          playerStatusText = 'Reproduciendo · $modeLabel';
        } else if (state.processingState == ProcessingState.ready) {
          playerStatusText = 'En pausa · $modeLabel';
        }
      }
      notifyListeners();
    });
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    final savedTheme = prefs.getString(AppConstants.prefTheme);
    isDarkMode = savedTheme != 'light';

    fontSizeScale =
        FontSizeScale.fromStorage(prefs.getString(AppConstants.prefFontSize));

    final favRaw = prefs.getString(AppConstants.prefFavorites);
    if (favRaw != null && favRaw.isNotEmpty) {
      try {
        final decoded = jsonDecode(favRaw);
        if (decoded is List) {
          favorites
            ..clear()
            ..addAll(decoded.whereType<num>().map((e) => e.toInt()));
        }
      } catch (_) {}
    }

    final savedBg = prefs.getString(AppConstants.prefProjBg);
    if (savedBg != null &&
        AppConstants.projectionBackgrounds.any((b) => b.id == savedBg)) {
      projBgId = savedBg;
    }

    final savedTextMode = prefs.getString(AppConstants.prefProjTextMode);
    if (savedTextMode == 'dark') {
      projTextMode = ProjectionTextMode.dark;
    } else if (savedTextMode == 'light') {
      projTextMode = ProjectionTextMode.light;
    } else {
      projTextMode = ProjectionTextMode.auto;
    }

    final savedScale = double.tryParse(
        prefs.getString(AppConstants.prefProjFontScale) ?? '');
    if (savedScale != null && savedScale >= 0.7 && savedScale <= 1.6) {
      projFontScale = savedScale;
    }

    final savedCover = prefs.getString(AppConstants.prefProjShowCover);
    if (savedCover != null) {
      projShowCover = savedCover == 'true';
    }
  }

  Future<void> toggleTheme() async {
    isDarkMode = !isDarkMode;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      AppConstants.prefTheme,
      isDarkMode ? 'dark' : 'light',
    );
  }

  Future<void> increaseFontSize() async {
    final idx = FontSizeScale.values.indexOf(fontSizeScale);
    if (idx < FontSizeScale.values.length - 1) {
      fontSizeScale = FontSizeScale.values[idx + 1];
      notifyListeners();
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(AppConstants.prefFontSize, fontSizeScale.name);
    }
  }

  Future<void> decreaseFontSize() async {
    final idx = FontSizeScale.values.indexOf(fontSizeScale);
    if (idx > 0) {
      fontSizeScale = FontSizeScale.values[idx - 1];
      notifyListeners();
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(AppConstants.prefFontSize, fontSizeScale.name);
    }
  }

  Future<void> toggleFavorite(int hymnNumber) async {
    if (favorites.contains(hymnNumber)) {
      favorites.remove(hymnNumber);
    } else {
      favorites.add(hymnNumber);
    }
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      AppConstants.prefFavorites,
      jsonEncode(favorites.toList()),
    );
  }

  void switchTab(AppTab tab) {
    currentHymn = null;
    currentTab = tab;
    if (tab == AppTab.alabanzas) {
      ensureCatalogLoaded(LibraryKind.alabanzas);
    } else if (tab == AppTab.temas) {
      ensureCatalogLoaded(LibraryKind.temas);
    }
    notifyListeners();
  }

  void openHymn(int number) {
    final match = allHymns.where((h) => h.number == number);
    if (match.isEmpty) return;
    currentHymn = match.first;
    notifyListeners();
  }

  void closeHymn() {
    if (currentHymn == null) return;
    currentHymn = null;
    notifyListeners();
  }

  void setTitleSearchQuery(String query) {
    titleSearchQuery = query;
    notifyListeners();
    _scheduleRemoteWarmup(query, ContentSearchScope.all);
  }

  void setContentSearchQuery(String query) {
    contentSearchQuery = query;
    notifyListeners();
    _scheduleRemoteWarmup(query, contentSearchScope);
  }

  void setContentSearchScope(ContentSearchScope scope) {
    contentSearchScope = scope;
    notifyListeners();
    _scheduleRemoteWarmup(contentSearchQuery, scope);
  }

  List<Hymn> get filteredTitleHymns {
    final q = titleSearchQuery.trim();
    if (q.isEmpty) return allHymns;
    final lower = q.toLowerCase();
    return allHymns
        .where((h) => h.numberString.contains(q) || h.lowerTitle.contains(lower))
        .toList(growable: false);
  }

  List<Hymn> get filteredContentHymns {
    final q = contentSearchQuery.trim();
    if (q.isEmpty) return allHymns;
    final lower = q.toLowerCase();
    return allHymns
        .where((h) => h.lowerSearchContent.contains(lower))
        .toList(growable: false);
  }

  List<Hymn> get favoriteHymns => allHymns
      .where((h) => favorites.contains(h.number))
      .toList(growable: false);

  void _scheduleRemoteWarmup(String query, ContentSearchScope scope) {
    final trimmed = query.trim();
    if (trimmed.isEmpty ||
        scope == ContentSearchScope.hymns ||
        (trimmed.length < 2 && scope == ContentSearchScope.all)) {
      return;
    }

    final kinds = <LibraryKind>[
      if (scope == ContentSearchScope.all || scope == ContentSearchScope.alabanzas)
        LibraryKind.alabanzas,
      if (scope == ContentSearchScope.all || scope == ContentSearchScope.temas)
        LibraryKind.temas,
    ];

    final needsLoad = kinds.any((k) {
      final st = libraries[k]!;
      return !st.hasLoaded || st.items.any((it) => !it.tracksLoaded);
    });
    if (!needsLoad || _isWarmingRemoteSearch) return;

    _remoteSearchTimer?.cancel();
    _remoteSearchTimer = Timer(const Duration(milliseconds: 240), () async {
      _isWarmingRemoteSearch = true;
      try {
        for (final k in kinds) {
          await ensureCatalogLoaded(k);
          await _ensureAllTracksLoaded(k);
        }
      } finally {
        _isWarmingRemoteSearch = false;
      }
      notifyListeners();
    });
  }

  // Projection settings persistence
  ProjectionBackground get currentProjBackground =>
      AppConstants.projectionBackgrounds.firstWhere(
        (b) => b.id == projBgId,
        orElse: () => AppConstants.projectionBackgrounds.first,
      );

  bool get effectiveProjDarkTheme {
    if (projTextMode == ProjectionTextMode.light) return true;
    if (projTextMode == ProjectionTextMode.dark) return false;
    return currentProjBackground.isDarkTheme;
  }

  Future<void> setProjectionBg(String id) async {
    projBgId = id;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.prefProjBg, id);
  }

  Future<void> setProjectionTextMode(ProjectionTextMode mode) async {
    projTextMode = mode;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.prefProjTextMode, mode.name);
  }

  Future<void> changeProjectionFontScale(double delta) async {
    final next = ((projFontScale + delta) * 10).round() / 10.0;
    projFontScale = next.clamp(0.7, 1.6);
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.prefProjFontScale, '$projFontScale');
  }

  Future<void> resetProjectionFontScale() async {
    projFontScale = 1.0;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.prefProjFontScale, '1.0');
  }

  Future<void> setProjectionShowCover(bool show) async {
    projShowCover = show;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.prefProjShowCover, '$show');
  }

  // Hymn Audio Player
  Future<void> playHymnAudio(
    int number,
    String title, {
    String? mode,
    int option = 1,
    bool autoFallback = false,
  }) async {
    await NativeBridge.requestNotificationPermission();

    audioContext = AudioPlaybackContext.hymn;
    playingLibraryItem = null;
    currentLibraryTrackIndex = -1;

    playerHymnNumber = number;
    playerHymnTitle = title;
    playerMode = mode ?? playerMode;
    playerOption = option;
    _triedHymnFallback = autoFallback;
    playerErrorText = null;
    canRetryOption2 = false;
    audioPosition = Duration.zero;
    audioDuration = Duration.zero;

    final modeLabel = playerMode == 'pista'
        ? 'Pista musical'
        : 'Cantado · Opción $playerOption';
    playerStatusText = 'Cargando $modeLabel...';
    notifyListeners();

    final url = AppConstants.getHymnAudioUrl(number, playerMode, playerOption);
    try {
      await audioHandler.playUrl(
        url: url,
        title: 'Himno $number · $title',
        artist: modeLabel,
        album: 'Himnario Adventista MR',
      );
    } catch (_) {
      _handlePlaybackFailure();
    }
  }

  void _handlePlaybackFailure() {
    if (audioContext == AudioPlaybackContext.hymn && playerHymnNumber != null) {
      if (playerMode == 'cantado' && playerOption == 1 && !_triedHymnFallback) {
        playHymnAudio(
          playerHymnNumber!,
          playerHymnTitle,
          mode: 'cantado',
          option: 2,
          autoFallback: true,
        );
        return;
      }
      isPlaying = false;
      isBuffering = false;
      playerStatusText = 'Audio no disponible';
      playerErrorText = playerMode == 'pista'
          ? 'No se encontró la pista instrumental para el himno $playerHymnNumber.'
          : 'No se pudo cargar el audio cantado (Opción $playerOption) del himno $playerHymnNumber.';
      canRetryOption2 = playerMode == 'cantado' && playerOption != 2;
      notifyListeners();
    } else if (audioContext == AudioPlaybackContext.library) {
      isPlaying = false;
      isBuffering = false;
      libraryErrorText = 'No se pudo cargar este audio remoto.';
      showToast('No se pudo reproducir el audio seleccionado');
      notifyListeners();
    }
  }

  Future<void> togglePlayPause() async {
    if (isPlaying) {
      await audioHandler.pause();
    } else {
      await audioHandler.play();
    }
  }

  Future<void> seekAudio(Duration pos) async {
    await audioHandler.seek(pos);
  }

  Future<void> toggleMute() async {
    isMuted = !isMuted;
    await audioHandler.setVolume(isMuted ? 0.0 : 1.0);
    notifyListeners();
  }

  void togglePlayerMinimized() {
    isPlayerMinimized = !isPlayerMinimized;
    notifyListeners();
  }

  Future<void> closeHymnAudioPlayer() async {
    if (audioContext == AudioPlaybackContext.hymn) {
      await audioHandler.stop();
      audioContext = AudioPlaybackContext.none;
    }
    playerHymnNumber = null;
    playerErrorText = null;
    canRetryOption2 = false;
    isPlayerMinimized = false;
    audioPosition = Duration.zero;
    audioDuration = Duration.zero;
    notifyListeners();
  }

  // Libraries (Nuestras Alabanzas & Temas Biblicos)
  Future<void> ensureCatalogLoaded(
    LibraryKind kind, {
    bool forceRefresh = false,
  }) async {
    final st = libraries[kind]!;
    if (st.isLoading) return;
    if (st.hasLoaded && !forceRefresh) return;

    if (!forceRefresh && st.items.isEmpty) {
      final cached = await _libraryService.loadCachedCatalog(kind);
      if (cached.isNotEmpty) {
        st.items = cached;
        notifyListeners();
      }
    }

    st.isLoading = true;
    st.errorMessage = null;
    notifyListeners();

    try {
      final remote = await _libraryService.fetchRemoteCatalog(kind);
      st.items = remote;
      st.hasLoaded = true;
      st.isLoading = false;
      // If currently viewing item, refresh its metadata cleanly
      if (st.viewingItem != null) {
        final idx =
            remote.indexWhere((e) => e.carpeta == st.viewingItem!.carpeta);
        if (idx >= 0) {
          st.viewingItem = remote[idx];
        }
      }
    } catch (e) {
      st.isLoading = false;
      if (st.items.isNotEmpty) {
        st.hasLoaded = true;
        showToast('Mostrando catálogo guardado sin conexión');
      } else {
        st.errorMessage =
            'No se pudo cargar la información. Revisa tu conexión e inténtalo de nuevo.';
      }
    }
    notifyListeners();
  }

  Future<void> _ensureAllTracksLoaded(LibraryKind kind) async {
    final st = libraries[kind]!;
    for (var i = 0; i < st.items.length; i++) {
      final item = st.items[i];
      if (!item.tracksLoaded) {
        try {
          final detailed = await _libraryService.fetchFolderDatosAndTracks(
            kind,
            item.carpeta,
          );
          st.items[i] = item.copyWith(
            tracks: detailed.tracks,
            tracksLoaded: true,
            cantidadAudios: detailed.tracks.length,
            descripcion: item.descripcion.isNotEmpty
                ? item.descripcion
                : detailed.descripcion,
            anio: item.anio.isNotEmpty ? item.anio : detailed.anio,
            genero: item.genero.isNotEmpty ? item.genero : detailed.genero,
            iglesia: item.iglesia.isNotEmpty ? item.iglesia : detailed.iglesia,
            lugarResidencia: item.lugarResidencia.isNotEmpty
                ? item.lugarResidencia
                : detailed.lugarResidencia,
            cargo: item.cargo.isNotEmpty ? item.cargo : detailed.cargo,
          );
        } catch (_) {}
      }
    }
    await _libraryService.saveCatalogCache(kind, st.items);
  }

  void setLibrarySearchQuery(LibraryKind kind, String query) {
    libraries[kind]!.searchQuery = query;
    notifyListeners();
  }

  Future<void> openLibraryItem(LibraryItem item) async {
    final st = libraries[item.kind]!;
    st.viewingItem = item;
    notifyListeners();

    if (!item.tracksLoaded) {
      try {
        final detailed = await _libraryService.fetchFolderDatosAndTracks(
          item.kind,
          item.carpeta,
        );
        final updated = item.copyWith(
          tracks: detailed.tracks,
          tracksLoaded: true,
          cantidadAudios: detailed.tracks.length,
          descripcion: item.descripcion.isNotEmpty
              ? item.descripcion
              : detailed.descripcion,
          anio: item.anio.isNotEmpty ? item.anio : detailed.anio,
          genero: item.genero.isNotEmpty ? item.genero : detailed.genero,
          iglesia: item.iglesia.isNotEmpty ? item.iglesia : detailed.iglesia,
          lugarResidencia: item.lugarResidencia.isNotEmpty
              ? item.lugarResidencia
              : detailed.lugarResidencia,
          cargo: item.cargo.isNotEmpty ? item.cargo : detailed.cargo,
        );
        final idx = st.items.indexWhere((e) => e.carpeta == item.carpeta);
        if (idx >= 0) st.items[idx] = updated;
        st.viewingItem = updated;
        await _libraryService.saveCatalogCache(item.kind, st.items);
        notifyListeners();
      } catch (_) {}
    }
  }

  void closeLibraryDetail(LibraryKind kind) {
    libraries[kind]!.viewingItem = null;
    notifyListeners();
  }

  Future<void> playLibraryTrack(LibraryItem item, int index) async {
    if (index < 0 || index >= item.tracks.length) return;
    await NativeBridge.requestNotificationPermission();

    audioContext = AudioPlaybackContext.library;
    playerHymnNumber = null;
    playerErrorText = null;
    libraryErrorText = null;
    playingLibraryItem = item;
    currentLibraryTrackIndex = index;
    audioPosition = Duration.zero;
    audioDuration = Duration.zero;
    notifyListeners();

    final track = item.tracks[index];
    final hasMultiple = item.tracks.length > 1;
    try {
      await audioHandler.playUrl(
        url: track.url,
        title: track.titulo,
        artist: '${item.displayTitle} · ${item.displaySubtitle}',
        album: item.displayTitle,
        artUri: item.coverUrl,
        hasPrev: hasMultiple,
        hasNext: hasMultiple,
      );
    } catch (_) {
      _handlePlaybackFailure();
    }
  }

  void toggleLibraryShuffle() {
    albumShuffle = !albumShuffle;
    notifyListeners();
  }

  void cycleLibraryRepeat() {
    switch (albumRepeat) {
      case LibraryRepeatMode.all:
        albumRepeat = LibraryRepeatMode.one;
      case LibraryRepeatMode.one:
        albumRepeat = LibraryRepeatMode.none;
      case LibraryRepeatMode.none:
        albumRepeat = LibraryRepeatMode.all;
    }
    notifyListeners();
  }

  Future<void> nextLibraryTrack({bool fromUser = false}) async {
    final item = playingLibraryItem;
    if (item == null || item.tracks.isEmpty) return;

    if (!fromUser && albumRepeat == LibraryRepeatMode.one) {
      await playLibraryTrack(item, currentLibraryTrackIndex);
      return;
    }

    int nextIdx;
    if (albumShuffle && item.tracks.length > 1) {
      do {
        nextIdx = _random.nextInt(item.tracks.length);
      } while (nextIdx == currentLibraryTrackIndex);
    } else {
      nextIdx = currentLibraryTrackIndex + 1;
      if (nextIdx >= item.tracks.length) {
        if (albumRepeat == LibraryRepeatMode.all || fromUser) {
          nextIdx = 0;
        } else {
          isPlaying = false;
          notifyListeners();
          return;
        }
      }
    }
    await playLibraryTrack(item, nextIdx);
  }

  Future<void> prevLibraryTrack() async {
    final item = playingLibraryItem;
    if (item == null || item.tracks.isEmpty) return;
    if (audioPosition.inSeconds > 4) {
      await seekAudio(Duration.zero);
      return;
    }
    var prevIdx = currentLibraryTrackIndex - 1;
    if (prevIdx < 0) prevIdx = item.tracks.length - 1;
    await playLibraryTrack(item, prevIdx);
  }

  Future<void> stopLibraryPlayback() async {
    if (audioContext == AudioPlaybackContext.library) {
      await audioHandler.stop();
      audioContext = AudioPlaybackContext.none;
    }
    playingLibraryItem = null;
    currentLibraryTrackIndex = -1;
    audioPosition = Duration.zero;
    audioDuration = Duration.zero;
    notifyListeners();
  }

  Future<void> downloadTrack(AudioTrack track, LibraryItem item) async {
    final safeName = '${item.displayTitle} - ${track.titulo}.mp3'
        .replaceAll(RegExp(r'[\\/?%*:|"<>]'), '_');
    showToast('Descargando "$safeName"...');
    final started = await NativeBridge.downloadAudioFile(
      url: track.url,
      filename: safeName,
      title: track.titulo,
    );
    if (!started) {
      showToast('Descarga iniciada en segundo plano');
    }
  }

  // OTA Updates
  Future<void> checkForUpdates({bool manual = false}) async {
    if (_isDisposed || isCheckingUpdates) return;
    isCheckingUpdates = true;
    if (manual) {
      updateStatusText = 'Consultando actualizaciones en línea...';
    }
    notifyListeners();

    final isIos = !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;
    final outcome = await _otaService.checkForUpdates(
      currentDataVersion: activeDataVersion,
      installedVersionName: installedVersionName,
      installedVersionCode: installedVersionCode,
      isIos: isIos,
    );
    if (_isDisposed) return;

    isCheckingUpdates = false;

    if (outcome.errorMessage != null) {
      updateStatusText =
          'No se pudo verificar actualizaciones (revisa tu conexión a internet).';
      if (manual) {
        showToast('No se pudo conectar para verificar actualizaciones');
      }
      notifyListeners();
      return;
    }

    if (outcome.updatedHymns != null && outcome.newDataVersion != null) {
      allHymns = outcome.updatedHymns!;
      activeDataVersion = outcome.newDataVersion!;
      if (currentHymn != null) {
        final refreshed = allHymns.where((h) => h.number == currentHymn!.number);
        if (refreshed.isNotEmpty) currentHymn = refreshed.first;
      }
      updateStatusText =
          'Letras actualizadas automáticamente a Rev. $activeDataVersion.';
      showToast('Himnario actualizado automáticamente (Rev. $activeDataVersion)');
    }

    final rel = outcome.availableRelease;
    if (rel != null) {
      pendingRelease = rel;
      updateStatusText = 'Nueva versión v${rel.versionName} disponible.';
      notifyListeners();
      if (manual ||
          rel.forceUpdate ||
          !_dismissedVersions.contains(rel.versionName)) {
        onUpdateAvailablePrompt?.call(rel);
      }
      return;
    }

    updateStatusText =
        'Estás al día (App v$installedVersionName · Letras Rev. $activeDataVersion).';
    if (manual) {
      showToast('Ya tienes la versión más reciente.');
    }
    notifyListeners();
  }

  void dismissUpdateVersion(String versionName) {
    _dismissedVersions.add(versionName);
  }

  // Mobile Back button flow
  bool handleSystemBackAttempt() {
    if (splashVisible) {
      dismissSplash();
      return false;
    }
    if (currentHymn != null) {
      closeHymn();
      return false;
    }
    if (currentTab == AppTab.alabanzas || currentTab == AppTab.temas) {
      final kind = currentTab == AppTab.temas
          ? LibraryKind.temas
          : LibraryKind.alabanzas;
      if (libraries[kind]!.viewingItem != null) {
        closeLibraryDetail(kind);
        return false;
      }
    }
    if (currentTab != AppTab.searchTitle) {
      switchTab(AppTab.searchTitle);
      return false;
    }
    final now = DateTime.now();
    if (_lastBackPress != null &&
        now.difference(_lastBackPress!).inMilliseconds < 2200) {
      return true; // exit app cleanly
    }
    _lastBackPress = now;
    showToast('Presiona atrás otra vez para salir de la aplicación');
    return false;
  }

  void showToast(String message) {
    toastMessage = message;
    _toastTimer?.cancel();
    _toastTimer = Timer(const Duration(milliseconds: 3200), () {
      toastMessage = null;
      notifyListeners();
    });
    notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    _splashTimer?.cancel();
    _updateCheckTimer?.cancel();
    _remoteSearchTimer?.cancel();
    _toastTimer?.cancel();
    _posSub?.cancel();
    _durSub?.cancel();
    _stateSub?.cancel();
    super.dispose();
  }
}
