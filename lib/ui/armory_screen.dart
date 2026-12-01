import 'package:material_ui/material_ui.dart';
import '../game/systems/audio_manager.dart';
import '../game/systems/save_manager.dart';
import 'pixel_theme.dart';

class ArmoryScreen extends StatelessWidget {
  final SaveManager saveManager;

  const ArmoryScreen({super.key, required this.saveManager});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: saveManager,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: PixelColors.bgDeep,
          body: SafeArea(
            child: Column(
              children: [
                // Top Bar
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
                          'SANCTUARY ARMORY',
                          style: pixelText(size: 18, color: PixelColors.gold, letterSpacing: 1.8),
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

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    'PERMANENT BLESSINGS THAT EMPOWER EVERY HERO',
                    style: pixelText(size: 10, color: PixelColors.textMuted),
                  ),
                ),
                const SizedBox(height: 10),

                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(14, 4, 14, 24),
                    itemCount: kMetaUpgrades.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final def = kMetaUpgrades[index];
                      final rank = saveManager.rankOf(def.id);
                      final maxed = rank >= def.maxRank;
                      final cost = def.costForRank(rank);
                      final canAfford = !maxed && saveManager.gold >= cost;

                      return PixelPanel(
                        borderColor: maxed
                            ? PixelColors.gold
                            : (canAfford ? PixelColors.ember : PixelColors.borderLight),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    def.name.toUpperCase(),
                                    style: pixelText(size: 14, color: PixelColors.textPrimary),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    def.description,
                                    style: pixelText(
                                      size: 11,
                                      color: PixelColors.textMuted,
                                      weight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: List.generate(def.maxRank, (i) {
                                      final filled = i < rank;
                                      return Container(
                                        width: 18,
                                        height: 8,
                                        margin: const EdgeInsets.only(right: 4),
                                        decoration: BoxDecoration(
                                          color: filled ? PixelColors.gold : PixelColors.bgDeep,
                                          border: Border.all(
                                            color: filled
                                                ? PixelColors.gold
                                                : PixelColors.borderLight,
                                            width: 1.5,
                                          ),
                                        ),
                                      );
                                    }),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            SizedBox(
                              width: 104,
                              child: PixelButton(
                                label: maxed ? 'MAXED' : '${cost}G',
                                height: 42,
                                fontSize: 12,
                                color: maxed
                                    ? PixelColors.panelMid
                                    : (canAfford ? PixelColors.ember : PixelColors.panelMid),
                                borderColor: maxed
                                    ? PixelColors.gold
                                    : (canAfford ? PixelColors.gold : PixelColors.borderLight),
                                onPressed: canAfford
                                    ? () async {
                                        final ok = await saveManager.purchaseMetaUpgrade(def);
                                        if (ok) {
                                          AudioManager.instance.playSfx('level_up', volume: 0.4);
                                        }
                                      }
                                    : null,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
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
