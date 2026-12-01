import 'package:material_ui/material_ui.dart';
import '../game/data/story_data.dart';
import '../game/emberfall_game.dart';
import '../game/systems/audio_manager.dart';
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
    final lang = game.saveManager.storyLanguage;
    final act = actForArena(game.arena.id);
    final title = isVictory
        ? '${act.actNumber} VICTORY!'
        : (game.victoryAchieved ? 'ENDLESS LEGEND!' : 'YOU FALL...');
    final accent = isVictory ? PixelColors.gold : PixelColors.crimson;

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
                      style: pixelText(size: 24, color: accent, letterSpacing: 2.2),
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
                          _ResultStat('LEVEL REACHED', 'LV ${game.level}', PixelColors.textPrimary),
                          _ResultStat('GOLD EARNED', '+${game.runGold}g', PixelColors.gold),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (isVictory) ...[
                      PixelButton(
                        label: lang == 'id' ? 'TONTON EPILOG ${act.actNumber}' : 'WATCH ${act.actNumber} EPILOGUE',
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
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: pixelText(size: 11, color: PixelColors.textMuted)),
          Text(value, style: pixelText(size: 14, color: valueColor)),
        ],
      ),
    );
  }
}
