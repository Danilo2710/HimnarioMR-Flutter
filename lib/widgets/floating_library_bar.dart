import 'package:material_ui/material_ui.dart';
import '../core/app_constants.dart';
import '../core/app_theme.dart';
import '../models/library_item.dart';
import '../state/app_controller.dart';

class FloatingLibraryBar extends StatelessWidget {
  const FloatingLibraryBar({
    super.key,
    required this.controller,
    required this.palette,
  });

  final AppController controller;
  final AppPalette palette;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final item = c.playingLibraryItem;
    if (c.audioContext != AudioPlaybackContext.library ||
        item == null ||
        c.currentLibraryTrackIndex < 0 ||
        c.currentLibraryTrackIndex >= item.tracks.length) {
      return const SizedBox.shrink();
    }

    // Igual que Cordova: ocultar la mini barra solo si el usuario ya esta
    // viendo el detalle del mismo album que esta sonando.
    final viewingSameDetail = c.currentHymn == null &&
        ((item.kind == LibraryKind.alabanzas &&
                c.currentTab == AppTab.alabanzas) ||
            (item.kind == LibraryKind.temas && c.currentTab == AppTab.temas)) &&
        c.libraries[item.kind]?.viewingItem?.carpeta == item.carpeta;
    if (viewingSameDetail) return const SizedBox.shrink();

    final track = item.tracks[c.currentLibraryTrackIndex];

    return SafeArea(
      top: false,
      child: Center(
        heightFactor: 1,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 620),
          margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          decoration: BoxDecoration(
            color: palette.bgCardSolid,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: palette.inputBorder),
            boxShadow: const [
              BoxShadow(
                color: Color(0x73000000),
                blurRadius: 24,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(9),
                child: Image.network(
                  item.coverUrl,
                  width: 44,
                  height: 44,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Container(
                    width: 44,
                    height: 44,
                    color: palette.goldSoft,
                    child: Icon(
                      item.kind == LibraryKind.temas
                          ? Icons.menu_book_rounded
                          : Icons.album_rounded,
                      color: palette.gold,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    c.switchTab(
                      item.kind == LibraryKind.temas
                          ? AppTab.temas
                          : AppTab.alabanzas,
                    );
                    c.openLibraryItem(item);
                  },
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        track.titulo,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: palette.textPrimary,
                        ),
                      ),
                      Text(
                        '${item.displayTitle} · ${item.displaySubtitle}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.5,
                          color: palette.gold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              IconButton(
                onPressed: c.prevLibraryTrack,
                visualDensity: VisualDensity.compact,
                icon: Icon(Icons.skip_previous_rounded,
                    color: palette.textSecondary),
              ),
              SizedBox(
                width: 36,
                height: 36,
                child: ElevatedButton(
                  onPressed: c.togglePlayPause,
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.zero,
                    shape: const CircleBorder(),
                    backgroundColor: palette.gold,
                    foregroundColor: palette.textOnGold,
                  ),
                  child: Icon(
                    c.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                    size: 20,
                  ),
                ),
              ),
              IconButton(
                onPressed: () => c.nextLibraryTrack(fromUser: true),
                visualDensity: VisualDensity.compact,
                icon: Icon(Icons.skip_next_rounded,
                    color: palette.textSecondary),
              ),
              IconButton(
                onPressed: c.stopLibraryPlayback,
                visualDensity: VisualDensity.compact,
                icon: Icon(Icons.close_rounded, color: palette.danger, size: 19),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
