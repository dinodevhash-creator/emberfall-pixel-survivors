import 'package:material_ui/material_ui.dart';
import '../game/data/arenas_data.dart';
import '../game/data/heroes_data.dart';
import '../game/data/story_data.dart';
import '../game/systems/audio_manager.dart';
import '../game/systems/save_manager.dart';
import 'armory_screen.dart';
import 'chronicle_screen.dart';
import 'game_screen.dart';
import 'pixel_theme.dart';
import 'select_screen.dart';
import 'story_cutscene_screen.dart';

class MainMenuScreen extends StatefulWidget {
  final SaveManager saveManager;

  const MainMenuScreen({super.key, required this.saveManager});

  @override
  State<MainMenuScreen> createState() => _MainMenuScreenState();
}

class _MainMenuScreenState extends State<MainMenuScreen> {
  void _launchRunWithOptionalBriefing(HeroDef hero, ArenaDef arena) {
    AudioManager.instance.playSfx('click');
    final save = widget.saveManager;
    final act = actForArena(arena.id);

    if (!save.seenBriefings.contains(arena.id)) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (ctx) => StoryCutsceneScreen(
            saveManager: save,
            slides: act.briefing,
            finalButtonLabel: save.storyLanguage == 'id' ? 'MULAI BERTEMPUR' : 'BEGIN BATTLE',
            onFinished: () {
              save.markBriefingSeen(arena.id);
              Navigator.of(ctx).pushReplacement(
                MaterialPageRoute(
                  builder: (_) => GameScreen(
                    saveManager: save,
                    hero: hero,
                    arena: arena,
                  ),
                ),
              );
            },
          ),
        ),
      );
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => GameScreen(
          saveManager: save,
          hero: hero,
          arena: arena,
        ),
      ),
    );
  }

  void _openPrologue() {
    AudioManager.instance.playSfx('click');
    final save = widget.saveManager;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (ctx) => StoryCutsceneScreen(
          saveManager: save,
          slides: kPrologueSlides,
          finalButtonLabel: save.storyLanguage == 'id' ? 'MASUK SANCTUARY' : 'ENTER SANCTUARY',
          onFinished: () {
            save.markPrologueSeen();
            Navigator.of(ctx).pop();
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final saveManager = widget.saveManager;
    return AnimatedBuilder(
      animation: saveManager,
      builder: (context, _) {
        final hero = heroById(saveManager.selectedHeroId);
        final arena = arenaById(saveManager.selectedArenaId);
        final act = actForArena(arena.id);
        final lang = saveManager.storyLanguage;

        return Scaffold(
          backgroundColor: PixelColors.bgDeep,
          body: Stack(
            children: [
              // Atmospheric pixel art backdrop at top
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: 310,
                child: ShaderMask(
                  shaderCallback: (bounds) => const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.white, Colors.transparent],
                    stops: [0.42, 1.0],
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
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  child: Column(
                    children: [
                      // Top Bar: Gold + Language (ID/EN) & Audio toggles
                      Row(
                        children: [
                          PixelPanel(
                            color: PixelColors.panelDark.withValues(alpha: 0.92),
                            borderColor: PixelColors.gold,
                            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.monetization_on, color: PixelColors.gold, size: 17),
                                const SizedBox(width: 5),
                                Text(
                                  '${saveManager.gold} GOLD',
                                  style: pixelText(size: 12, color: PixelColors.gold),
                                ),
                              ],
                            ),
                          ),
                          const Spacer(),
                          GestureDetector(
                            onTap: () {
                              AudioManager.instance.playSfx('click');
                              saveManager.setStoryLanguage(lang == 'id' ? 'en' : 'id');
                            },
                            child: PixelPanel(
                              color: PixelColors.panelDark.withValues(alpha: 0.92),
                              borderColor: PixelColors.gold,
                              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
                              child: Text(
                                lang.toUpperCase(),
                                style: pixelText(size: 11, color: PixelColors.gold),
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          _IconToggle(
                            icon: saveManager.bgmEnabled ? Icons.music_note : Icons.music_off,
                            active: saveManager.bgmEnabled,
                            onTap: () async {
                              final next = !saveManager.bgmEnabled;
                              await saveManager.setBgmEnabled(next);
                              await AudioManager.instance.setBgmEnabled(next);
                            },
                          ),
                          const SizedBox(width: 6),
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
                        width: 102,
                        height: 102,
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
                      const SizedBox(height: 12),
                      Text(
                        'EMBERFALL',
                        textAlign: TextAlign.center,
                        style: pixelText(
                          size: 32,
                          color: PixelColors.gold,
                          letterSpacing: 4.0,
                        ),
                      ),
                      Text(
                        'PIXEL SURVIVORS',
                        textAlign: TextAlign.center,
                        style: pixelText(
                          size: 14,
                          color: PixelColors.ember,
                          letterSpacing: 4.2,
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Active Campaign Act + Loadout Card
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
                                    '${act.actNumber}: ${act.title.of(lang).toUpperCase()}',
                                    style: pixelText(size: 11, color: PixelColors.gold),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    '${hero.name.toUpperCase()} • ${arena.name.toUpperCase()}',
                                    style: pixelText(size: 11, color: PixelColors.textPrimary),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    'ACTS: ${saveManager.completedActs.length}/3  •  BEST: ${formatTime(saveManager.bestSurvivalSeconds.toDouble())}  •  KILLS: ${saveManager.totalKills}',
                                    style: pixelText(
                                      size: 9,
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

                      const SizedBox(height: 14),

                      // Primary Campaign Play CTA
                      PixelButton(
                        label: 'START SURVIVAL RUN',
                        icon: Icons.play_arrow,
                        height: 54,
                        fontSize: 16,
                        color: PixelColors.ember,
                        borderColor: PixelColors.gold,
                        onPressed: () => _launchRunWithOptionalBriefing(hero, arena),
                      ),
                      const SizedBox(height: 10),

                      // Secondary Row: Heroes & Arenas | Armory
                      Row(
                        children: [
                          Expanded(
                            child: PixelButton(
                              label: 'HEROES & ARENAS',
                              icon: Icons.shield,
                              height: 46,
                              fontSize: 11,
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
                              height: 46,
                              fontSize: 11,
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
                      const SizedBox(height: 10),

                      // Story Row: Chronicle Codex | Prologue Story
                      Row(
                        children: [
                          Expanded(
                            flex: 3,
                            child: PixelButton(
                              label: lang == 'id' ? 'CHRONICLE & LORE' : 'CHRONICLE CODEX',
                              icon: Icons.menu_book,
                              height: 44,
                              fontSize: 11,
                              color: const Color(0xFF23173B),
                              borderColor: PixelColors.violet,
                              onPressed: () {
                                AudioManager.instance.playSfx('click');
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => ChronicleScreen(saveManager: saveManager),
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            flex: 2,
                            child: PixelButton(
                              label: !saveManager.prologueSeen
                                  ? (lang == 'id' ? 'PROLOG ★' : 'STORY ★')
                                  : (lang == 'id' ? 'PROLOG' : 'PROLOGUE'),
                              icon: Icons.auto_stories,
                              height: 44,
                              fontSize: 11,
                              color: !saveManager.prologueSeen
                                  ? PixelColors.goldDark
                                  : PixelColors.panelDark,
                              borderColor: PixelColors.gold,
                              onPressed: _openPrologue,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),
                      Text(
                        'v1.1.0 • 3-ACT STORY CAMPAIGN • 100% OFFLINE',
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
