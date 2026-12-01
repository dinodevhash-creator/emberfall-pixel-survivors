import 'package:material_ui/material_ui.dart';
import '../game/data/arenas_data.dart';
import '../game/data/heroes_data.dart';
import '../game/data/story_data.dart';
import '../game/systems/audio_manager.dart';
import '../game/systems/save_manager.dart';
import 'game_screen.dart';
import 'pixel_theme.dart';
import 'story_cutscene_screen.dart';

class SelectScreen extends StatelessWidget {
  final SaveManager saveManager;

  const SelectScreen({super.key, required this.saveManager});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: saveManager,
      builder: (context, _) {
        final selectedHero = heroById(saveManager.selectedHeroId);
        final selectedArena = arenaById(saveManager.selectedArenaId);
        final selectedAct = actForArena(selectedArena.id);
        final lang = saveManager.storyLanguage;
        final nightmareUnlocked = saveManager.isNightmareUnlocked(selectedArena.id);
        final nightmareOn = saveManager.effectiveNightmareSelected;

        return Scaffold(
          backgroundColor: PixelColors.bgDeep,
          body: SafeArea(
            child: Column(
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () {
                          AudioManager.instance.playSfx('click');
                          Navigator.of(context).pop();
                        },
                        child: const PixelPanel(
                          padding: EdgeInsets.all(8),
                          child: Icon(Icons.arrow_back, color: PixelColors.textPrimary, size: 20),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'HEROES & 5 ACTS',
                          style: pixelText(size: 18, color: PixelColors.gold, letterSpacing: 1.6),
                        ),
                      ),
                      PixelPanel(
                        color: PixelColors.panelMid,
                        borderColor: PixelColors.gold,
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.monetization_on, color: PixelColors.gold, size: 16),
                            const SizedBox(width: 5),
                            Text(
                              '${saveManager.gold}',
                              style: pixelText(size: 13, color: PixelColors.gold),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(14, 6, 14, 16),
                    children: [
                      Text(
                        'CHOOSE YOUR SURVIVOR',
                        style: pixelText(size: 12, color: PixelColors.cyan, letterSpacing: 1.6),
                      ),
                      const SizedBox(height: 8),
                      for (final hero in kHeroes) ...[
                        _HeroCard(
                          hero: hero,
                          unlocked: saveManager.unlockedHeroes.contains(hero.id),
                          selected: saveManager.selectedHeroId == hero.id,
                          gold: saveManager.gold,
                          onSelect: () {
                            AudioManager.instance.playSfx('click');
                            saveManager.selectHero(hero.id);
                          },
                          onUnlock: () async {
                            final ok = await saveManager.unlockHero(hero.id, hero.unlockCost);
                            if (ok) AudioManager.instance.playSfx('level_up');
                          },
                        ),
                        const SizedBox(height: 10),
                      ],
                      const SizedBox(height: 12),
                      Text(
                        'CHOOSE CAMPAIGN ACT / ARENA (5 ACTS)',
                        style: pixelText(size: 12, color: PixelColors.cyan, letterSpacing: 1.4),
                      ),
                      const SizedBox(height: 8),
                      for (final arena in kArenas) ...[
                        _ArenaCard(
                          arena: arena,
                          actBadge:
                              '${actForArena(arena.id).actNumber}${saveManager.nightmareCompletedActs.contains(arena.id) ? " NM★" : (saveManager.completedActs.contains(arena.id) ? " ★" : "")}',
                          unlocked: saveManager.unlockedArenas.contains(arena.id),
                          selected: saveManager.selectedArenaId == arena.id,
                          gold: saveManager.gold,
                          onSelect: () {
                            AudioManager.instance.playSfx('click');
                            saveManager.selectArena(arena.id);
                          },
                          onUnlock: () async {
                            final ok = await saveManager.unlockArena(arena.id, arena.unlockCost);
                            if (ok) AudioManager.instance.playSfx('level_up');
                          },
                        ),
                        const SizedBox(height: 10),
                      ],
                    ],
                  ),
                ),

                // Nightmare Mode Ascension Toggle + Sticky Launch CTA
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 4, 14, 14),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      GestureDetector(
                        onTap: nightmareUnlocked
                            ? () {
                                AudioManager.instance.playSfx('click');
                                saveManager.setSelectedNightmare(!nightmareOn);
                              }
                            : null,
                        child: PixelPanel(
                          color: nightmareOn
                              ? const Color(0xFF33104C)
                              : PixelColors.panelDark,
                          borderColor: nightmareOn
                              ? PixelColors.violet
                              : (nightmareUnlocked
                                  ? PixelColors.borderLight
                                  : PixelColors.panelMid),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          child: Row(
                            children: [
                              Icon(
                                nightmareOn ? Icons.local_fire_department : Icons.dark_mode,
                                color: nightmareOn
                                    ? PixelColors.violet
                                    : PixelColors.textMuted,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  nightmareUnlocked
                                      ? (nightmareOn
                                          ? 'NIGHTMARE MODE ON (+100% GOLD)'
                                          : 'ENABLE NIGHTMARE MODE (+100% GOLD)')
                                      : (lang == 'id'
                                          ? 'TAMATKAN ACT INI UNTUK NIGHTMARE MODE'
                                          : 'CLEAR THIS ACT TO UNLOCK NIGHTMARE'),
                                  style: pixelText(
                                    size: 10,
                                    color: nightmareOn
                                        ? PixelColors.gold
                                        : PixelColors.textMuted,
                                  ),
                                ),
                              ),
                              if (nightmareUnlocked)
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  color: nightmareOn ? PixelColors.violet : PixelColors.panelMid,
                                  child: Text(
                                    nightmareOn ? 'ON' : 'OFF',
                                    style: pixelText(size: 10, color: PixelColors.textPrimary),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      PixelButton(
                        label: nightmareOn
                            ? 'NIGHTMARE: ${selectedAct.actNumber} • ${selectedArena.name.toUpperCase()}'
                            : '${selectedAct.actNumber}: ${selectedArena.name.toUpperCase()}',
                        icon: Icons.local_fire_department,
                        height: 52,
                        fontSize: 13,
                        color: nightmareOn ? PixelColors.violet : PixelColors.ember,
                        borderColor: PixelColors.gold,
                        onPressed: () {
                          AudioManager.instance.playSfx('click');
                          if (!saveManager.seenBriefings.contains(selectedArena.id)) {
                            Navigator.of(context).pushReplacement(
                              MaterialPageRoute(
                                builder: (ctx) => StoryCutsceneScreen(
                                  saveManager: saveManager,
                                  slides: selectedAct.briefing,
                                  finalButtonLabel:
                                      lang == 'id' ? 'MULAI BERTEMPUR' : 'BEGIN BATTLE',
                                  onFinished: () {
                                    saveManager.markBriefingSeen(selectedArena.id);
                                    Navigator.of(ctx).pushReplacement(
                                      MaterialPageRoute(
                                        builder: (_) => GameScreen(
                                          saveManager: saveManager,
                                          hero: selectedHero,
                                          arena: selectedArena,
                                          nightmareMode: nightmareOn,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            );
                          } else {
                            Navigator.of(context).pushReplacement(
                              MaterialPageRoute(
                                builder: (_) => GameScreen(
                                  saveManager: saveManager,
                                  hero: selectedHero,
                                  arena: selectedArena,
                                  nightmareMode: nightmareOn,
                                ),
                              ),
                            );
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _HeroCard extends StatelessWidget {
  final HeroDef hero;
  final bool unlocked;
  final bool selected;
  final int gold;
  final VoidCallback onSelect;
  final VoidCallback onUnlock;

  const _HeroCard({
    required this.hero,
    required this.unlocked,
    required this.selected,
    required this.gold,
    required this.onSelect,
    required this.onUnlock,
  });

  @override
  Widget build(BuildContext context) {
    final canBuy = !unlocked && gold >= hero.unlockCost;
    return GestureDetector(
      onTap: unlocked ? onSelect : null,
      child: PixelPanel(
        color: selected ? const Color(0xFF281C3E) : PixelColors.panelDark,
        borderColor: selected ? PixelColors.gold : (unlocked ? hero.accentColor : PixelColors.borderLight),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: PixelColors.bgDeep,
                border: Border.all(color: hero.accentColor, width: 2),
              ),
              child: Center(
                child: PixelSpriteIcon(
                  assetName: hero.spriteAsset,
                  size: 44,
                  isFourFrameStrip: true,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${hero.name.toUpperCase()} — ${hero.title}',
                    style: pixelText(
                      size: 13,
                      color: selected ? PixelColors.gold : PixelColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    hero.perkSummary,
                    style: pixelText(
                      size: 10,
                      color: PixelColors.textMuted,
                      weight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            if (unlocked)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                color: selected ? PixelColors.gold : PixelColors.panelMid,
                child: Text(
                  selected ? 'READY' : 'PICK',
                  style: pixelText(
                    size: 10,
                    color: selected ? PixelColors.bgDeep : PixelColors.textPrimary,
                  ),
                ),
              )
            else
              SizedBox(
                width: 88,
                child: PixelButton(
                  label: '${hero.unlockCost}G',
                  height: 36,
                  fontSize: 11,
                  color: canBuy ? PixelColors.goldDark : PixelColors.panelMid,
                  borderColor: canBuy ? PixelColors.gold : PixelColors.borderLight,
                  onPressed: canBuy ? onUnlock : null,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ArenaCard extends StatelessWidget {
  final ArenaDef arena;
  final String actBadge;
  final bool unlocked;
  final bool selected;
  final int gold;
  final VoidCallback onSelect;
  final VoidCallback onUnlock;

  const _ArenaCard({
    required this.arena,
    required this.actBadge,
    required this.unlocked,
    required this.selected,
    required this.gold,
    required this.onSelect,
    required this.onUnlock,
  });

  @override
  Widget build(BuildContext context) {
    final canBuy = !unlocked && gold >= arena.unlockCost;
    return GestureDetector(
      onTap: unlocked ? onSelect : null,
      child: PixelPanel(
        color: selected ? const Color(0xFF281C3E) : PixelColors.panelDark,
        borderColor: selected ? PixelColors.gold : (unlocked ? arena.accentColor : PixelColors.borderLight),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                border: Border.all(color: arena.accentColor, width: 2),
              ),
              child: PixelSpriteIcon(assetName: arena.altTileAsset, size: 48),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$actBadge • ${arena.name.toUpperCase()}',
                    style: pixelText(
                      size: 12,
                      color: selected ? PixelColors.gold : PixelColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    arena.subtitle,
                    style: pixelText(
                      size: 10,
                      color: PixelColors.textMuted,
                      weight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            if (unlocked)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                color: selected ? PixelColors.gold : PixelColors.panelMid,
                child: Text(
                  selected ? 'SET' : 'PICK',
                  style: pixelText(
                    size: 10,
                    color: selected ? PixelColors.bgDeep : PixelColors.textPrimary,
                  ),
                ),
              )
            else
              SizedBox(
                width: 88,
                child: PixelButton(
                  label: '${arena.unlockCost}G',
                  height: 36,
                  fontSize: 11,
                  color: canBuy ? PixelColors.goldDark : PixelColors.panelMid,
                  borderColor: canBuy ? PixelColors.gold : PixelColors.borderLight,
                  onPressed: canBuy ? onUnlock : null,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
