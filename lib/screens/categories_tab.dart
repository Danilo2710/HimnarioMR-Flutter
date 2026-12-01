import 'package:material_ui/material_ui.dart';
import '../core/app_theme.dart';
import '../state/app_controller.dart';

class CategoriesTab extends StatefulWidget {
  const CategoriesTab({
    super.key,
    required this.controller,
    required this.palette,
  });

  final AppController controller;
  final AppPalette palette;

  @override
  State<CategoriesTab> createState() => _CategoriesTabState();
}

class _CategoriesTabState extends State<CategoriesTab> {
  final Set<String> _expanded = <String>{};

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final p = widget.palette;
    final scale = c.fontSizeScale.factor;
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
                'Categorías Temáticas',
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
                  '${c.categories.length} categorías',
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
        ...c.categories.map((cat) {
          final isOpen = _expanded.contains(cat.id);
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              color: p.bgCard,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isOpen ? p.inputBorder : p.borderSubtle,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                InkWell(
                  onTap: () {
                    setState(() {
                      if (isOpen) {
                        _expanded.remove(cat.id);
                      } else {
                        _expanded.add(cat.id);
                      }
                    });
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.folder_open_rounded,
                          color: p.gold,
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            cat.title,
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 15.5 * scale,
                              color: p.textPrimary,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: p.goldSoft,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            '${cat.hymns.length}',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: p.gold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        AnimatedRotation(
                          turns: isOpen ? 0.5 : 0.0,
                          duration: const Duration(milliseconds: 180),
                          child: Icon(
                            Icons.keyboard_arrow_down_rounded,
                            color: p.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (isOpen)
                  Container(
                    decoration: BoxDecoration(
                      border: Border(top: BorderSide(color: p.borderSubtle)),
                    ),
                    child: Column(
                      children: cat.hymns.map((ref) {
                        return InkWell(
                          onTap: () => c.openHymn(ref.number),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 11,
                            ),
                            decoration: BoxDecoration(
                              border: Border(
                                bottom: BorderSide(color: p.borderSubtle),
                              ),
                            ),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 42,
                                  child: Text(
                                    '${ref.number}',
                                    style: TextStyle(
                                      fontFamily: 'serif',
                                      fontWeight: FontWeight.w700,
                                      color: p.gold,
                                      fontSize: 14.5 * scale,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    ref.name,
                                    style: TextStyle(
                                      color: p.textPrimary,
                                      fontSize: 14.5 * scale,
                                    ),
                                  ),
                                ),
                                Icon(
                                  Icons.chevron_right_rounded,
                                  size: 18,
                                  color: p.textMuted,
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
              ],
            ),
          );
        }),
      ],
    );
  }
}
