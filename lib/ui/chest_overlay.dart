import 'package:material_ui/material_ui.dart';
import '../game/emberfall_game.dart';
import 'pixel_theme.dart';

class ChestOverlay extends StatelessWidget {
  final EmberfallGame game;

  const ChestOverlay({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xD4090612),
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: PixelPanel(
                borderColor: PixelColors.gold,
                padding: const EdgeInsets.all(18),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const PixelSpriteIcon(assetName: 'chest.png', size: 64),
                    const SizedBox(height: 10),
                    Text(
                      'TREASURE CHEST!',
                      style: pixelText(size: 20, color: PixelColors.gold, letterSpacing: 2),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '+35 BONUS GOLD & RELIC BLESSINGS',
                      style: pixelText(size: 11, color: PixelColors.cyan),
                    ),
                    const SizedBox(height: 16),
                    for (final reward in game.chestRewards) ...[
                      Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: PixelColors.panelMid,
                          border: Border.all(color: PixelColors.goldDark, width: 2),
                        ),
                        child: Row(
                          children: [
                            PixelSpriteIcon(assetName: reward.iconAsset, size: 36),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${reward.title.toUpperCase()} (${reward.badge})',
                                    style: pixelText(size: 12, color: PixelColors.gold),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    reward.subtitle,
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
                    ],
                    const SizedBox(height: 10),
                    PixelButton(
                      label: 'CLAIM TREASURE',
                      icon: Icons.auto_awesome,
                      color: PixelColors.goldDark,
                      borderColor: PixelColors.gold,
                      onPressed: game.closeChestOverlay,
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
