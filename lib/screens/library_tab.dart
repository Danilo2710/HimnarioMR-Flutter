import 'package:material_ui/material_ui.dart';
import '../core/app_constants.dart';
import '../core/app_theme.dart';
import '../models/library_item.dart';
import '../state/app_controller.dart';
import '../widgets/contact_whatsapp_dialog.dart';

class LibraryTab extends StatefulWidget {
  const LibraryTab({
    super.key,
    required this.kind,
    required this.controller,
    required this.palette,
  });

  final LibraryKind kind;
  final AppController controller;
  final AppPalette palette;

  @override
  State<LibraryTab> createState() => _LibraryTabState();
}

class _LibraryTabState extends State<LibraryTab> {
  late final TextEditingController _searchController;
  double? _dragSeconds;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: widget.controller.libraries[widget.kind]!.searchQuery,
    );
  }

  @override
  void didUpdateWidget(covariant LibraryTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    final desired = widget.controller.libraries[widget.kind]!.searchQuery;
    if (_searchController.text != desired) {
      _searchController.value = TextEditingValue(
        text: desired,
        selection: TextSelection.collapsed(offset: desired.length),
      );
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (_, _) {
        final c = widget.controller;
        final p = widget.palette;
        final lib = c.libraries[widget.kind]!;
        final cfg = LibraryConfig.of(widget.kind);

        if (lib.viewingItem != null) {
          return _buildDetailPanel(c, p, cfg, lib.viewingItem!);
        }
        return _buildCatalogPanel(c, p, cfg, lib);
      },
    );
  }

  Widget _buildCatalogPanel(
    AppController c,
    AppPalette p,
    LibraryConfig cfg,
    LibraryViewState lib,
  ) {
    final filtered = lib.filteredItems;
    final q = lib.searchQuery.trim();
    final trackMatches = q.isNotEmpty ? lib.searchTracks(q) : const <TrackSearchMatch>[];
    final hasBottomBar = c.audioContext == AudioPlaybackContext.hymn ||
        c.audioContext == AudioPlaybackContext.library;

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    border: Border(bottom: BorderSide(color: p.inputBorder)),
                  ),
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 10,
                    runSpacing: 8,
                    children: [
                      Text(
                        cfg.sectionTitle,
                        style: TextStyle(
                          fontFamily: 'serif',
                          fontSize: 22 * c.fontSizeScale.factor,
                          fontWeight: FontWeight.w700,
                          color: p.textPrimary,
                        ),
                      ),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: p.goldSoft,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              '${filtered.length} ${filtered.length == 1 ? cfg.unitSingular : cfg.unitPlural}',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: p.gold,
                              ),
                            ),
                          ),
                          InkWell(
                            onTap: () => showDialog(
                              context: context,
                              builder: (_) => ContactWhatsappDialog(
                                kind: widget.kind,
                                palette: p,
                              ),
                            ),
                            borderRadius: BorderRadius.circular(999),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 11,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0x2125D366),
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: const Color(0x7325D366),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.chat_rounded,
                                    size: 14,
                                    color: Color(0xFF4ADE80),
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    'Contáctame',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: p.isDark
                                          ? const Color(0xFF4ADE80)
                                          : const Color(0xFF15803D),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        onChanged: (v) =>
                            c.setLibrarySearchQuery(widget.kind, v),
                        style: TextStyle(color: p.textPrimary, fontSize: 14.5),
                        decoration: InputDecoration(
                          hintText: cfg.searchHint,
                          hintStyle: TextStyle(color: p.textMuted, fontSize: 13.5),
                          filled: true,
                          fillColor: p.inputBg,
                          prefixIcon:
                              Icon(Icons.search_rounded, color: p.textMuted),
                          suffixIcon: q.isNotEmpty
                              ? IconButton(
                                  onPressed: () {
                                    _searchController.clear();
                                    c.setLibrarySearchQuery(widget.kind, '');
                                  },
                                  icon: Icon(Icons.close_rounded,
                                      color: p.textMuted),
                                )
                              : null,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 12,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(11),
                            borderSide: BorderSide(color: p.borderSubtle),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(11),
                            borderSide: BorderSide(color: p.borderSubtle),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(11),
                            borderSide: BorderSide(color: p.gold),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      height: 48,
                      child: OutlinedButton.icon(
                        onPressed: lib.isLoading
                            ? null
                            : () => c.ensureCatalogLoaded(
                                  widget.kind,
                                  forceRefresh: true,
                                ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: p.textPrimary,
                          backgroundColor: p.inputBg,
                          side: BorderSide(color: p.borderSubtle),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(11),
                          ),
                        ),
                        icon: lib.isLoading
                            ? SizedBox(
                                width: 15,
                                height: 15,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: p.gold,
                                ),
                              )
                            : Icon(Icons.sync_rounded, color: p.gold, size: 18),
                        label: const Text('Actualizar'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        if (lib.isLoading && lib.items.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(color: p.gold),
                  const SizedBox(height: 12),
                  Text(
                    'Cargando información...',
                    style: TextStyle(color: p.textSecondary),
                  ),
                ],
              ),
            ),
          )
        else if (lib.errorMessage != null && lib.items.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.wifi_off_rounded, size: 42, color: p.danger),
                    const SizedBox(height: 10),
                    Text(
                      lib.errorMessage!,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: p.textSecondary),
                    ),
                    const SizedBox(height: 14),
                    ElevatedButton.icon(
                      onPressed: () => c.ensureCatalogLoaded(
                        widget.kind,
                        forceRefresh: true,
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: p.gold,
                        foregroundColor: p.textOnGold,
                      ),
                      icon: const Icon(Icons.refresh_rounded, size: 18),
                      label: const Text('Reintentar'),
                    ),
                  ],
                ),
              ),
            ),
          )
        else if (filtered.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  lib.items.isEmpty ? cfg.emptyMsg : cfg.noMatchMsg,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: p.textSecondary, fontSize: 15),
                ),
              ),
            ),
          )
        else ...[
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 220,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.72,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, idx) {
                  final item = filtered[idx];
                  final count = item.effectiveCount;
                  return InkWell(
                    onTap: () => c.openLibraryItem(item),
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      decoration: BoxDecoration(
                        color: p.bgCard,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: p.borderSubtle),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                Image.network(
                                  item.coverUrl,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) => Container(
                                    color: p.goldSoft,
                                    child: Icon(
                                      widget.kind == LibraryKind.temas
                                          ? Icons.menu_book_rounded
                                          : Icons.music_note_rounded,
                                      size: 40,
                                      color: p.gold,
                                    ),
                                  ),
                                ),
                                if (count > 0)
                                  Positioned(
                                    top: 8,
                                    right: 8,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xC20B1120),
                                        borderRadius:
                                            BorderRadius.circular(999),
                                        border: Border.all(
                                          color: const Color(0x66D4A853),
                                        ),
                                      ),
                                      child: Text(
                                        '$count',
                                        style: const TextStyle(
                                          color: Color(0xFFE2BC6B),
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(10),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.displayTitle,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontFamily: 'serif',
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14,
                                    color: p.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  item.displaySubtitle,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: p.textSecondary,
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
                childCount: filtered.length,
              ),
            ),
          ),
          if (trackMatches.isNotEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  16,
                  20,
                  16,
                  hasBottomBar ? 140 : 28,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${cfg.matchesHeading.toUpperCase()} (${trackMatches.length})',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.2,
                        color: p.gold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...trackMatches.map((m) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: InkWell(
                            onTap: () {
                              c.openLibraryItem(m.item);
                              final idx = m.item.tracks.indexOf(m.track);
                              if (idx >= 0) {
                                c.playLibraryTrack(m.item, idx);
                              }
                            },
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: p.bgCard,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: p.borderSubtle),
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.play_arrow_rounded, color: p.gold),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          m.track.titulo,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontWeight: FontWeight.w600,
                                            color: p.textPrimary,
                                          ),
                                        ),
                                        Text(
                                          m.item.displayTitle,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: p.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        )),
                  ],
                ),
              ),
            )
          else
            SliverToBoxAdapter(
              child: SizedBox(height: hasBottomBar ? 140 : 28),
            ),
        ],
      ],
    );
  }

  Widget _buildDetailPanel(
    AppController c,
    AppPalette p,
    LibraryConfig cfg,
    LibraryItem item,
  ) {
    final isThisPlaying = c.audioContext == AudioPlaybackContext.library &&
        c.playingLibraryItem?.carpeta == item.carpeta &&
        c.currentLibraryTrackIndex >= 0 &&
        c.currentLibraryTrackIndex < item.tracks.length;

    final currentTrack =
        isThisPlaying ? item.tracks[c.currentLibraryTrackIndex] : null;

    final durSec = c.audioDuration.inSeconds > 0
        ? c.audioDuration.inSeconds.toDouble()
        : 1.0;
    final posSec = (_dragSeconds ?? c.audioPosition.inSeconds.toDouble())
        .clamp(0.0, durSec);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 40),
      children: [
        // Hero Header Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: p.bgCard,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: p.inputBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => c.closeLibraryDetail(widget.kind),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: p.textPrimary,
                      backgroundColor: p.inputBg,
                      side: BorderSide(color: p.borderSubtle),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    icon: const Icon(Icons.arrow_back_rounded, size: 17),
                    label: Text(
                      cfg.backLabel,
                      style: const TextStyle(fontSize: 13),
                    ),
                  ),
                  if (item.tracks.isNotEmpty)
                    ElevatedButton.icon(
                      onPressed: () => c.playLibraryTrack(item, 0),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: p.gold,
                        foregroundColor: p.textOnGold,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      icon: const Icon(Icons.play_arrow_rounded, size: 18),
                      label: Text(
                        cfg.playAllLabel,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Image.network(
                      item.coverUrl,
                      width: 105,
                      height: 105,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Container(
                        width: 105,
                        height: 105,
                        color: p.goldSoft,
                        child: Icon(
                          widget.kind == LibraryKind.temas
                              ? Icons.menu_book_rounded
                              : Icons.album_rounded,
                          size: 44,
                          color: p.gold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.displayTitle,
                          style: TextStyle(
                            fontFamily: 'serif',
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: p.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item.displaySubtitle,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: p.gold,
                            fontSize: 13.5,
                          ),
                        ),
                        if (item.descripcion.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(
                            item.descripcion,
                            style: TextStyle(
                              fontSize: 12.5,
                              color: p.textSecondary,
                              height: 1.4,
                            ),
                          ),
                        ],
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            if (item.anio.isNotEmpty) _metaChip(p, item.anio),
                            if (item.genero.isNotEmpty)
                              _metaChip(p, item.genero),
                            if (item.iglesia.isNotEmpty)
                              _metaChip(p, item.iglesia),
                            _metaChip(
                              p,
                              '${item.tracks.length} ${item.tracks.length == 1 ? cfg.trackSingular : '${cfg.trackSingular}s'}',
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (currentTrack != null) ...[
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: p.inputBg,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: p.inputBorder),
                  ),
                  child: Column(
                    children: [
                      Text(
                        currentTrack.titulo,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                          color: p.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        c.isBuffering
                            ? 'Cargando audio...'
                            : (c.isPlaying ? 'Reproduciendo' : 'En pausa'),
                        style: TextStyle(fontSize: 12, color: p.gold),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Text(
                            AppConstants.formatDuration(
                              Duration(seconds: posSec.round()),
                            ),
                            style: TextStyle(
                              fontSize: 11.5,
                              color: p.textSecondary,
                            ),
                          ),
                          Expanded(
                            child: Slider(
                              min: 0,
                              max: durSec,
                              value: posSec,
                              onChanged: (v) =>
                                  setState(() => _dragSeconds = v),
                              onChangeEnd: (v) async {
                                await c.seekAudio(Duration(seconds: v.round()));
                                if (mounted) {
                                  setState(() => _dragSeconds = null);
                                }
                              },
                            ),
                          ),
                          Text(
                            AppConstants.formatDuration(c.audioDuration),
                            style: TextStyle(
                              fontSize: 11.5,
                              color: p.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          IconButton(
                            onPressed: c.toggleLibraryShuffle,
                            tooltip: 'Aleatorio',
                            icon: Icon(
                              Icons.shuffle_rounded,
                              color: c.albumShuffle ? p.gold : p.textMuted,
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            onPressed: c.prevLibraryTrack,
                            tooltip: 'Anterior',
                            icon: Icon(Icons.skip_previous_rounded,
                                size: 28, color: p.textPrimary),
                          ),
                          const SizedBox(width: 10),
                          SizedBox(
                            width: 52,
                            height: 52,
                            child: ElevatedButton(
                              onPressed: c.togglePlayPause,
                              style: ElevatedButton.styleFrom(
                                padding: EdgeInsets.zero,
                                shape: const CircleBorder(),
                                backgroundColor: p.gold,
                                foregroundColor: p.textOnGold,
                              ),
                              child: c.isBuffering
                                  ? SizedBox(
                                      width: 22,
                                      height: 22,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.2,
                                        color: p.textOnGold,
                                      ),
                                    )
                                  : Icon(
                                      c.isPlaying
                                          ? Icons.pause_rounded
                                          : Icons.play_arrow_rounded,
                                      size: 28,
                                    ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          IconButton(
                            onPressed: () => c.nextLibraryTrack(fromUser: true),
                            tooltip: 'Siguiente',
                            icon: Icon(Icons.skip_next_rounded,
                                size: 28, color: p.textPrimary),
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            onPressed: c.cycleLibraryRepeat,
                            tooltip: 'Repetir',
                            icon: Icon(
                              c.albumRepeat == LibraryRepeatMode.one
                                  ? Icons.repeat_one_rounded
                                  : Icons.repeat_rounded,
                              color: c.albumRepeat != LibraryRepeatMode.none
                                  ? p.gold
                                  : p.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 18),
        Text(
          cfg.listHeading.toUpperCase(),
          style: TextStyle(
            fontSize: 12,
            letterSpacing: 1.4,
            fontWeight: FontWeight.w700,
            color: p.textSecondary,
          ),
        ),
        const SizedBox(height: 10),
        if (!item.tracksLoaded)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 28),
            child: Center(child: CircularProgressIndicator(color: p.gold)),
          )
        else if (item.tracks.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 28),
            child: Center(
              child: Text(
                'No hay archivos MP3 en esta carpeta.',
                style: TextStyle(color: p.textSecondary),
              ),
            ),
          )
        else
          ...List.generate(item.tracks.length, (idx) {
            final track = item.tracks[idx];
            final activeTrack =
                isThisPlaying && c.currentLibraryTrackIndex == idx;
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: activeTrack ? p.goldSoft : p.bgCard,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: activeTrack ? p.gold : p.borderSubtle,
                ),
              ),
              child: InkWell(
                onTap: () => c.playLibraryTrack(item, idx),
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 28,
                        child: Text(
                          '${track.numero}',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'serif',
                            fontWeight: FontWeight.w700,
                            color: p.gold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              track.titulo,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 14.5,
                                color: p.textPrimary,
                              ),
                            ),
                            if (track.duracion.isNotEmpty)
                              Text(
                                track.duracion,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: p.textMuted,
                                ),
                              ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => c.downloadTrack(track, item),
                        tooltip: 'Descargar MP3',
                        icon: Icon(
                          Icons.download_rounded,
                          color: p.textSecondary,
                          size: 20,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
      ],
    );
  }

  Widget _metaChip(AppPalette p, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: p.inputBg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: p.borderSubtle),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: 11.5, color: p.textSecondary),
      ),
    );
  }
}
