import 'package:material_ui/material_ui.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    required this.visible,
    required this.onTapDismiss,
  });

  final bool visible;
  final VoidCallback onTapDismiss;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _progressController;

  @override
  void initState() {
    super.initState();
    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..forward();
  }

  @override
  void dispose() {
    _progressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: !widget.visible,
      child: AnimatedOpacity(
        opacity: widget.visible ? 1.0 : 0.0,
        duration: const Duration(milliseconds: 550),
        curve: Curves.easeOut,
        child: GestureDetector(
          onTap: widget.onTapDismiss,
          child: Container(
            width: double.infinity,
            height: double.infinity,
            decoration: const BoxDecoration(
              color: Color(0xFF0B1120),
              image: DecorationImage(
                image: AssetImage('assets/images/portada.jpg'),
                fit: BoxFit.cover,
              ),
            ),
            child: Container(
              decoration: const BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.center,
                  radius: 1.0,
                  colors: [
                    Color(0x8C0B1120),
                    Color(0xD10B1120),
                  ],
                ),
              ),
              padding: const EdgeInsets.all(20),
              child: Center(
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 480),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 28,
                    vertical: 34,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xC70D1424),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0x59D4A853)),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x99000000),
                        blurRadius: 48,
                        offset: Offset(0, 20),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0x29D4A853),
                          border: Border.all(color: const Color(0x73D4A853)),
                        ),
                        child: const Icon(
                          Icons.menu_book_rounded,
                          color: Color(0xFFE2BC6B),
                          size: 26,
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'HIMNARIO\nADVENTISTA',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'serif',
                          fontSize: 32,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.4,
                          height: 1.15,
                          color: Colors.white,
                          decoration: TextDecoration.none,
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'MOVIMIENTO DE REFORMA',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14.5,
                          letterSpacing: 2.6,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFFE2BC6B),
                          decoration: TextDecoration.none,
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Colección completa de himnos, audios y partituras para la adoración y alabanza',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14.5,
                          height: 1.55,
                          fontWeight: FontWeight.w400,
                          color: Color(0xFFCBD5E1),
                          decoration: TextDecoration.none,
                        ),
                      ),
                      const SizedBox(height: 24),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: Container(
                          width: 220,
                          height: 4,
                          color: const Color(0x2EFFFFFF),
                          alignment: Alignment.centerLeft,
                          child: AnimatedBuilder(
                            animation: _progressController,
                            builder: (_, _) => FractionallySizedBox(
                              widthFactor: _progressController.value,
                              child: Container(
                                decoration: const BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      Color(0xFFB88933),
                                      Color(0xFFF0CF85),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
