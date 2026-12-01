import 'package:material_ui/material_ui.dart';
import '../core/app_theme.dart';
import '../models/hymn.dart';

class HymnListTile extends StatelessWidget {
  const HymnListTile({
    super.key,
    required this.hymn,
    required this.palette,
    required this.fontScale,
    required this.isFavorite,
    required this.onTap,
    required this.onToggleFavorite,
  });

  final Hymn hymn;
  final AppPalette palette;
  final double fontScale;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: palette.bgCard,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: palette.borderSubtle),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: palette.goldSoft,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: palette.inputBorder),
                ),
                child: Text(
                  '${hymn.number}',
                  style: TextStyle(
                    fontFamily: 'serif',
                    fontWeight: FontWeight.w700,
                    fontSize: 15 * fontScale,
                    color: palette.gold,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      hymn.title,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15.5 * fontScale,
                        color: palette.textPrimary,
                      ),
                    ),
                    if (hymn.musicNote != null &&
                        hymn.musicNote!.trim().isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        hymn.musicNote!,
                        style: TextStyle(
                          fontSize: 12.5 * fontScale,
                          fontStyle: FontStyle.italic,
                          color: palette.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: onToggleFavorite,
                tooltip: isFavorite
                    ? 'Quitar de favoritos'
                    : 'Agregar a favoritos',
                icon: Icon(
                  isFavorite ? Icons.star_rounded : Icons.star_outline_rounded,
                  color: isFavorite ? const Color(0xFFE5B84B) : palette.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
