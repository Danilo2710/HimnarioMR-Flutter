import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/app_constants.dart';
import '../core/app_theme.dart';
import '../models/library_item.dart';

class ContactWhatsappDialog extends StatelessWidget {
  const ContactWhatsappDialog({
    super.key,
    required this.kind,
    required this.palette,
  });

  final LibraryKind kind;
  final AppPalette palette;

  @override
  Widget build(BuildContext context) {
    final cfg = LibraryConfig.of(kind);
    return Dialog(
      backgroundColor: palette.bgCardSolid,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: palette.inputBorder),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Icon(Icons.chat_rounded, color: Color(0xFF25D366)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      cfg.contactModalTitle,
                      style: TextStyle(
                        fontFamily: 'serif',
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: palette.textPrimary,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(Icons.close_rounded, color: palette.danger),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                cfg.contactModalDesc,
                style: TextStyle(
                  color: palette.textPrimary,
                  height: 1.55,
                  fontSize: 14.5,
                ),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: palette.inputBg,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: palette.borderSubtle),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'WhatsApp directo:',
                      style: TextStyle(
                        color: palette.gold,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '+51 989 365 774 · «${cfg.waMessage}»',
                      style: TextStyle(
                        color: palette.textSecondary,
                        fontSize: 13,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () async {
                  final waUrl = Uri.parse(
                    'https://wa.me/${AppConstants.whatsappPhone}?text=${Uri.encodeComponent(cfg.waMessage)}',
                  );
                  await launchUrl(waUrl, mode: LaunchMode.externalApplication);
                  if (context.mounted) Navigator.of(context).pop();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF25D366),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Icons.send_rounded),
                label: const Text(
                  'Escribir por WhatsApp',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
