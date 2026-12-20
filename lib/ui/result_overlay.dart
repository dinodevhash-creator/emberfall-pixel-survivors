import 'package:material_ui/material_ui.dart';
import '../game/data/story_data.dart';
import '../game/emberfall_game.dart';
import '../game/systems/audio_manager.dart';
import 'ending_credits_screen.dart';
import 'pixel_theme.dart';
import 'story_cutscene_screen.dart';

class ResultOverlay extends StatelessWidget {
  final EmberfallGame game;
  final VoidCallback onRestart;

  const ResultOverlay({
    super.key,
    required this.game,
    required this.onRestart,
  });

  @override
  Widget build(BuildContext context) {
    final isVictory = game.victoryAchieved && !game.runEnded;
    final isActV = game.arena.id == 'rift';
    final lang = game.saveManager.storyLanguage;
    final act = actForArena(game.arena.id);
    final title = isVictory
        ? (game.nightmareMode ? 'NIGHTMARE VICTORY!' : '${act.actNumber} VICTORY!')
        : (game.victoryAchieved ? 'ENDLESS LEGEND!' : 'YOU FALL...');
    final accent = isVictory
        ? (game.nightmareMode ? PixelColors.violet : PixelColors.gold)
        : PixelColors.crimson;

    return Container(
      color: const Color(0xDC090612),
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: PixelPanel(
                borderColor: accent,
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isVictory ? Icons.emoji_events : Icons.dangerous,
                      size: 56,
                      color: accent,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: pixelText(size: 22, color: accent, letterSpacing: 2.0),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      isVictory
                          ? '${act.title.of(lang).toUpperCase()} — CLEARED!'
                          : '${game.hero.name.toUpperCase()} — ${game.arena.name.toUpperCase()}',
                      textAlign: TextAlign.center,
                      style: pixelText(size: 11, color: PixelColors.textMuted),
                    ),
                    const SizedBox(height: 16),
                    PixelPanel(
                      color: PixelColors.panelMid,
                      borderColor: PixelColors.borderLight,
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        children: [
                          _ResultStat('TIME SURVIVED', formatTime(game.elapsedSeconds), PixelColors.cyan),
                          _ResultStat('MONSTERS SLAIN', '${game.kills}', PixelColors.ember),
                          _ResultStat('BEST KILL COMBO', '${game.maxKillCombo}x', PixelColors.gold),
                          _ResultStat('LEVEL REACHED', 'LV ${game.level}', PixelColors.textPrimary),
                          _ResultStat('GOLD EARNED', '+${game.runGold}g', PixelColors.gold),
                          _ResultStat(
                            'SURVIVOR PASS',
                            'T${game.saveManager.survivorPassTier}/15 (${game.saveManager.survivorPassXpIntoTier}XP)',
                            PixelColors.violet,
                          ),
                          if (game.dailyTrialBonusAwarded)
                            const _ResultStat('DAILY TRIAL BONUS', '+800g ★', PixelColors.emerald),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (isVictory) ...[
                      if (isActV) ...[
                        PixelButton(
                          label: lang == 'id'
                              ? 'TONTON MOVIE ENDING & CREDITS ★'
                              : 'WATCH MOVIE ENDING & CREDITS ★',
                          icon: Icons.movie,
                          color: PixelColors.goldDark,
                          borderColor: PixelColors.gold,
                          onPressed: () {
                            AudioManager.instance.playSfx('click');
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (ctx) => EndingCreditsScreen(
                                  saveManager: game.saveManager,
                                  onDone: () => Navigator.of(ctx).pop(),
                                ),
                              ),
                            );
                          },
                        ),
                      ] else ...[
                        PixelButton(
                          label: lang == 'id'
                              ? 'TONTON EPILOG ${act.actNumber}'
                              : 'WATCH ${act.actNumber} EPILOGUE',
                          icon: Icons.auto_stories,
                          color: PixelColors.goldDark,
                          borderColor: PixelColors.gold,
                          onPressed: () {
                            AudioManager.instance.playSfx('click');
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (ctx) => StoryCutsceneScreen(
                                  saveManager: game.saveManager,
                                  slides: act.epilogue,
                                  finalButtonLabel: lang == 'id' ? 'SELESAI' : 'CONTINUE',
                                  onFinished: () => Navigator.of(ctx).pop(),
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                      if (game.nightmareMode) ...[
                        const SizedBox(height: 10),
                        PixelButton(
                          label: lang == 'id'
                              ? 'EPILOG RAHASIA NIGHTMARE ★'
                              : 'SECRET NIGHTMARE EPILOGUE ★',
                          icon: Icons.dark_mode,
                          color: const Color(0xFF3A1456),
                          borderColor: PixelColors.violet,
                          onPressed: () {
                            AudioManager.instance.playSfx('click');
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (ctx) => StoryCutsceneScreen(
                                  saveManager: game.saveManager,
                                  slides: kNightmareSecretEpilogue,
                                  finalButtonLabel: lang == 'id' ? 'TUTUP' : 'CLOSE',
                                  onFinished: () => Navigator.of(ctx).pop(),
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                      const SizedBox(height: 10),
                      PixelButton(
                        label: 'CONTINUE ENDLESS MODE',
                        icon: Icons.all_inclusive,
                        color: PixelColors.violet,
                        borderColor: PixelColors.cyan,
                        onPressed: game.continueEndlessMode,
                      ),
                      const SizedBox(height: 10),
                    ],
                    PixelButton(
                      label: 'PLAY AGAIN',
                      icon: Icons.replay,
                      color: PixelColors.ember,
                      borderColor: PixelColors.gold,
                      onPressed: onRestart,
                    ),
                    const SizedBox(height: 10),
                    PixelButton(
                      label: 'SANCTUARY MENU',
                      icon: Icons.home,
                      color: PixelColors.panelMid,
                      borderColor: PixelColors.borderLight,
                      onPressed: () {
                        AudioManager.instance.stopBgm();
                        game.onExitToMenu();
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ResultStat extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;

  const _ResultStat(this.label, this.value, this.valueColor);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: pixelText(size: 11, color: PixelColors.textMuted),
            ),
          ),
          const SizedBox(width: 8),
          Text(value, style: pixelText(size: 13, color: valueColor)),
        ],
      ),
    );
  }
}
