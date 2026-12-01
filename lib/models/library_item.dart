enum LibraryKind { alabanzas, temas }

enum LibraryRepeatMode { none, all, one }

enum ContentSearchScope { all, hymns, alabanzas, temas }

class LibraryConfig {
  const LibraryConfig({
    required this.kind,
    required this.baseUrl,
    required this.apiUrl,
    required this.cacheKey,
    required this.catalogArrayKey,
    required this.tracksKey,
    required this.sectionTitle,
    required this.unitSingular,
    required this.unitPlural,
    required this.trackSingular,
    required this.backLabel,
    required this.playAllLabel,
    required this.listHeading,
    required this.matchesHeading,
    required this.searchHint,
    required this.emptyMsg,
    required this.noMatchMsg,
    required this.contactModalTitle,
    required this.contactModalDesc,
    required this.waMessage,
  });

  final LibraryKind kind;
  final String baseUrl;
  final String apiUrl;
  final String cacheKey;
  final String catalogArrayKey;
  final String tracksKey;
  final String sectionTitle;
  final String unitSingular;
  final String unitPlural;
  final String trackSingular;
  final String backLabel;
  final String playAllLabel;
  final String listHeading;
  final String matchesHeading;
  final String searchHint;
  final String emptyMsg;
  final String noMatchMsg;
  final String contactModalTitle;
  final String contactModalDesc;
  final String waMessage;

  String assetUrl(String folderName, String fileName) {
    return '$baseUrl/${Uri.encodeComponent(folderName)}/${Uri.encodeComponent(fileName)}';
  }

  static const LibraryConfig alabanzas = LibraryConfig(
    kind: LibraryKind.alabanzas,
    baseUrl: 'https://raw.githubusercontent.com/danilo2710/Himnario/main/M%C3%BAsica',
    apiUrl: 'https://api.github.com/repos/danilo2710/Himnario/contents/M%C3%BAsica',
    cacheKey: 'himnario_alabanzas_catalog_v2',
    catalogArrayKey: 'albumes',
    tracksKey: 'canciones',
    sectionTitle: 'Nuestras Alabanzas',
    unitSingular: 'álbum',
    unitPlural: 'álbumes',
    trackSingular: 'alabanza',
    backLabel: 'Álbumes',
    playAllLabel: 'Reproducir álbum',
    listHeading: 'Lista de Alabanzas',
    matchesHeading: 'Canciones encontradas en álbumes',
    searchHint: 'Buscar álbum, grupo o canción dentro de los álbumes...',
    emptyMsg: 'Aún no hay álbumes publicados en la carpeta Música del repositorio.',
    noMatchMsg: 'No se encontraron álbumes ni canciones con ese criterio.',
    contactModalTitle: 'Comparte tu Música',
    contactModalDesc:
        'Si deseas que tus músicas aparezcan en este contenido, comunícate conmigo para poder subirlas y puedas compartir con todos tu contenido musical.',
    waMessage: 'Quiero compartir las músicas de mi grupo',
  );

  static const LibraryConfig temas = LibraryConfig(
    kind: LibraryKind.temas,
    baseUrl: 'https://raw.githubusercontent.com/danilo2710/Himnario/main/Temas',
    apiUrl: 'https://api.github.com/repos/danilo2710/Himnario/contents/Temas',
    cacheKey: 'himnario_temas_catalog_v2',
    catalogArrayKey: 'predicadores',
    tracksKey: 'temas',
    sectionTitle: 'Temas Bíblicos',
    unitSingular: 'predicador',
    unitPlural: 'predicadores',
    trackSingular: 'tema',
    backLabel: 'Predicadores',
    playAllLabel: 'Reproducir temas',
    listHeading: 'Lista de Temas Bíblicos',
    matchesHeading: 'Temas bíblicos encontrados',
    searchHint: 'Buscar predicador, lugar, cargo o tema bíblico...',
    emptyMsg: 'Aún no hay predicadores publicados en la carpeta Temas del repositorio.',
    noMatchMsg: 'No se encontraron predicadores ni temas con ese criterio.',
    contactModalTitle: 'Comparte tus Prédicas',
    contactModalDesc:
        'Si deseas que tus prédicas en audio se compartan por este medio, contáctate conmigo para subirlas y así estén al alcance de todos.',
    waMessage: 'Quiero compartir mis prédicas en audio',
  );

  static LibraryConfig of(LibraryKind kind) =>
      kind == LibraryKind.temas ? temas : alabanzas;
}

class AudioTrack {
  const AudioTrack({
    required this.numero,
    required this.titulo,
    required this.archivo,
    required this.duracion,
    required this.url,
  });

  final int numero;
  final String titulo;
  final String archivo;
  final String duracion;
  final String url;

  Map<String, dynamic> toJson() => {
        'numero': numero,
        'titulo': titulo,
        'archivo': archivo,
        'duracion': duracion,
        'url': url,
      };

  static List<AudioTrack> normalizeList(
    LibraryConfig cfg,
    String folderName,
    List<dynamic>? rawList,
  ) {
    if (rawList == null) return const [];
    final tracks = <AudioTrack>[];
    for (var idx = 0; idx < rawList.length; idx++) {
      final raw = rawList[idx];
      if (raw is! Map) continue;
      final archivo = (raw['archivo'] ?? '').toString();
      if (archivo.isEmpty) continue;
      final numeroRaw = raw['numero'];
      final numero = numeroRaw is int
          ? numeroRaw
          : int.tryParse('$numeroRaw') ?? (idx + 1);
      final titulo = (raw['titulo'] ?? archivo).toString();
      final duracion = (raw['duracion'] ?? '').toString();
      final url = (raw['url']?.toString().isNotEmpty == true)
          ? raw['url'].toString()
          : cfg.assetUrl(folderName, archivo);
      tracks.add(AudioTrack(
        numero: numero,
        titulo: titulo,
        archivo: archivo,
        duracion: duracion,
        url: url,
      ));
    }
    return tracks;
  }
}

class LibraryItem {
  LibraryItem({
    required this.kind,
    required this.carpeta,
    required this.displayTitle,
    required this.displaySubtitle,
    required this.portada,
    required this.cantidadAudios,
    required this.tracks,
    required this.tracksLoaded,
    this.grupo = '',
    this.album = '',
    this.nombreCompleto = '',
    this.lugarResidencia = '',
    this.cargo = '',
    this.anio = '',
    this.genero = '',
    this.iglesia = '',
    this.descripcion = '',
  });

  final LibraryKind kind;
  final String carpeta;
  final String displayTitle;
  final String displaySubtitle;
  final String grupo;
  final String album;
  final String nombreCompleto;
  final String lugarResidencia;
  final String cargo;
  final String anio;
  final String genero;
  final String iglesia;
  final String descripcion;
  final String portada;
  final int cantidadAudios;
  List<AudioTrack> tracks;
  bool tracksLoaded;

  String get coverUrl => LibraryConfig.of(kind).assetUrl(carpeta, portada);

  int get effectiveCount =>
      tracksLoaded ? tracks.length : cantidadAudios;

  LibraryItem copyWith({
    List<AudioTrack>? tracks,
    bool? tracksLoaded,
    int? cantidadAudios,
    String? grupo,
    String? album,
    String? nombreCompleto,
    String? lugarResidencia,
    String? cargo,
    String? anio,
    String? genero,
    String? iglesia,
    String? descripcion,
    String? portada,
    String? displayTitle,
    String? displaySubtitle,
  }) {
    return LibraryItem(
      kind: kind,
      carpeta: carpeta,
      displayTitle: displayTitle ?? this.displayTitle,
      displaySubtitle: displaySubtitle ?? this.displaySubtitle,
      grupo: grupo ?? this.grupo,
      album: album ?? this.album,
      nombreCompleto: nombreCompleto ?? this.nombreCompleto,
      lugarResidencia: lugarResidencia ?? this.lugarResidencia,
      cargo: cargo ?? this.cargo,
      anio: anio ?? this.anio,
      genero: genero ?? this.genero,
      iglesia: iglesia ?? this.iglesia,
      descripcion: descripcion ?? this.descripcion,
      portada: portada ?? this.portada,
      cantidadAudios: cantidadAudios ?? this.cantidadAudios,
      tracks: tracks ?? this.tracks,
      tracksLoaded: tracksLoaded ?? this.tracksLoaded,
    );
  }

  Map<String, dynamic> toCacheJson() => {
        'carpeta': carpeta,
        'grupo': grupo,
        'album': album,
        'nombreCompleto': nombreCompleto,
        'lugarResidencia': lugarResidencia,
        'cargo': cargo,
        'anio': anio,
        'genero': genero,
        'iglesia': iglesia,
        'descripcion': descripcion,
        'portada': portada,
        'cantidadAudios': effectiveCount,
        if (tracksLoaded)
          LibraryConfig.of(kind).tracksKey:
              tracks.map((t) => t.toJson()).toList(),
      };

  static LibraryItem fromRawJson(
    LibraryKind kind,
    Map<String, dynamic>? raw, {
    String folderFallback = '',
  }) {
    final cfg = LibraryConfig.of(kind);
    final carpeta = (raw?['carpeta']?.toString().isNotEmpty == true)
        ? raw!['carpeta'].toString()
        : folderFallback;

    if (kind == LibraryKind.temas) {
      final nombre = (raw?['nombreCompleto'] ?? raw?['album'] ?? carpeta)
          .toString();
      final residencia = (raw?['lugarResidencia'] ?? '').toString();
      final cargo = (raw?['cargo'] ?? '').toString();
      final rawTracks = (raw?['temas'] ?? raw?['canciones']) as List<dynamic>?;
      final tracks = AudioTrack.normalizeList(cfg, carpeta, rawTracks);
      final countRaw = raw?['cantidadAudios'];
      final count = countRaw is int
          ? countRaw
          : int.tryParse('$countRaw') ?? tracks.length;
      final subtitleParts = [cargo, residencia]
          .where((s) => s.trim().isNotEmpty)
          .toList();
      return LibraryItem(
        kind: kind,
        carpeta: carpeta,
        nombreCompleto: nombre,
        lugarResidencia: residencia,
        cargo: cargo,
        anio: (raw?['anio'] ?? '').toString(),
        descripcion: (raw?['descripcion'] ?? '').toString(),
        portada: (raw?['portada']?.toString().isNotEmpty == true)
            ? raw!['portada'].toString()
            : 'portada.png',
        cantidadAudios: count,
        displayTitle: nombre,
        displaySubtitle:
            subtitleParts.isNotEmpty ? subtitleParts.join(' · ') : 'Predicador',
        tracks: tracks,
        tracksLoaded: rawTracks != null,
      );
    }

    final sep = carpeta.indexOf('-');
    final parsedGrupo =
        sep > 0 ? carpeta.substring(0, sep).trim() : 'Ministerio';
    final parsedAlbum =
        sep > 0 ? carpeta.substring(sep + 1).trim() : carpeta;
    final grupo = (raw?['grupo']?.toString().isNotEmpty == true)
        ? raw!['grupo'].toString()
        : parsedGrupo;
    final album = (raw?['album']?.toString().isNotEmpty == true)
        ? raw!['album'].toString()
        : parsedAlbum;
    final rawTracks = (raw?['canciones'] ?? raw?['temas']) as List<dynamic>?;
    final tracks = AudioTrack.normalizeList(cfg, carpeta, rawTracks);
    final countRaw = raw?['cantidadAudios'];
    final count = countRaw is int
        ? countRaw
        : int.tryParse('$countRaw') ?? tracks.length;

    return LibraryItem(
      kind: kind,
      carpeta: carpeta,
      grupo: grupo,
      album: album,
      anio: (raw?['anio'] ?? '').toString(),
      genero: (raw?['genero'] ?? '').toString(),
      iglesia: (raw?['iglesia'] ?? '').toString(),
      descripcion: (raw?['descripcion'] ?? '').toString(),
      portada: (raw?['portada']?.toString().isNotEmpty == true)
          ? raw!['portada'].toString()
          : 'portada.png',
      cantidadAudios: count,
      displayTitle: album,
      displaySubtitle: grupo,
      tracks: tracks,
      tracksLoaded: rawTracks != null,
    );
  }
}

class TrackSearchMatch {
  const TrackSearchMatch({required this.item, required this.track});

  final LibraryItem item;
  final AudioTrack track;
}
