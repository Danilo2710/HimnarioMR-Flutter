import 'package:material_ui/material_ui.dart';
import '../core/app_constants.dart';
import '../core/app_theme.dart';
import '../models/library_item.dart';
import '../state/app_controller.dart';

class RemoteMatchesSection extends StatelessWidget {
  const RemoteMatchesSection({
    super.key,
    required this.controller,
    required this.palette,
    required this.query,
    required this.scope,
  });

  final AppController controller;
  final AppPalette palette;
  final String query;
  final ContentSearchScope scope;

  @override
  Widget build(BuildContext context) {
    final trimmed = query.trim();
    if (trimmed.isEmpty ||
        scope == ContentSearchScope.hymns ||
        (trimmed.length < 2 && scope == ContentSearchScope.all)) {
      return const SizedBox.shrink();
    }

    final kinds = <LibraryKind>[
      if (scope == ContentSearchScope.all || scope == ContentSearchScope.alabanzas)
        LibraryKind.alabanzas,
      if (scope == ContentSearchScope.all || scope == ContentSearchScope.temas)
        LibraryKind.temas,
    ];

    final sections = <Widget>[];
    for (final kind in kinds) {
      final lib = controller.libraries[kind]!;
      final cfg = LibraryConfig.of(kind);
      final matches = lib.searchTracks(trimmed);
      if (matches.isEmpty) continue;

      sections.add(
        Padding(
          padding: const EdgeInsets.only(top: 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    kind == LibraryKind.temas
                        ? Icons.menu_book_rounded
                        : Icons.library_music_rounded,
                    size: 16,
                    color: palette.gold,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${cfg.matchesHeading.toUpperCase()} (${matches.length})',
                    style: TextStyle(
                      fontSize: 12,
                      letterSpacing: 1.2,
                      fontWeight: FontWeight.w700,
                      color: palette.gold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ...matches.map((m) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () {
                          controller.switchTab(
                            kind == LibraryKind.temas
                                ? AppTab.temas
                                : AppTab.alabanzas,
                          );
                          controller.openLibraryItem(m.item);
                          final idx = m.item.tracks.indexOf(m.track);
                          if (idx >= 0) {
                            controller.playLibraryTrack(m.item, idx);
                          }
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: palette.bgCard,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: palette.borderSubtle),
                          ),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(
                                  m.item.coverUrl,
                                  width: 42,
                                  height: 42,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) => Container(
                                    width: 42,
                                    height: 42,
                                    color: palette.goldSoft,
                                    child: Icon(
                                      kind == LibraryKind.temas
                                          ? Icons.record_voice_over
                                          : Icons.music_note,
                                      color: palette.gold,
                                      size: 20,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      m.track.titulo,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        color: palette.textPrimary,
                                        fontSize: 14,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${m.item.displayTitle} · ${m.item.displaySubtitle}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: palette.textSecondary,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                Icons.play_circle_fill_rounded,
                                color: palette.gold,
                                size: 28,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  )),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: sections,
    );
  }
}
