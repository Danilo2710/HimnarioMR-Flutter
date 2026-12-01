import 'package:material_ui/material_ui.dart';
import '../core/app_theme.dart';
import '../state/app_controller.dart';
import '../widgets/hymn_list_tile.dart';

class FavoritesTab extends StatelessWidget {
  const FavoritesTab({
    super.key,
    required this.controller,
    required this.palette,
  });

  final AppController controller;
  final AppPalette palette;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final p = palette;
    final scale = c.fontSizeScale.factor;
    final favs = c.favoriteHymns;
    final hasBottomBar = c.audioContext == AudioPlaybackContext.hymn ||
        c.audioContext == AudioPlaybackContext.library;

    return ListView(
      padding: EdgeInsets.fromLTRB(16, 16, 16, hasBottomBar ? 140 : 28),
      children: [
        Container(
          padding: const EdgeInsets.only(bottom: 12),
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: p.inputBorder)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Mis Himnos Favoritos',
                style: TextStyle(
                  fontFamily: 'serif',
                  fontSize: 22 * scale,
                  fontWeight: FontWeight.w700,
                  color: p.textPrimary,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: p.goldSoft,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '${favs.length} ${favs.length == 1 ? 'himno' : 'himnos'}',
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
        if (favs.isEmpty)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 44),
            decoration: BoxDecoration(
              color: p.bgCard,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: p.borderSubtle),
            ),
            child: Column(
              children: [
                Icon(Icons.star_border_rounded, size: 48, color: p.gold),
                const SizedBox(height: 12),
                Text(
                  'Aún no tienes himnos favoritos',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'serif',
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: p.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Toca la estrella junto a cualquier himno para guardarlo aquí.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: p.textSecondary, fontSize: 13.5),
                ),
              ],
            ),
          )
        else
          ...favs.map((h) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: HymnListTile(
                  hymn: h,
                  palette: p,
                  fontScale: scale,
                  isFavorite: true,
                  onTap: () => c.openHymn(h.number),
                  onToggleFavorite: () => c.toggleFavorite(h.number),
                ),
              )),
      ],
    );
  }
}
