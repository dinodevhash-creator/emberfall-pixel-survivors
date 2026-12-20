import 'package:material_ui/material_ui.dart';
import 'story_data.dart';

enum RpgItemSlot {
  weapon,
  armor,
  helmet,
  boots,
  ring,
  amulet,
}

extension RpgItemSlotExt on RpgItemSlot {
  String label(String lang) {
    final en = lang == 'en';
    switch (this) {
      case RpgItemSlot.weapon:
        return en ? 'WEAPON' : 'SENJATA';
      case RpgItemSlot.armor:
        return en ? 'ARMOR' : 'ZIRAH';
      case RpgItemSlot.helmet:
        return en ? 'HELMET' : 'MAHKOTA';
      case RpgItemSlot.boots:
        return en ? 'BOOTS' : 'SEPATU';
      case RpgItemSlot.ring:
        return en ? 'RING' : 'CINCIN';
      case RpgItemSlot.amulet:
        return en ? 'AMULET' : 'JIMAT';
    }
  }
}

class RpgStatBonus {
  final double maxHp;
  final double hpRegen;
  final double damageMult;
  final double damageReduction;
  final double moveSpeedMult;
  final double cooldownReduction;
  final double critChance;
  final double critDamage;
  final double pickupRadiusMult;
  final double goldMult;
  final double xpMult;
  final int extraRevives;
  final bool startAtLevelTwo;

  const RpgStatBonus({
    this.maxHp = 0,
    this.hpRegen = 0,
    this.damageMult = 0,
    this.damageReduction = 0,
    this.moveSpeedMult = 0,
    this.cooldownReduction = 0,
    this.critChance = 0,
    this.critDamage = 0,
    this.pickupRadiusMult = 0,
    this.goldMult = 0,
    this.xpMult = 0,
    this.extraRevives = 0,
    this.startAtLevelTwo = false,
  });

  static const RpgStatBonus zero = RpgStatBonus();

  RpgStatBonus operator +(RpgStatBonus other) {
    return RpgStatBonus(
      maxHp: maxHp + other.maxHp,
      hpRegen: hpRegen + other.hpRegen,
      damageMult: damageMult + other.damageMult,
      damageReduction: (damageReduction + other.damageReduction).clamp(0.0, 0.50),
      moveSpeedMult: moveSpeedMult + other.moveSpeedMult,
      cooldownReduction: cooldownReduction + other.cooldownReduction,
      critChance: critChance + other.critChance,
      critDamage: critDamage + other.critDamage,
      pickupRadiusMult: pickupRadiusMult + other.pickupRadiusMult,
      goldMult: goldMult + other.goldMult,
      xpMult: xpMult + other.xpMult,
      extraRevives: extraRevives + other.extraRevives,
      startAtLevelTwo: startAtLevelTwo || other.startAtLevelTwo,
    );
  }
}

class RpgItemDef {
  final String id;
  final String productId;
  final RpgItemSlot slot;
  final LText name;
  final LText statSummary;
  final String iconAsset;
  final Color accentColor;
  final String defaultPriceIdr;
  final String defaultPriceUsd;
  final int vipPointsReward;
  final RpgStatBonus bonus;

  const RpgItemDef({
    required this.id,
    required this.productId,
    required this.slot,
    required this.name,
    required this.statSummary,
    required this.iconAsset,
    required this.accentColor,
    required this.defaultPriceIdr,
    required this.defaultPriceUsd,
    required this.vipPointsReward,
    required this.bonus,
  });

  String fallbackPrice(String lang) => lang == 'en' ? defaultPriceUsd : defaultPriceIdr;
}

const String kEmperorBundleProductId = 'rpg_emperor_bundle';
const int kEmperorBundleGoldBonus = 1500;
const int kEmperorBundleVipPoints = 700;

const List<RpgItemDef> kRpgItems = [
  RpgItemDef(
    id: 'sunfire_blade',
    productId: 'rpg_sunfire_blade',
    slot: RpgItemSlot.weapon,
    name: LText(
      id: 'Sunfire Greatsword',
      en: 'Sunfire Greatsword',
    ),
    statSummary: LText(
      id: '+25% ATK Damage  •  +8% Crit Chance',
      en: '+25% ATK Damage  •  +8% Crit Chance',
    ),
    iconAsset: 'gear_sword.png',
    accentColor: Color(0xFFFF9138),
    defaultPriceIdr: 'Rp 19.000',
    defaultPriceUsd: '\$1.49',
    vipPointsReward: 150,
    bonus: RpgStatBonus(
      damageMult: 0.25,
      critChance: 0.08,
    ),
  ),
  RpgItemDef(
    id: 'dragonscale_armor',
    productId: 'rpg_dragonscale_armor',
    slot: RpgItemSlot.armor,
    name: LText(
      id: 'Dragonscale Plate',
      en: 'Dragonscale Plate',
    ),
    statSummary: LText(
      id: '+60 Max HP  •  +1.2 HP/s Regen  •  +12% DEF',
      en: '+60 Max HP  •  +1.2 HP/s Regen  •  +12% DEF',
    ),
    iconAsset: 'gear_armor.png',
    accentColor: Color(0xFFFF3855),
    defaultPriceIdr: 'Rp 19.000',
    defaultPriceUsd: '\$1.49',
    vipPointsReward: 150,
    bonus: RpgStatBonus(
      maxHp: 60.0,
      hpRegen: 1.2,
      damageReduction: 0.12,
    ),
  ),
  RpgItemDef(
    id: 'archmage_crown',
    productId: 'rpg_archmage_crown',
    slot: RpgItemSlot.helmet,
    name: LText(
      id: 'Crown of the Archmage',
      en: 'Crown of the Archmage',
    ),
    statSummary: LText(
      id: '-12% Cooldown (CDR)  •  +20% XP Gain',
      en: '-12% Cooldown (CDR)  •  +20% XP Gain',
    ),
    iconAsset: 'gear_helm.png',
    accentColor: Color(0xFF5CE1E6),
    defaultPriceIdr: 'Rp 15.000',
    defaultPriceUsd: '\$0.99',
    vipPointsReward: 100,
    bonus: RpgStatBonus(
      cooldownReduction: 0.12,
      xpMult: 0.20,
    ),
  ),
  RpgItemDef(
    id: 'shadow_greaves',
    productId: 'rpg_shadow_greaves',
    slot: RpgItemSlot.boots,
    name: LText(
      id: 'Hermes Shadow Greaves',
      en: 'Hermes Shadow Greaves',
    ),
    statSummary: LText(
      id: '+18% Move Speed  •  +35% Magnet Radius',
      en: '+18% Move Speed  •  +35% Magnet Radius',
    ),
    iconAsset: 'gear_boots.png',
    accentColor: Color(0xFF4AE86A),
    defaultPriceIdr: 'Rp 15.000',
    defaultPriceUsd: '\$0.99',
    vipPointsReward: 100,
    bonus: RpgStatBonus(
      moveSpeedMult: 0.18,
      pickupRadiusMult: 0.35,
    ),
  ),
  RpgItemDef(
    id: 'ring_greed',
    productId: 'rpg_ring_greed',
    slot: RpgItemSlot.ring,
    name: LText(
      id: 'Ring of Eternal Greed',
      en: 'Ring of Eternal Greed',
    ),
    statSummary: LText(
      id: '+35% Gold  •  +10% Crit  •  +25% Crit DMG',
      en: '+35% Gold  •  +10% Crit  •  +25% Crit DMG',
    ),
    iconAsset: 'gear_ring.png',
    accentColor: Color(0xFFFFD444),
    defaultPriceIdr: 'Rp 25.000',
    defaultPriceUsd: '\$1.99',
    vipPointsReward: 200,
    bonus: RpgStatBonus(
      goldMult: 0.35,
      critChance: 0.10,
      critDamage: 0.25,
    ),
  ),
  RpgItemDef(
    id: 'phoenix_amulet',
    productId: 'rpg_phoenix_amulet',
    slot: RpgItemSlot.amulet,
    name: LText(
      id: 'Phoenix Soul Amulet',
      en: 'Phoenix Soul Amulet',
    ),
    statSummary: LText(
      id: '+1 Extra Revive  •  +40 Max HP  •  +15% ATK',
      en: '+1 Extra Revive  •  +40 Max HP  •  +15% ATK',
    ),
    iconAsset: 'gear_amulet.png',
    accentColor: Color(0xFFA048E0),
    defaultPriceIdr: 'Rp 29.000',
    defaultPriceUsd: '\$2.49',
    vipPointsReward: 250,
    bonus: RpgStatBonus(
      extraRevives: 1,
      maxHp: 40.0,
      damageMult: 0.15,
    ),
  ),
];

class VipTierDef {
  final int level;
  final String productId;
  final LText title;
  final String badgeLabel;
  final Color badgeColor;
  final String defaultPriceIdr;
  final String defaultPriceUsd;
  final int requiredVipPoints;
  final int instantGoldReward;
  final int dailyGoldReward;
  final LText perksSummary;
  final RpgStatBonus bonus;

  const VipTierDef({
    required this.level,
    required this.productId,
    required this.title,
    required this.badgeLabel,
    required this.badgeColor,
    required this.defaultPriceIdr,
    required this.defaultPriceUsd,
    required this.requiredVipPoints,
    required this.instantGoldReward,
    required this.dailyGoldReward,
    required this.perksSummary,
    required this.bonus,
  });

  String fallbackPrice(String lang) => lang == 'en' ? defaultPriceUsd : defaultPriceIdr;
}

const List<VipTierDef> kVipTiers = [
  VipTierDef(
    level: 1,
    productId: 'vip_tier_1',
    title: LText(id: 'Iron Patron', en: 'Iron Patron'),
    badgeLabel: 'VIP 1',
    badgeColor: Color(0xFFCD8B52),
    defaultPriceIdr: 'Rp 15.000',
    defaultPriceUsd: '\$0.99',
    requiredVipPoints: 100,
    instantGoldReward: 300,
    dailyGoldReward: 0,
    perksSummary: LText(
      id: '+10% Gold • +10% XP • +15 Max HP • Bonus +300G',
      en: '+10% Gold • +10% XP • +15 Max HP • Bonus +300G',
    ),
    bonus: RpgStatBonus(
      goldMult: 0.10,
      xpMult: 0.10,
      maxHp: 15.0,
    ),
  ),
  VipTierDef(
    level: 2,
    productId: 'vip_tier_2',
    title: LText(id: 'Silver Vanguard', en: 'Silver Vanguard'),
    badgeLabel: 'VIP 2',
    badgeColor: Color(0xFFC8D6E5),
    defaultPriceIdr: 'Rp 29.000',
    defaultPriceUsd: '\$1.99',
    requiredVipPoints: 300,
    instantGoldReward: 600,
    dailyGoldReward: 0,
    perksSummary: LText(
      id: '+20% Gold • +15% XP • +30 HP • +8% ATK • +5% SPD • +600G',
      en: '+20% Gold • +15% XP • +30 HP • +8% ATK • +5% SPD • +600G',
    ),
    bonus: RpgStatBonus(
      goldMult: 0.20,
      xpMult: 0.15,
      maxHp: 30.0,
      damageMult: 0.08,
      moveSpeedMult: 0.05,
    ),
  ),
  VipTierDef(
    level: 3,
    productId: 'vip_tier_3',
    title: LText(id: 'Golden Champion', en: 'Golden Champion'),
    badgeLabel: 'VIP 3',
    badgeColor: Color(0xFFFFD444),
    defaultPriceIdr: 'Rp 49.000',
    defaultPriceUsd: '\$3.49',
    requiredVipPoints: 600,
    instantGoldReward: 1000,
    dailyGoldReward: 250,
    perksSummary: LText(
      id: '+35% Gold • +25% XP • +50 HP • +15% ATK • +8% SPD • +5% Crit • Harian +250G',
      en: '+35% Gold • +25% XP • +50 HP • +15% ATK • +8% SPD • +5% Crit • Daily +250G',
    ),
    bonus: RpgStatBonus(
      goldMult: 0.35,
      xpMult: 0.25,
      maxHp: 50.0,
      damageMult: 0.15,
      moveSpeedMult: 0.08,
      critChance: 0.05,
    ),
  ),
  VipTierDef(
    level: 4,
    productId: 'vip_tier_4',
    title: LText(id: 'Crimson Warlord', en: 'Crimson Warlord'),
    badgeLabel: 'VIP 4',
    badgeColor: Color(0xFFFF4D6D),
    defaultPriceIdr: 'Rp 79.000',
    defaultPriceUsd: '\$5.99',
    requiredVipPoints: 1000,
    instantGoldReward: 1800,
    dailyGoldReward: 500,
    perksSummary: LText(
      id: '+50% Gold • +35% XP • +80 HP • +22% ATK • +10% SPD/Crit • -8% CDR • +1 Revive • Harian +500G',
      en: '+50% Gold • +35% XP • +80 HP • +22% ATK • +10% SPD/Crit • -8% CDR • +1 Revive • Daily +500G',
    ),
    bonus: RpgStatBonus(
      goldMult: 0.50,
      xpMult: 0.35,
      maxHp: 80.0,
      damageMult: 0.22,
      moveSpeedMult: 0.10,
      critChance: 0.10,
      cooldownReduction: 0.08,
      extraRevives: 1,
    ),
  ),
  VipTierDef(
    level: 5,
    productId: 'vip_tier_5',
    title: LText(id: 'Ember Sovereign', en: 'Ember Sovereign'),
    badgeLabel: 'VIP 5 ★',
    badgeColor: Color(0xFFE07BFF),
    defaultPriceIdr: 'Rp 129.000',
    defaultPriceUsd: '\$9.99',
    requiredVipPoints: 1600,
    instantGoldReward: 3500,
    dailyGoldReward: 1000,
    perksSummary: LText(
      id: '+75% Gold • +50% XP • +120 HP • +30% ATK • +15% SPD/Crit/DEF • -12% CDR • +1 Revive • Start Lv.2 • Harian +1.000G',
      en: '+75% Gold • +50% XP • +120 HP • +30% ATK • +15% SPD/Crit/DEF • -12% CDR • +1 Revive • Start Lv.2 • Daily +1,000G',
    ),
    bonus: RpgStatBonus(
      goldMult: 0.75,
      xpMult: 0.50,
      maxHp: 120.0,
      damageMult: 0.30,
      moveSpeedMult: 0.15,
      critChance: 0.15,
      cooldownReduction: 0.12,
      damageReduction: 0.15,
      extraRevives: 1,
      startAtLevelTwo: true,
    ),
  ),
];

RpgItemDef? rpgItemById(String id) {
  for (final item in kRpgItems) {
    if (item.id == id) return item;
  }
  return null;
}

RpgItemDef? rpgItemByProductId(String productId) {
  for (final item in kRpgItems) {
    if (item.productId == productId) return item;
  }
  return null;
}

VipTierDef? vipTierForLevel(int level) {
  for (final t in kVipTiers) {
    if (t.level == level) return t;
  }
  return null;
}

VipTierDef? vipTierByProductId(String productId) {
  for (final t in kVipTiers) {
    if (t.productId == productId) return t;
  }
  return null;
}

int computeEffectiveVipLevel(int vipPoints, int purchasedVipTier) {
  int fromPoints = 0;
  for (final tier in kVipTiers) {
    if (vipPoints >= tier.requiredVipPoints) {
      fromPoints = tier.level;
    }
  }
  return fromPoints > purchasedVipTier ? fromPoints : purchasedVipTier;
}

Set<String> get allStoreProductIds => {
      for (final i in kRpgItems) i.productId,
      kEmperorBundleProductId,
      for (final v in kVipTiers) v.productId,
    };
