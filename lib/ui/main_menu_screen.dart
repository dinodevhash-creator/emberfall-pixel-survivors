import 'package:material_ui/material_ui.dart';
import '../game/data/arenas_data.dart';
import '../game/data/heroes_data.dart';
import '../game/systems/audio_manager.dart';
import '../game/systems/save_manager.dart';
import 'armory_screen.dart';
import 'game_screen.dart';
import 'pixel_theme.dart';
import 'select_screen.dart';

class MainMenuScreen extends StatelessWidget {
  final SaveManager saveManager;

  const MainMenuScreen({super.key, required this.saveManager});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: saveManager,
      builder: (context, _) {
        final hero = heroById(saveManager.selectedHeroId);
        final arena = arenaById(saveManager.selectedArenaId);

        return Scaffold(
          backgroundColor: PixelColors.bgDeep,
          body: Stack(
            children: [
              // Atmospheric pixel art backdrop at top
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: 320,
                child: ShaderMask(
                  shaderCallback: (bounds) => const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.white, Colors.transparent],
                    stops: [0.45, 1.0],
                  ).createShader(bounds),
                  blendMode: BlendMode.dstIn,
                  child: Image.asset(
                    'assets/images/menu_backdrop.png',
                    fit: BoxFit.cover,
                    filterQuality: FilterQuality.none,
                  ),
                ),
              ),

              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  child: Column(
                    children: [
                      // Top Bar: Gold & Audio toggles
                      Row(
                        children: [
                          PixelPanel(
                            color: PixelColors.panelDark.withValues(alpha: 0.92),
                            borderColor: PixelColors.gold,
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.monetization_on, color: PixelColors.gold, size: 18),
                                const SizedBox(width: 6),
                                Text(
                                  '${saveManager.gold} GOLD',
                                  style: pixelText(size: 13, color: PixelColors.gold),
                                ),
                              ],
                            ),
                          ),
                          const Spacer(),
                          _IconToggle(
                            icon: saveManager.bgmEnabled ? Icons.music_note : Icons.music_off,
                            active: saveManager.bgmEnabled,
                            onTap: () async {
                              final next = !saveManager.bgmEnabled;
                              await saveManager.setBgmEnabled(next);
                              await AudioManager.instance.setBgmEnabled(next);
                            },
                          ),
                          const SizedBox(width: 8),
                          _IconToggle(
                            icon: saveManager.sfxEnabled ? Icons.volume_up : Icons.volume_off,
                            active: saveManager.sfxEnabled,
                            onTap: () async {
                              final next = !saveManager.sfxEnabled;
                              await saveManager.setSfxEnabled(next);
                              AudioManager.instance.setSfxEnabled(next);
                            },
                          ),
                        ],
                      ),

                      const Spacer(),

                      // Emblem & Pixel Title
                      Container(
                        width: 112,
                        height: 112,
                        decoration: BoxDecoration(
                          border: Border.all(color: PixelColors.gold, width: 3),
                          boxShadow: const [
                            BoxShadow(color: Color(0x88F67E24), blurRadius: 20),
                          ],
                        ),
                        child: Image.asset(
                          'assets/images/logo_emblem.png',
                          fit: BoxFit.cover,
                          filterQuality: FilterQuality.none,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'EMBERFALL',
                        textAlign: TextAlign.center,
                        style: pixelText(
                          size: 34,
                          color: PixelColors.gold,
                          letterSpacing: 4.0,
                        ),
                      ),
                      Text(
                        'PIXEL SURVIVORS',
                        textAlign: TextAlign.center,
                        style: pixelText(
                          size: 15,
                          color: PixelColors.ember,
                          letterSpacing: 4.5,
                        ),
                      ),
                      const SizedBox(height: 18),

                      // Active Loadout Summary Card
                      PixelPanel(
                        color: PixelColors.panelDark.withValues(alpha: 0.94),
                        borderColor: hero.accentColor,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        child: Row(
                          children: [
                            PixelSpriteIcon(
                              assetName: hero.spriteAsset,
                              size: 44,
                              isFourFrameStrip: true,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${hero.name.toUpperCase()} • ${arena.name.toUpperCase()}',
                                    style: pixelText(size: 12, color: PixelColors.gold),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    'BEST: ${formatTime(saveManager.bestSurvivalSeconds.toDouble())}  •  KILLS: ${saveManager.totalKills}  •  WINS: ${saveManager.victories}',
                                    style: pixelText(
                                      size: 10,
                                      color: PixelColors.textMuted,
                                      weight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 18),

                      // Main CTA Buttons
                      PixelButton(
                        label: 'START SURVIVAL RUN',
                        icon: Icons.play_arrow,
                        height: 58,
                        fontSize: 17,
                        color: PixelColors.ember,
                        borderColor: PixelColors.gold,
                        onPressed: () {
                          AudioManager.instance.playSfx('click');
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => GameScreen(
                                saveManager: saveManager,
                                hero: hero,
                                arena: arena,
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: PixelButton(
                              label: 'HEROES & ARENAS',
                              icon: Icons.shield,
                              height: 48,
                              fontSize: 12,
                              color: PixelColors.panelMid,
                              borderColor: PixelColors.cyan,
                              onPressed: () {
                                AudioManager.instance.playSfx('click');
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => SelectScreen(saveManager: saveManager),
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: PixelButton(
                              label: 'ARMORY',
                              icon: Icons.upgrade,
                              height: 48,
                              fontSize: 12,
                              color: PixelColors.panelMid,
                              borderColor: PixelColors.gold,
                              onPressed: () {
                                AudioManager.instance.playSfx('click');
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => ArmoryScreen(saveManager: saveManager),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),
                      Text(
                        'v1.0.0 • 100% OFFLINE • ONE-HAND PIXEL ACTION',
                        style: pixelText(
                          size: 9,
                          color: PixelColors.textMuted,
                          weight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _IconToggle extends StatelessWidget {
  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  const _IconToggle({
    required this.icon,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: PixelPanel(
        color: PixelColors.panelDark.withValues(alpha: 0.92),
        borderColor: active ? PixelColors.cyan : PixelColors.borderLight,
        padding: const EdgeInsets.all(7),
        child: Icon(
          icon,
          size: 18,
          color: active ? PixelColors.cyan : PixelColors.textMuted,
        ),
      ),
    );
  }
}
