import 'package:material_ui/material_ui.dart';
import '../game/data/achievements_data.dart';
import '../game/systems/audio_manager.dart';
import '../game/systems/save_manager.dart';
import 'pixel_theme.dart';

class AchievementsScreen extends StatelessWidget {
  final SaveManager saveManager;

  const AchievementsScreen({super.key, required this.saveManager});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: saveManager,
      builder: (context, _) {
        final lang = saveManager.storyLanguage;
        final claimedCount = saveManager.claimedAchievements.length;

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
                          lang == 'id' ? 'MISI & PRESTASI' : 'QUESTS & FEATS',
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

                // Current Survivor Title Banner
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 2, 14, 10),
                  child: PixelPanel(
                    color: const Color(0xFF23173B),
                    borderColor: PixelColors.cyan,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    child: Row(
                      children: [
                        const Icon(Icons.military_tech, color: PixelColors.gold, size: 28),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                lang == 'id' ? 'GELAR AKTIF' : 'ACTIVE TITLE',
                                style: pixelText(size: 9, color: PixelColors.textMuted),
                              ),
                              Text(
                                saveManager.currentPlayerTitle(lang).toUpperCase(),
                                style: pixelText(size: 13, color: PixelColors.gold),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '$claimedCount / ${kAchievements.length}',
                          style: pixelText(size: 13, color: PixelColors.cyan),
                        ),
                      ],
                    ),
                  ),
                ),

                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(14, 2, 14, 24),
                    itemCount: kAchievements.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final def = kAchievements[index];
                      final current = def.progress(saveManager).clamp(0, def.target);
                      final pct = (current / def.target).clamp(0.0, 1.0);
                      final completed = def.isCompleted(saveManager);
                      final claimed = saveManager.claimedAchievements.contains(def.id);

                      return PixelPanel(
                        borderColor: claimed
                            ? PixelColors.emerald
                            : (completed ? PixelColors.gold : PixelColors.borderLight),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    def.title.of(lang).toUpperCase(),
                                    style: pixelText(
                                      size: 13,
                                      color: claimed
                                          ? PixelColors.emerald
                                          : (completed ? PixelColors.gold : PixelColors.textPrimary),
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    def.description.of(lang),
                                    style: pixelText(
                                      size: 10,
                                      color: PixelColors.textMuted,
                                      weight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  // Crisp progress bar
                                  Container(
                                    height: 9,
                                    decoration: BoxDecoration(
                                      color: PixelColors.bgDeep,
                                      border: Border.all(color: PixelColors.borderLight, width: 1),
                                    ),
                                    child: FractionallySizedBox(
                                      alignment: Alignment.centerLeft,
                                      widthFactor: pct,
                                      child: Container(
                                        color: claimed
                                            ? PixelColors.emerald
                                            : (completed ? PixelColors.gold : PixelColors.cyan),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '$current / ${def.target}  •  ${lang == 'id' ? 'Gelar' : 'Title'}: ${def.rewardTitle.of(lang)}',
                                    style: pixelText(
                                      size: 9,
                                      color: PixelColors.cyan,
                                      weight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            SizedBox(
                              width: 98,
                              child: PixelButton(
                                label: claimed
                                    ? (lang == 'id' ? 'SELESAI' : 'CLAIMED')
                                    : '+${def.goldReward}G',
                                height: 40,
                                fontSize: 11,
                                color: claimed
                                    ? PixelColors.panelMid
                                    : (completed ? PixelColors.goldDark : PixelColors.panelMid),
                                borderColor: claimed
                                    ? PixelColors.emerald
                                    : (completed ? PixelColors.gold : PixelColors.borderLight),
                                onPressed: (completed && !claimed)
                                    ? () async {
                                        final ok = await saveManager.claimAchievement(def);
                                        if (ok) AudioManager.instance.playSfx('chest', volume: 0.45);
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
