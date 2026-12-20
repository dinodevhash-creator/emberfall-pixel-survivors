import 'package:material_ui/material_ui.dart';
import '../game/data/passives_data.dart';
import '../game/data/retention_data.dart';
import '../game/data/weapons_data.dart';
import '../game/emberfall_game.dart';
import 'pixel_theme.dart';

class HudOverlay extends StatelessWidget {
  final EmberfallGame game;

  const HudOverlay({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: ValueListenableBuilder<HudSnapshot>(
        valueListenable: game.hudNotifier,
        builder: (context, hud, _) {
          final xpPct = (hud.xp / hud.xpToNext).clamp(0.0, 1.0);
          return IgnorePointer(
            ignoring: false,
            child: Stack(
              fit: StackFit.expand,
              children: [
              // Subtle red danger border when HP is critical (or golden glow during Ember Fever!)
              if (hud.lowHp || hud.feverTimer > 0)
                IgnorePointer(
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: hud.lowHp
                            ? PixelColors.crimson.withValues(alpha: 0.55)
                            : PixelColors.gold.withValues(alpha: 0.45),
                        width: hud.lowHp ? 6 : 4,
                      ),
                    ),
                  ),
                ),

              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(10, 6, 10, 0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Full-width crisp XP bar
                      Container(
                        height: 14,
                        decoration: BoxDecoration(
                          color: PixelColors.borderDark,
                          border: Border.all(color: PixelColors.borderLight, width: 2),
                        ),
                        child: Stack(
                          children: [
                            FractionallySizedBox(
                              widthFactor: xpPct,
                              child: Container(
                                decoration: const BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [Color(0xFF2B8ED8), PixelColors.cyan],
                                  ),
                                ),
                              ),
                            ),
                            Center(
                              child: Text(
                                'LV ${hud.level}',
                                style: pixelText(size: 9, letterSpacing: 1.2),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),

                      // Top stats strip: Kills | Timer | Gold + Pause
                      Row(
                        children: [
                          _StatChip(
                            icon: Icons.whatshot,
                            iconColor: PixelColors.ember,
                            text: '${hud.kills}',
                          ),
                          const SizedBox(width: 6),
                          _StatChip(
                            icon: Icons.monetization_on,
                            iconColor: PixelColors.gold,
                            text: '${hud.gold}',
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                            decoration: BoxDecoration(
                              color: PixelColors.panelDark.withValues(alpha: 0.9),
                              border: Border.all(
                                color: hud.endlessMode ? PixelColors.violet : PixelColors.gold,
                                width: 2,
                              ),
                            ),
                            child: Text(
                              hud.endlessMode
                                  ? '∞ ${formatTime(hud.elapsedSeconds)}'
                                  : formatTime(hud.elapsedSeconds),
                              style: pixelText(
                                size: 15,
                                color: hud.endlessMode ? PixelColors.cyan : PixelColors.gold,
                              ),
                            ),
                          ),
                          const Spacer(),
                          GestureDetector(
                            onTap: game.togglePause,
                            child: Container(
                              width: 36,
                              height: 34,
                              decoration: BoxDecoration(
                                color: PixelColors.panelDark.withValues(alpha: 0.92),
                                border: Border.all(color: PixelColors.borderLight, width: 2),
                              ),
                              child: const Icon(
                                Icons.pause,
                                color: PixelColors.textPrimary,
                                size: 20,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 6),

                      // Compact active Weapons/Passives row + Kill Combo / Ember Fever / Mutator badge
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Wrap(
                              spacing: 4,
                              runSpacing: 4,
                              children: [
                                ...game.build.weaponLevels.entries.map((e) {
                                  final def = kWeapons[e.key]!;
                                  final evolved = game.build.isEvolved(e.key);
                                  return _SlotBadge(
                                    asset: def.iconAsset,
                                    badge: evolved ? '★' : '${e.value}',
                                    borderColor: evolved ? PixelColors.gold : def.accentColor,
                                  );
                                }),
                                ...game.build.passiveLevels.entries.map((e) {
                                  final def = kPassives[e.key]!;
                                  return _SlotBadge(
                                    asset: def.iconAsset,
                                    badge: '${e.value}',
                                    borderColor: PixelColors.borderLight,
                                  );
                                }),
                              ],
                            ),
                          ),
                          if (hud.feverTimer > 0 ||
                              hud.killCombo >= 5 ||
                              hud.mutatorName != null ||
                              game.saveManager.showFps)
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                if (game.saveManager.showFps)
                                  Container(
                                    margin: const EdgeInsets.only(bottom: 4),
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: PixelColors.bgDeep.withValues(alpha: 0.85),
                                      border: Border.all(
                                        color: hud.fps >= 50
                                            ? PixelColors.emerald
                                            : (hud.fps >= 35
                                                ? PixelColors.gold
                                                : PixelColors.crimson),
                                        width: 1.4,
                                      ),
                                    ),
                                    child: Text(
                                      '${hud.fps} FPS',
                                      style: pixelText(
                                        size: 8.5,
                                        color: hud.fps >= 50
                                            ? PixelColors.emerald
                                            : (hud.fps >= 35
                                                ? PixelColors.gold
                                                : PixelColors.crimson),
                                      ),
                                    ),
                                  ),
                                if (hud.feverTimer > 0)
                                  Container(
                                    margin: const EdgeInsets.only(bottom: 4),
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: PixelColors.goldDark.withValues(alpha: 0.92),
                                      border: Border.all(color: PixelColors.gold, width: 1.8),
                                    ),
                                    child: Text(
                                      'FEVER ${hud.feverTimer.ceil()}s ★',
                                      style: pixelText(size: 10, color: PixelColors.textPrimary),
                                    ),
                                  ),
                                if (hud.killCombo >= 5)
                                  Container(
                                    margin: const EdgeInsets.only(bottom: 4),
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: PixelColors.bgDeep.withValues(alpha: 0.88),
                                      border: Border.all(
                                        color: hud.killCombo >= 35
                                            ? PixelColors.gold
                                            : PixelColors.ember,
                                        width: 1.6,
                                      ),
                                    ),
                                    child: Text(
                                      '${hud.killCombo}x ${comboRankLabel(hud.killCombo)}',
                                      style: pixelText(
                                        size: 10,
                                        color: hud.killCombo >= 35
                                            ? PixelColors.gold
                                            : PixelColors.ember,
                                      ),
                                    ),
                                  ),
                                if (hud.mutatorName != null)
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: const Color(0xCC2A1442),
                                      border: Border.all(color: PixelColors.violet, width: 1.4),
                                    ),
                                    child: Text(
                                      hud.mutatorName!,
                                      style: pixelText(size: 8.5, color: PixelColors.cyan),
                                    ),
                                  ),
                              ],
                            ),
                        ],
                      ),

                      // Boss HP bar
                      if (hud.bossName != null) ...[
                        const SizedBox(height: 10),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: PixelColors.panelDark.withValues(alpha: 0.92),
                            border: Border.all(color: PixelColors.crimson, width: 2),
                          ),
                          child: Column(
                            children: [
                              Text(
                                hud.bossName!.toUpperCase(),
                                style: pixelText(size: 11, color: PixelColors.gold),
                              ),
                              const SizedBox(height: 4),
                              Container(
                                height: 10,
                                color: Colors.black,
                                child: FractionallySizedBox(
                                  alignment: Alignment.centerLeft,
                                  widthFactor: hud.bossHpPct,
                                  child: Container(color: PixelColors.crimson),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],

                      // Event Announcement Banner
                      if (hud.bannerText != null) ...[
                        const SizedBox(height: 16),
                        IgnorePointer(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                            decoration: BoxDecoration(
                              color: PixelColors.bgDeep.withValues(alpha: 0.88),
                              border: Border.all(color: PixelColors.gold, width: 2),
                            ),
                            child: Text(
                              hud.bannerText!,
                              textAlign: TextAlign.center,
                              style: pixelText(size: 12, color: PixelColors.gold),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              // Non-blocking Retro RPG Dialogue Box for boss/hero story moments
              if (hud.activeDialogue != null)
                Positioned(
                  left: 12,
                  right: 12,
                  bottom: 20,
                  child: SafeArea(
                    top: false,
                    child: IgnorePointer(
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: PixelColors.bgDeep.withValues(alpha: 0.90),
                          border: Border.all(
                            color: hud.activeDialogue!.accentColor,
                            width: 2,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: PixelColors.panelDark,
                                border: Border.all(
                                  color: hud.activeDialogue!.accentColor,
                                  width: 1.8,
                                ),
                              ),
                              child: Center(
                                child: PixelSpriteIcon(
                                  assetName: hud.activeDialogue!.portraitAsset,
                                  size: 36,
                                  isFourFrameStrip: hud.activeDialogue!.isFourFrameStrip,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    hud.activeDialogue!.speaker,
                                    style: pixelText(
                                      size: 11,
                                      color: hud.activeDialogue!.accentColor,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    hud.activeDialogue!.text,
                                    style: pixelText(
                                      size: 11,
                                      color: PixelColors.textPrimary,
                                      weight: FontWeight.w600,
                                      letterSpacing: 0.2,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
        },
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String text;

  const _StatChip({
    required this.icon,
    required this.iconColor,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
      decoration: BoxDecoration(
        color: PixelColors.panelDark.withValues(alpha: 0.88),
        border: Border.all(color: PixelColors.borderLight, width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: iconColor),
          const SizedBox(width: 4),
          Text(text, style: pixelText(size: 11)),
        ],
      ),
    );
  }
}

class _SlotBadge extends StatelessWidget {
  final String asset;
  final String badge;
  final Color borderColor;

  const _SlotBadge({
    required this.asset,
    required this.badge,
    required this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        color: PixelColors.bgDeep.withValues(alpha: 0.9),
        border: Border.all(color: borderColor, width: 1.8),
      ),
      child: Stack(
        children: [
          Center(child: PixelSpriteIcon(assetName: asset, size: 22)),
          Positioned(
            right: 1,
            bottom: 0,
            child: Text(
              badge,
              style: pixelText(
                size: 9,
                color: badge == '★' ? PixelColors.gold : PixelColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
