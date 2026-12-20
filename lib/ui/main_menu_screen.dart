import 'package:material_ui/material_ui.dart';
import '../game/data/arenas_data.dart';
import '../game/data/heroes_data.dart';
import '../game/data/story_data.dart';
import '../game/systems/audio_manager.dart';
import '../game/systems/save_manager.dart';
import 'achievements_screen.dart';
import 'armory_screen.dart';
import 'chronicle_screen.dart';
import 'daily_pass_screen.dart';
import 'game_screen.dart';
import 'pixel_theme.dart';
import 'select_screen.dart';
import 'shop_vip_screen.dart';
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
    final nightmare = save.effectiveNightmareSelected;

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
                    nightmareMode: nightmare,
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
          nightmareMode: nightmare,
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
        final unclaimed = saveManager.unclaimedAchievementCount;
        final nightmareOn = saveManager.effectiveNightmareSelected;

        return Scaffold(
          backgroundColor: PixelColors.bgDeep,
          body: Stack(
            children: [
              // Atmospheric pixel art backdrop with zero-saveLayer gradient fade
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: 300,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(
                      'assets/images/menu_backdrop.png',
                      fit: BoxFit.cover,
                      filterQuality: FilterQuality.none,
                    ),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Colors.transparent, PixelColors.bgDeep],
                          stops: [0.38, 1.0],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                  child: Column(
                    children: [
                      // Top Bar: Gold + Language (ID/EN) & Audio toggles
                      Row(
                        children: [
                          PixelPanel(
                            color: PixelColors.panelDark.withValues(alpha: 0.92),
                            borderColor: PixelColors.gold,
                            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.monetization_on, color: PixelColors.gold, size: 16),
                                const SizedBox(width: 4),
                                Text(
                                  '${saveManager.gold} GOLD',
                                  style: pixelText(size: 11, color: PixelColors.gold),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 6),
                          GestureDetector(
                            onTap: () {
                              AudioManager.instance.playSfx('click');
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => ShopVipScreen(
                                    saveManager: saveManager,
                                    initialTab: 1,
                                  ),
                                ),
                              );
                            },
                            child: PixelPanel(
                              color: const Color(0xFF28163E).withValues(alpha: 0.95),
                              borderColor: saveManager.currentVipTier?.badgeColor ?? PixelColors.violet,
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.workspace_premium,
                                    color: saveManager.currentVipTier?.badgeColor ?? PixelColors.gold,
                                    size: 15,
                                  ),
                                  const SizedBox(width: 3),
                                  Text(
                                    saveManager.currentVipTier?.badgeLabel ?? 'VIP 0',
                                    style: pixelText(
                                      size: 10.5,
                                      color: saveManager.currentVipTier?.badgeColor ?? PixelColors.gold,
                                    ),
                                  ),
                                ],
                              ),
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
                        width: 96,
                        height: 96,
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
                      const SizedBox(height: 10),
                      Text(
                        'EMBERFALL',
                        textAlign: TextAlign.center,
                        style: pixelText(
                          size: 31,
                          color: PixelColors.gold,
                          letterSpacing: 4.0,
                        ),
                      ),
                      Text(
                        'PIXEL SURVIVORS',
                        textAlign: TextAlign.center,
                        style: pixelText(
                          size: 13,
                          color: PixelColors.ember,
                          letterSpacing: 4.0,
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Daily Login, Bounties, Daily Trial & Survivor Pass Hub Strip
                      Builder(
                        builder: (context) {
                          final pendingDaily = saveManager.pendingDailyAndPassRewardsCount();
                          final todayMut = saveManager.todaysMutator();
                          return GestureDetector(
                            onTap: () {
                              AudioManager.instance.playSfx('click');
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => DailyPassScreen(saveManager: saveManager),
                                ),
                              );
                            },
                            child: PixelPanel(
                              color: const Color(0xFF1F1634).withValues(alpha: 0.95),
                              borderColor:
                                  pendingDaily > 0 ? PixelColors.gold : PixelColors.emerald,
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.calendar_today,
                                    size: 15,
                                    color:
                                        pendingDaily > 0 ? PixelColors.gold : PixelColors.emerald,
                                  ),
                                  const SizedBox(width: 7),
                                  Expanded(
                                    child: Text(
                                      lang == 'id'
                                          ? 'HARIAN • TRIAL (${todayMut.name.id}) • PASS T${saveManager.survivorPassTier}'
                                          : 'DAILY • TRIAL (${todayMut.name.en}) • PASS T${saveManager.survivorPassTier}',
                                      overflow: TextOverflow.ellipsis,
                                      style: pixelText(
                                        size: 9.5,
                                        color: PixelColors.textPrimary,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    color: pendingDaily > 0
                                        ? PixelColors.ember
                                        : PixelColors.panelMid,
                                    child: Text(
                                      pendingDaily > 0
                                          ? '$pendingDaily ★'
                                          : (lang == 'id' ? 'BUKA' : 'OPEN'),
                                      style: pixelText(
                                        size: 9,
                                        color: pendingDaily > 0
                                            ? PixelColors.textPrimary
                                            : PixelColors.cyan,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 8),

                      // Active Campaign Act + Title + Loadout Card
                      PixelPanel(
                        color: PixelColors.panelDark.withValues(alpha: 0.94),
                        borderColor: nightmareOn ? PixelColors.violet : hero.accentColor,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                        child: Row(
                          children: [
                            PixelSpriteIcon(
                              assetName: hero.spriteAsset,
                              size: 44,
                              isFourFrameStrip: true,
                            ),
                            const SizedBox(width: 11),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${nightmareOn ? "NIGHTMARE • " : ""}${act.actNumber}: ${act.title.of(lang).toUpperCase()}',
                                    style: pixelText(
                                      size: 11,
                                      color: nightmareOn ? PixelColors.violet : PixelColors.gold,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${hero.name.toUpperCase()} • ${arena.name.toUpperCase()} (${arena.durationMinutes}m)',
                                    style: pixelText(size: 11, color: PixelColors.textPrimary),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'ACTS: ${saveManager.completedActs.length}/5  •  TITLE: ${saveManager.currentPlayerTitle(lang).toUpperCase()}',
                                    overflow: TextOverflow.ellipsis,
                                    style: pixelText(
                                      size: 9,
                                      color: PixelColors.cyan,
                                      weight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 12),

                      // Primary Campaign Play CTA
                      PixelButton(
                        label: nightmareOn ? 'START NIGHTMARE RUN' : 'START SURVIVAL RUN',
                        icon: Icons.play_arrow,
                        height: 52,
                        fontSize: 15,
                        color: nightmareOn ? PixelColors.violet : PixelColors.ember,
                        borderColor: PixelColors.gold,
                        onPressed: () => _launchRunWithOptionalBriefing(hero, arena),
                      ),
                      const SizedBox(height: 9),

                      // Row 2: Heroes & Acts | Armory | Shop & VIP
                      Row(
                        children: [
                          Expanded(
                            flex: 4,
                            child: PixelButton(
                              label: 'HEROES',
                              icon: Icons.shield,
                              height: 44,
                              fontSize: 10,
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
                          const SizedBox(width: 7),
                          Expanded(
                            flex: 3,
                            child: PixelButton(
                              label: 'ARMORY',
                              icon: Icons.upgrade,
                              height: 44,
                              fontSize: 9.5,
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
                          const SizedBox(width: 7),
                          Expanded(
                            flex: 4,
                            child: PixelButton(
                              label: saveManager.canClaimDailyVipGold()
                                  ? 'SHOP & VIP ★'
                                  : 'SHOP & VIP',
                              icon: Icons.workspace_premium,
                              height: 44,
                              fontSize: 9.5,
                              color: const Color(0xFF2D1746),
                              borderColor: PixelColors.gold,
                              onPressed: () {
                                AudioManager.instance.playSfx('click');
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => ShopVipScreen(saveManager: saveManager),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 9),

                      // Row 3: Chronicle Codex | Quests & Feats | Prologue
                      Row(
                        children: [
                          Expanded(
                            flex: 4,
                            child: PixelButton(
                              label: lang == 'id' ? 'KRONIK' : 'CHRONICLE',
                              icon: Icons.menu_book,
                              height: 42,
                              fontSize: 10,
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
                          const SizedBox(width: 7),
                          Expanded(
                            flex: 4,
                            child: PixelButton(
                              label: unclaimed > 0
                                  ? '${lang == 'id' ? 'MISI' : 'QUESTS'} ($unclaimed)'
                                  : (lang == 'id' ? 'MISI 15' : 'QUESTS'),
                              icon: Icons.emoji_events,
                              height: 42,
                              fontSize: 10,
                              color: unclaimed > 0
                                  ? PixelColors.goldDark
                                  : const Color(0xFF1D243B),
                              borderColor: unclaimed > 0 ? PixelColors.gold : PixelColors.emerald,
                              onPressed: () {
                                AudioManager.instance.playSfx('click');
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => AchievementsScreen(saveManager: saveManager),
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(width: 7),
                          Expanded(
                            flex: 3,
                            child: PixelButton(
                              label: !saveManager.prologueSeen
                                  ? 'PROLOG ★'
                                  : 'PROLOG',
                              height: 42,
                              fontSize: 10,
                              color: !saveManager.prologueSeen
                                  ? PixelColors.goldDark
                                  : PixelColors.panelDark,
                              borderColor: PixelColors.gold,
                              onPressed: _openPrologue,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 10),
                      Text(
                        'v1.5.0 • DAILY • TRIAL • PASS • 60FPS',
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
