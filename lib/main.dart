import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'game/systems/audio_manager.dart';
import 'game/systems/iap_service.dart';
import 'game/systems/save_manager.dart';
import 'ui/main_menu_screen.dart';
import 'ui/pixel_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock 1-hand portrait orientation & immersive fullscreen for mobile Play Store experience
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

  final saveManager = SaveManager();
  await saveManager.init();
  await IapService.instance.init(saveManager);
  await AudioManager.instance.configure(
    bgm: saveManager.bgmEnabled,
    sfx: saveManager.sfxEnabled,
  );

  runApp(EmberfallApp(saveManager: saveManager));
}

class EmberfallApp extends StatelessWidget {
  final SaveManager saveManager;

  const EmberfallApp({super.key, required this.saveManager});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Emberfall: Pixel Survivors',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: PixelColors.bgDeep,
        colorScheme: const ColorScheme.dark(
          primary: PixelColors.ember,
          secondary: PixelColors.gold,
          surface: PixelColors.panelDark,
        ),
      ),
      home: MainMenuScreen(saveManager: saveManager),
    );
  }
}
