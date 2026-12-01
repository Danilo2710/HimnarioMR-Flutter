import 'package:material_ui/material_ui.dart';
import '../core/app_theme.dart';
import '../models/hymn.dart';
import '../models/library_item.dart';
import '../state/app_controller.dart';
import '../widgets/hymn_list_tile.dart';
import '../widgets/remote_matches_section.dart';

class SearchTab extends StatefulWidget {
  const SearchTab({
    super.key,
    required this.controller,
    required this.palette,
    required this.isContentMode,
  });

  final AppController controller;
  final AppPalette palette;
  final bool isContentMode;

  @override
  State<SearchTab> createState() => _SearchTabState();
}

class _SearchTabState extends State<SearchTab> {
  late final TextEditingController _textController;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController(
      text: widget.isContentMode
          ? widget.controller.contentSearchQuery
          : widget.controller.titleSearchQuery,
    );
  }

  @override
  void didUpdateWidget(covariant SearchTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    final desired = widget.isContentMode
        ? widget.controller.contentSearchQuery
        : widget.controller.titleSearchQuery;
    if (_textController.text != desired) {
      _textController.value = TextEditingValue(
        text: desired,
        selection: TextSelection.collapsed(offset: desired.length),
      );
    }
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _onChanged(String val) {
    if (widget.isContentMode) {
      widget.controller.setContentSearchQuery(val);
    } else {
      widget.controller.setTitleSearchQuery(val);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final p = widget.palette;
    final scale = c.fontSizeScale.factor;

    final query = widget.isContentMode ? c.contentSearchQuery : c.titleSearchQuery;
    final scope = widget.isContentMode
        ? c.contentSearchScope
        : ContentSearchScope.all;
    final List<Hymn> hymns =
        widget.isContentMode ? c.filteredContentHymns : c.filteredTitleHymns;
    final hideHymns = widget.isContentMode &&
        (scope == ContentSearchScope.alabanzas ||
            scope == ContentSearchScope.temas);

    final hasBottomBar = c.audioContext == AudioPlaybackContext.hymn ||
        c.audioContext == AudioPlaybackContext.library;

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: p.inputBorder),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          widget.isContentMode
                              ? 'Buscar en el Contenido'
                              : 'Índice de Himnos',
                          style: TextStyle(
                            fontFamily: 'serif',
                            fontSize: 22 * scale,
                            fontWeight: FontWeight.w700,
                            color: p.textPrimary,
                          ),
                        ),
                      ),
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
                          '${hymns.length} ${hymns.length == 1 ? 'himno' : 'himnos'}',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: p.gold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _textController,
                  onChanged: _onChanged,
                  style: TextStyle(color: p.textPrimary, fontSize: 15 * scale),
                  decoration: InputDecoration(
                    hintText: widget.isContentMode
                        ? 'Buscar en himnos, canciones de álbumes o temas bíblicos...'
                        : 'Buscar por número, título, canción o tema...',
                    hintStyle: TextStyle(color: p.textMuted),
                    filled: true,
                    fillColor: p.inputBg,
                    prefixIcon: Icon(Icons.search_rounded, color: p.textMuted),
                    suffixIcon: query.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _textController.clear();
                              _onChanged('');
                            },
                            icon: Icon(Icons.close_rounded, color: p.textMuted),
                          )
                        : null,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 14,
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
                      borderSide: BorderSide(color: p.gold, width: 1.5),
                    ),
                  ),
                ),
                if (widget.isContentMode) ...[
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _scopePill('Todo', ContentSearchScope.all),
                      _scopePill('Himnos', ContentSearchScope.hymns),
                      _scopePill('Alabanzas', ContentSearchScope.alabanzas),
                      _scopePill('Temas Bíblicos', ContentSearchScope.temas),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
        if (!hideHymns && hymns.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
              child: Center(
                child: Text(
                  'No se encontraron himnos',
                  style: TextStyle(
                    color: p.textSecondary,
                    fontSize: 15.5,
                  ),
                ),
              ),
            ),
          )
        else if (!hideHymns)
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverList.separated(
              itemCount: hymns.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (_, idx) {
                final hymn = hymns[idx];
                return HymnListTile(
                  hymn: hymn,
                  palette: p,
                  fontScale: scale,
                  isFavorite: c.favorites.contains(hymn.number),
                  onTap: () => c.openHymn(hymn.number),
                  onToggleFavorite: () => c.toggleFavorite(hymn.number),
                );
              },
            ),
          ),
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              16,
              0,
              16,
              hasBottomBar ? 140 : 28,
            ),
            child: RemoteMatchesSection(
              controller: c,
              palette: p,
              query: query,
              scope: scope,
            ),
          ),
        ),
      ],
    );
  }

  Widget _scopePill(String label, ContentSearchScope target) {
    final active = widget.controller.contentSearchScope == target;
    final p = widget.palette;
    return InkWell(
      onTap: () => widget.controller.setContentSearchScope(target),
      borderRadius: BorderRadius.circular(999),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
        decoration: BoxDecoration(
          color: active ? p.gold : p.inputBg,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: active ? p.gold : p.borderSubtle,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: active ? p.textOnGold : p.textSecondary,
          ),
        ),
      ),
    );
  }
}
