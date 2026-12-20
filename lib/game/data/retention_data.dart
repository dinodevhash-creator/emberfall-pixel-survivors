import 'dart:math';
import 'package:material_ui/material_ui.dart';
import 'story_data.dart';

// ---------------------------------------------------------------------------
// 1. 7-Day Daily Login Streak Calendar
// ---------------------------------------------------------------------------

class DailyLoginRewardDef {
  final int day; // 1..7
  final int baseGold;
  final int vipPoints;
  final LText label;

  const DailyLoginRewardDef({
    required this.day,
    required this.baseGold,
    this.vipPoints = 0,
    required this.label,
  });

  int goldForCycle(int cycleIndex) {
    final mult = 1.0 + (cycleIndex.clamp(0, 5) * 0.20);
    return (baseGold * mult).round();
  }
}

const List<DailyLoginRewardDef> kDailyLoginRewards = [
  DailyLoginRewardDef(day: 1, baseGold: 150, label: LText(id: 'Hari 1', en: 'Day 1')),
  DailyLoginRewardDef(day: 2, baseGold: 250, label: LText(id: 'Hari 2', en: 'Day 2')),
  DailyLoginRewardDef(day: 3, baseGold: 400, label: LText(id: 'Hari 3', en: 'Day 3')),
  DailyLoginRewardDef(day: 4, baseGold: 600, label: LText(id: 'Hari 4', en: 'Day 4')),
  DailyLoginRewardDef(day: 5, baseGold: 850, label: LText(id: 'Hari 5', en: 'Day 5')),
  DailyLoginRewardDef(day: 6, baseGold: 1200, label: LText(id: 'Hari 6', en: 'Day 6')),
  DailyLoginRewardDef(
    day: 7,
    baseGold: 2500,
    vipPoints: 50,
    label: LText(id: 'Hari 7 ★', en: 'Day 7 ★'),
  ),
];

// ---------------------------------------------------------------------------
// 2. 3 Daily Bounties + Daily Bonus Chest
// ---------------------------------------------------------------------------

enum DailyBountyType {
  slayEnemies,
  reachCombo,
  collectGold,
  surviveSeconds,
  evolveWeapon,
  reachLevel,
}

class DailyBountyDef {
  final String id;
  final DailyBountyType type;
  final int target;
  final int goldReward;
  final int passXpReward;
  final LText title;

  const DailyBountyDef({
    required this.id,
    required this.type,
    required this.target,
    required this.goldReward,
    required this.passXpReward,
    required this.title,
  });
}

const int kDailyChestGold = 600;
const int kDailyChestVipPoints = 25;
const int kDailyChestPassXp = 150;

const List<DailyBountyDef> kDailyBountyPool = [
  DailyBountyDef(
    id: 'bounty_slay_100',
    type: DailyBountyType.slayEnemies,
    target: 100,
    goldReward: 200,
    passXpReward: 60,
    title: LText(id: 'Kalahkan 100 Musuh', en: 'Slay 100 Monsters'),
  ),
  DailyBountyDef(
    id: 'bounty_combo_30',
    type: DailyBountyType.reachCombo,
    target: 30,
    goldReward: 250,
    passXpReward: 70,
    title: LText(id: 'Capai Combo 30x dalam 1 Run', en: 'Reach 30x Kill Combo in 1 Run'),
  ),
  DailyBountyDef(
    id: 'bounty_gold_150',
    type: DailyBountyType.collectGold,
    target: 150,
    goldReward: 200,
    passXpReward: 60,
    title: LText(id: 'Kumpulkan 150 Gold di Pertarungan', en: 'Collect 150 Gold in Combat'),
  ),
  DailyBountyDef(
    id: 'bounty_survive_180',
    type: DailyBountyType.surviveSeconds,
    target: 180,
    goldReward: 250,
    passXpReward: 70,
    title: LText(id: 'Bertahan Hidup 3 Menit (Total)', en: 'Survive 3 Minutes Total'),
  ),
  DailyBountyDef(
    id: 'bounty_evolve_1',
    type: DailyBountyType.evolveWeapon,
    target: 1,
    goldReward: 350,
    passXpReward: 90,
    title: LText(id: 'Evolusikan 1 Senjata', en: 'Evolve 1 Weapon'),
  ),
  DailyBountyDef(
    id: 'bounty_level_8',
    type: DailyBountyType.reachLevel,
    target: 8,
    goldReward: 250,
    passXpReward: 70,
    title: LText(id: 'Capai Level 8 dalam 1 Run', en: 'Reach Level 8 in 1 Run'),
  ),
];

int _dateSeed(String dateKey) {
  int h = 2166136261;
  for (int i = 0; i < dateKey.length; i++) {
    h ^= dateKey.codeUnitAt(i);
    h = (h * 16777619) & 0x7FFFFFFF;
  }
  return h;
}

/// Deterministically selects 3 distinct daily bounties for the given local YYYY-MM-DD key.
List<DailyBountyDef> dailyBountiesForDate(String dateKey) {
  final pool = List<DailyBountyDef>.from(kDailyBountyPool);
  final rng = Random(_dateSeed(dateKey));
  for (int i = pool.length - 1; i > 0; i--) {
    final j = rng.nextInt(i + 1);
    final tmp = pool[i];
    pool[i] = pool[j];
    pool[j] = tmp;
  }
  return pool.take(3).toList();
}

// ---------------------------------------------------------------------------
// 3. Daily Trial Mutators (Rotating Daily Challenge Mode)
// ---------------------------------------------------------------------------

class DailyMutatorDef {
  final String id;
  final LText name;
  final LText description;
  final Color accentColor;
  final double playerDamageMultBonus;
  final double playerMaxHpMult;
  final double playerMoveSpeedBonus;
  final double playerCooldownReduction;
  final double playerCritChanceBonus;
  final double playerCritDamageBonus;
  final double goldMultBonus;
  final double xpMultBonus;
  final double enemyHpMult;
  final double enemySpeedMult;
  final double swarmCapMult;

  const DailyMutatorDef({
    required this.id,
    required this.name,
    required this.description,
    required this.accentColor,
    this.playerDamageMultBonus = 0,
    this.playerMaxHpMult = 1.0,
    this.playerMoveSpeedBonus = 0,
    this.playerCooldownReduction = 0,
    this.playerCritChanceBonus = 0,
    this.playerCritDamageBonus = 0,
    this.goldMultBonus = 0,
    this.xpMultBonus = 0,
    this.enemyHpMult = 1.0,
    this.enemySpeedMult = 1.0,
    this.swarmCapMult = 1.0,
  });
}

const int kDailyTrialClearGold = 800;
const int kDailyTrialClearPassXp = 200;

const List<DailyMutatorDef> kDailyMutators = [
  DailyMutatorDef(
    id: 'glass_cannon',
    name: LText(id: 'GLASS CANNON', en: 'GLASS CANNON'),
    description: LText(
      id: '+100% ATK Damage, tetapi -35% Max HP! Bunuh musuh sebelum tersentuh.',
      en: '+100% ATK Damage, but -35% Max HP! Melt monsters before they touch you.',
    ),
    accentColor: Color(0xFFFF3855),
    playerDamageMultBonus: 1.00,
    playerMaxHpMult: 0.65,
  ),
  DailyMutatorDef(
    id: 'gold_rush',
    name: LText(id: 'GOLD RUSH', en: 'GOLD RUSH'),
    description: LText(
      id: '+150% Gold Drop! Namun musuh berlari +25% lebih cepat.',
      en: '+150% Gold Drop! Enemies charge +25% faster.',
    ),
    accentColor: Color(0xFFFFD444),
    goldMultBonus: 1.50,
    enemySpeedMult: 1.25,
  ),
  DailyMutatorDef(
    id: 'hyper_haste',
    name: LText(id: 'HYPER HASTE', en: 'HYPER HASTE'),
    description: LText(
      id: '-30% Cooldown & +25% Speed! Gelombang musuh +30% lebih padat.',
      en: '-30% Cooldown & +25% Move Speed! Enemy swarms are +30% denser.',
    ),
    accentColor: Color(0xFF5CE1E6),
    playerCooldownReduction: 0.30,
    playerMoveSpeedBonus: 0.25,
    swarmCapMult: 1.30,
  ),
  DailyMutatorDef(
    id: 'titan_horde',
    name: LText(id: 'TITAN HORDE', en: 'TITAN HORDE'),
    description: LText(
      id: 'HP Musuh +45%, tapi +100% XP Gain — Evolusi senjata kilat!',
      en: 'Enemies have +45% HP, but +100% XP Gain — Turbo weapon evolutions!',
    ),
    accentColor: Color(0xFFA855F7),
    enemyHpMult: 1.45,
    xpMultBonus: 1.00,
  ),
  DailyMutatorDef(
    id: 'crit_frenzy',
    name: LText(id: 'CRIT FRENZY', en: 'CRIT FRENZY'),
    description: LText(
      id: '+35% Crit Chance & +60% Crit Damage! Hujan angka kritikal emas.',
      en: '+35% Crit Chance & +60% Crit Damage! Rain golden critical numbers.',
    ),
    accentColor: Color(0xFFF67E24),
    playerCritChanceBonus: 0.35,
    playerCritDamageBonus: 0.60,
  ),
];

DailyMutatorDef dailyMutatorForDate(String dateKey) {
  final idx = _dateSeed(dateKey) % kDailyMutators.length;
  return kDailyMutators[idx];
}

// ---------------------------------------------------------------------------
// 4. Survivor Pass (15 Tiers — Free Track + Royal Track for VIP 2+)
// ---------------------------------------------------------------------------

const int kPassXpPerTier = 100;
const int kMaxPassTier = 15;

class SurvivorPassTierDef {
  final int tier; // 1..15
  final int freeGold;
  final int royalGold;
  final int royalVipPoints;
  final LText? freeTitleUnlock;

  const SurvivorPassTierDef({
    required this.tier,
    required this.freeGold,
    required this.royalGold,
    this.royalVipPoints = 0,
    this.freeTitleUnlock,
  });
}

const List<SurvivorPassTierDef> kSurvivorPassTiers = [
  SurvivorPassTierDef(tier: 1, freeGold: 150, royalGold: 350, royalVipPoints: 15),
  SurvivorPassTierDef(tier: 2, freeGold: 180, royalGold: 450, royalVipPoints: 15),
  SurvivorPassTierDef(tier: 3, freeGold: 200, royalGold: 500, royalVipPoints: 20),
  SurvivorPassTierDef(tier: 4, freeGold: 220, royalGold: 550, royalVipPoints: 20),
  SurvivorPassTierDef(tier: 5, freeGold: 300, royalGold: 700, royalVipPoints: 30),
  SurvivorPassTierDef(tier: 6, freeGold: 240, royalGold: 600, royalVipPoints: 20),
  SurvivorPassTierDef(tier: 7, freeGold: 260, royalGold: 650, royalVipPoints: 25),
  SurvivorPassTierDef(tier: 8, freeGold: 280, royalGold: 700, royalVipPoints: 25),
  SurvivorPassTierDef(tier: 9, freeGold: 300, royalGold: 750, royalVipPoints: 25),
  SurvivorPassTierDef(tier: 10, freeGold: 420, royalGold: 950, royalVipPoints: 35),
  SurvivorPassTierDef(tier: 11, freeGold: 320, royalGold: 800, royalVipPoints: 25),
  SurvivorPassTierDef(tier: 12, freeGold: 340, royalGold: 850, royalVipPoints: 30),
  SurvivorPassTierDef(tier: 13, freeGold: 360, royalGold: 900, royalVipPoints: 30),
  SurvivorPassTierDef(tier: 14, freeGold: 380, royalGold: 1000, royalVipPoints: 35),
  SurvivorPassTierDef(
    tier: 15,
    freeGold: 550,
    royalGold: 1250,
    royalVipPoints: 50,
    freeTitleUnlock: LText(id: 'Juara Musim', en: 'Season Champion'),
  ),
];

// ---------------------------------------------------------------------------
// 5. Kill Combo Rank Helper
// ---------------------------------------------------------------------------

String comboRankLabel(int combo) {
  if (combo >= 100) return 'GODLIKE!';
  if (combo >= 60) return 'UNSTOPPABLE!';
  if (combo >= 35) return 'RAMPAGE!';
  if (combo >= 15) return 'SAVAGE!';
  return 'COMBO';
}
