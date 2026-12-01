import '../systems/save_manager.dart';
import 'enemies_data.dart';
import 'story_data.dart';

class AchievementDef {
  final String id;
  final LText title;
  final LText description;
  final LText rewardTitle;
  final int goldReward;
  final int target;
  final int Function(SaveManager save) progress;

  const AchievementDef({
    required this.id,
    required this.title,
    required this.description,
    required this.rewardTitle,
    required this.goldReward,
    required this.target,
    required this.progress,
  });

  bool isCompleted(SaveManager save) => progress(save) >= target;
}

final List<AchievementDef> kAchievements = [
  AchievementDef(
    id: 'slayer_100',
    title: const LText(id: 'Pemburu Bara I', en: 'Ember Hunter I'),
    description: const LText(id: 'Kalahkan 100 monster total.', en: 'Slay 100 monsters in total.'),
    rewardTitle: const LText(id: 'Sparkbearer', en: 'Sparkbearer'),
    goldReward: 80,
    target: 100,
    progress: (s) => s.totalKills,
  ),
  AchievementDef(
    id: 'slayer_500',
    title: const LText(id: 'Pemburu Bara II', en: 'Ember Hunter II'),
    description: const LText(id: 'Kalahkan 500 monster total.', en: 'Slay 500 monsters in total.'),
    rewardTitle: const LText(id: 'Horde Breaker', en: 'Horde Breaker'),
    goldReward: 150,
    target: 500,
    progress: (s) => s.totalKills,
  ),
  AchievementDef(
    id: 'slayer_2000',
    title: const LText(id: 'Pembasmi Legiun', en: 'Legion Vanquisher'),
    description: const LText(id: 'Kalahkan 2.000 monster total.', en: 'Slay 2,000 monsters in total.'),
    rewardTitle: const LText(id: 'Ashen Reaper', en: 'Ashen Reaper'),
    goldReward: 300,
    target: 2000,
    progress: (s) => s.totalKills,
  ),
  AchievementDef(
    id: 'act1_clear',
    title: const LText(id: 'Penjaga Makam', en: 'Crypt Conqueror'),
    description: const LText(id: 'Tamatkan Act I: Ashen Crypt.', en: 'Clear Act I: Ashen Crypt.'),
    rewardTitle: const LText(id: 'Crypt Walker', en: 'Crypt Walker'),
    goldReward: 100,
    target: 1,
    progress: (s) => s.completedActs.contains('crypt') ? 1 : 0,
  ),
  AchievementDef(
    id: 'act2_clear',
    title: const LText(id: 'Pemecah Kabut', en: 'Mist Piercer'),
    description: const LText(id: 'Tamatkan Act II: Cursed Forest.', en: 'Clear Act II: Cursed Forest.'),
    rewardTitle: const LText(id: 'Forest Bane', en: 'Forest Bane'),
    goldReward: 140,
    target: 1,
    progress: (s) => s.completedActs.contains('forest') ? 1 : 0,
  ),
  AchievementDef(
    id: 'act3_clear',
    title: const LText(id: 'Penakluk Citadel', en: 'Citadel Breaker'),
    description: const LText(id: 'Tamatkan Act III: Obsidian Citadel.', en: 'Clear Act III: Obsidian Citadel.'),
    rewardTitle: const LText(id: 'Dreadlord Slayer', en: 'Dreadlord Slayer'),
    goldReward: 180,
    target: 1,
    progress: (s) => s.completedActs.contains('citadel') ? 1 : 0,
  ),
  AchievementDef(
    id: 'act4_clear',
    title: const LText(id: 'Peleleh Es Abadi', en: 'Frost Shatterer'),
    description: const LText(id: 'Tamatkan Act IV: Frozen Sanctum.', en: 'Clear Act IV: Frozen Sanctum.'),
    rewardTitle: const LText(id: 'Glacial Bane', en: 'Glacial Bane'),
    goldReward: 240,
    target: 1,
    progress: (s) => s.completedActs.contains('sanctum') ? 1 : 0,
  ),
  AchievementDef(
    id: 'act5_true_ending',
    title: const LText(id: 'Penyelamat Kerajaan Valen', en: 'Savior of Valen'),
    description: const LText(id: 'Tamatkan Act V: Abyssal Rift & buka Movie Ending!', en: 'Clear Act V: Abyssal Rift & unlock the Movie Ending!'),
    rewardTitle: const LText(id: 'Eternal Ember', en: 'Eternal Ember'),
    goldReward: 400,
    target: 1,
    progress: (s) => s.completedActs.contains('rift') ? 1 : 0,
  ),
  AchievementDef(
    id: 'evo_first',
    title: const LText(id: 'Kebangkitan Relic', en: 'Relic Awakening'),
    description: const LText(id: 'Evolusikan 1 senjata ke bentuk maksimal.', en: 'Evolve 1 weapon to its ultimate form.'),
    rewardTitle: const LText(id: 'Relic Seeker', en: 'Relic Seeker'),
    goldReward: 100,
    target: 1,
    progress: (s) => s.unlockedEvolutions.length,
  ),
  AchievementDef(
    id: 'evo_master',
    title: const LText(id: 'Master Evolusi', en: 'Evolution Master'),
    description: const LText(id: 'Buka 4 evolusi senjata berbeda.', en: 'Unlock 4 different weapon evolutions.'),
    rewardTitle: const LText(id: 'Arcane Forgemaster', en: 'Arcane Forgemaster'),
    goldReward: 250,
    target: 4,
    progress: (s) => s.unlockedEvolutions.length,
  ),
  AchievementDef(
    id: 'all_heroes',
    title: const LText(id: 'Tiga Pewaris Bara', en: 'The Three Shardbearers'),
    description: const LText(id: 'Buka seluruh 3 Hero (Kael, Lyra, Vex).', en: 'Unlock all 3 playable Heroes (Kael, Lyra, Vex).'),
    rewardTitle: const LText(id: 'Vanguard Commander', en: 'Vanguard Commander'),
    goldReward: 220,
    target: 3,
    progress: (s) => s.unlockedHeroes.length,
  ),
  AchievementDef(
    id: 'bestiary_complete',
    title: const LText(id: 'Sejarawan Kronik', en: 'Grand Chronicler'),
    description: const LText(id: 'Lengkapi seluruh 10 entri Bestiary.', en: 'Complete all 10 Bestiary entries.'),
    rewardTitle: const LText(id: 'Lorekeeper', en: 'Lorekeeper'),
    goldReward: 260,
    target: EnemyKind.values.length,
    progress: (s) => s.discoveredEnemies.length,
  ),
  AchievementDef(
    id: 'endless_10m',
    title: const LText(id: 'Legenda Endless', en: 'Endless Survivor'),
    description: const LText(id: 'Bertahan hidup minimal 10 menit dalam satu run.', en: 'Survive at least 10 minutes in a single run.'),
    rewardTitle: const LText(id: 'Timeless Legend', en: 'Timeless Legend'),
    goldReward: 260,
    target: 600,
    progress: (s) => s.bestSurvivalSeconds,
  ),
  AchievementDef(
    id: 'nightmare_first',
    title: const LText(id: 'Penantang Mimpi Buruk', en: 'Nightmare Challenger'),
    description: const LText(id: 'Tamatkan 1 Act dalam Nightmare Mode.', en: 'Clear any 1 Act on Nightmare Mode.'),
    rewardTitle: const LText(id: 'Nightmare Walker', en: 'Nightmare Walker'),
    goldReward: 250,
    target: 1,
    progress: (s) => s.nightmareCompletedActs.length,
  ),
  AchievementDef(
    id: 'nightmare_master',
    title: const LText(id: 'Penguasa Kegelapan', en: 'Lord of Nightmares'),
    description: const LText(id: 'Tamatkan seluruh 5 Act dalam Nightmare Mode.', en: 'Clear all 5 Acts on Nightmare Mode.'),
    rewardTitle: const LText(id: 'Ascended Sovereign', en: 'Ascended Sovereign'),
    goldReward: 500,
    target: 5,
    progress: (s) => s.nightmareCompletedActs.length,
  ),
];
