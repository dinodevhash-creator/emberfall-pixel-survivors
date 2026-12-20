import 'package:material_ui/material_ui.dart';
import '../game/emberfall_game.dart';
import '../game/systems/audio_manager.dart';
import 'pixel_theme.dart';

class PauseOverlay extends StatefulWidget {
  final EmberfallGame game;

  const PauseOverlay({super.key, required this.game});

  @override
  State<PauseOverlay> createState() => _PauseOverlayState();
}

class _PauseOverlayState extends State<PauseOverlay> {
  @override
  Widget build(BuildContext context) {
    final g = widget.game;
    final b = g.build;
    final save = g.saveManager;

    return Container(
      color: const Color(0xCC090612),
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 380),
              child: PixelPanel(
                borderColor: PixelColors.borderLight,
                padding: const EdgeInsets.all(18),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'PAUSED',
                      style: pixelText(size: 24, color: PixelColors.gold, letterSpacing: 3),
                    ),
                    const SizedBox(height: 14),
                    _StatRow('HERO', '${g.hero.name} (${g.arena.name})'),
                    _StatRow('VIP / GEAR', 'VIP ${save.vipLevel} • ${save.equippedRpgItems.length}/6 RPG'),
                    _StatRow('HP', '${g.hp.round()} / ${b.maxHp.round()}'),
                    _StatRow('DAMAGE POWER', '${(b.damageMultiplier * 100).round()}%'),
                    _StatRow('DEFENSE (DR)', '${(b.damageReduction * 100).round()}%'),
                    _StatRow('CRIT CHANCE', '${(b.critChance * 100).round()}%'),
                    _StatRow('COOLDOWN', '${(b.cooldownMultiplier * 100).round()}%'),
                    _StatRow('MOVE SPEED', '${b.moveSpeed.round()}'),
                    const Divider(color: PixelColors.borderLight, height: 22),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('8-BIT MUSIC', style: pixelText(size: 12)),
                        Switch(
                          value: save.bgmEnabled,
                          activeThumbColor: PixelColors.gold,
                          onChanged: (v) async {
                            await save.setBgmEnabled(v);
                            await AudioManager.instance.setBgmEnabled(v);
                            if (mounted) setState(() {});
                          },
                        ),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('SOUND FX', style: pixelText(size: 12)),
                        Switch(
                          value: save.sfxEnabled,
                          activeThumbColor: PixelColors.gold,
                          onChanged: (v) async {
                            await save.setSfxEnabled(v);
                            AudioManager.instance.setSfxEnabled(v);
                            if (mounted) setState(() {});
                          },
                        ),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('LITE 60FPS MODE', style: pixelText(size: 12, color: PixelColors.cyan)),
                        Switch(
                          value: save.lowGraphicsMode,
                          activeThumbColor: PixelColors.cyan,
                          onChanged: (v) async {
                            await save.setLowGraphicsMode(v);
                            if (mounted) setState(() {});
                          },
                        ),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('DAMAGE NUMBERS', style: pixelText(size: 12, color: PixelColors.gold)),
                        Switch(
                          value: save.showDamageNumbers,
                          activeThumbColor: PixelColors.gold,
                          onChanged: (v) async {
                            await save.setShowDamageNumbers(v);
                            if (mounted) setState(() {});
                          },
                        ),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('SHOW FPS', style: pixelText(size: 12, color: PixelColors.emerald)),
                        Switch(
                          value: save.showFps,
                          activeThumbColor: PixelColors.emerald,
                          onChanged: (v) async {
                            await save.setShowFps(v);
                            if (mounted) setState(() {});
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    PixelButton(
                      label: 'RESUME BATTLE',
                      icon: Icons.play_arrow,
                      color: PixelColors.emerald,
                      borderColor: const Color(0xFFA8F46E),
                      onPressed: g.togglePause,
                    ),
                    const SizedBox(height: 10),
                    PixelButton(
                      label: 'RETURN TO SANCTUARY',
                      icon: Icons.exit_to_app,
                      color: PixelColors.crimson,
                      borderColor: const Color(0xFFFF8A8A),
                      onPressed: () {
                        AudioManager.instance.stopBgm();
                        g.persistRunProgress(victory: g.victoryAchieved);
                        g.onExitToMenu();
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

class _StatRow extends StatelessWidget {
  final String label;
  final String value;

  const _StatRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: pixelText(size: 11, color: PixelColors.textMuted)),
          Text(value, style: pixelText(size: 11, color: PixelColors.textPrimary)),
        ],
      ),
    );
  }
}
