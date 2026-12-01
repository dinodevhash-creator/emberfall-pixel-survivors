import 'package:material_ui/material_ui.dart';
import '../game/emberfall_game.dart';
import '../game/systems/upgrade_logic.dart';
import 'pixel_theme.dart';

class LevelUpOverlay extends StatelessWidget {
  final EmberfallGame game;

  const LevelUpOverlay({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    final choices = game.pendingChoices;
    return Container(
      color: const Color(0xC8090612),
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'LEVEL ${game.level}!',
                    style: pixelText(size: 26, color: PixelColors.gold, letterSpacing: 2.5),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'CHOOSE AN UPGRADE',
                    style: pixelText(size: 12, color: PixelColors.cyan, letterSpacing: 2.0),
                  ),
                  const SizedBox(height: 18),
                  for (final option in choices) ...[
                    _UpgradeCard(
                      option: option,
                      onTap: () => game.selectUpgrade(option),
                    ),
                    const SizedBox(height: 12),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _UpgradeCard extends StatelessWidget {
  final UpgradeOption option;
  final VoidCallback onTap;

  const _UpgradeCard({required this.option, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isEvo = option.kind == UpgradeOptionKind.evolution;
    final borderCol = isEvo
        ? PixelColors.gold
        : (option.kind == UpgradeOptionKind.weapon
            ? PixelColors.ember
            : PixelColors.cyan);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: PixelPanel(
          color: isEvo ? const Color(0xFF2D1C0E) : PixelColors.panelDark,
          borderColor: borderCol,
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: PixelColors.bgDeep,
                  border: Border.all(color: borderCol, width: 2),
                ),
                child: Center(
                  child: PixelSpriteIcon(assetName: option.iconAsset, size: 42),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            option.title.toUpperCase(),
                            style: pixelText(
                              size: 14,
                              color: isEvo ? PixelColors.gold : PixelColors.textPrimary,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          color: borderCol,
                          child: Text(
                            option.badge,
                            style: pixelText(
                              size: 10,
                              color: PixelColors.bgDeep,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      option.subtitle,
                      style: pixelText(
                        size: 11,
                        color: PixelColors.textMuted,
                        weight: FontWeight.w600,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
