import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'core/app_theme.dart';
import 'screens/home_shell.dart';
import 'services/hymn_audio_handler.dart';
import 'state/app_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  final audioHandler = await initHymnAudioService();
  final controller = AppController(audioHandler: audioHandler);
  await controller.initialize();

  runApp(HimnarioApp(controller: controller));
}

class HimnarioApp extends StatelessWidget {
  const HimnarioApp({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (_, _) {
        return MaterialApp(
          title: 'Himnario Adventista MR',
          debugShowCheckedModeBanner: false,
          theme: AppPalette.buildThemeData(false),
          darkTheme: AppPalette.buildThemeData(true),
          themeMode: controller.isDarkMode ? ThemeMode.dark : ThemeMode.light,
          home: HomeShell(controller: controller),
        );
      },
    );
  }
}
