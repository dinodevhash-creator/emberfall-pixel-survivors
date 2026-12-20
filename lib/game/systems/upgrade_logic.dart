import 'dart:math';
import '../data/heroes_data.dart';
import '../data/passives_data.dart';
import '../data/weapons_data.dart';

enum UpgradeOptionKind { weapon, passive, evolution, healGold }

class UpgradeOption {
  final UpgradeOptionKind kind;
  final WeaponId? weaponId;
  final PassiveId? passiveId;
  final String title;
  final String subtitle;
  final String badge;
  final String iconAsset;

  const UpgradeOption({
    required this.kind,
    this.weaponId,
    this.passiveId,
    required this.title,
    required this.subtitle,
    required this.badge,
    required this.iconAsset,
  });
}

class PlayerBuild {
  final HeroDef hero;
  final double metaMaxHpBonus;
  final double metaDamageBonus;
  final double metaSpeedBonus;
  final double metaHpRegenBonus;
  final double metaDamageReduction;
  final double metaCooldownReduction;
  final double metaCritChanceBonus;
  final double metaCritDamageBonus;
  final double metaPickupRadiusMult;
  final double maxHpMultiplier;

  final Map<WeaponId, int> weaponLevels = {};
  final Set<WeaponId> evolvedWeapons = {};
  final Map<PassiveId, int> passiveLevels = {};

  static const int maxWeaponSlots = 6;
  static const int maxPassiveSlots = 6;

  PlayerBuild({
    required this.hero,
    this.metaMaxHpBonus = 0,
    this.metaDamageBonus = 0,
    this.metaSpeedBonus = 0,
    this.metaHpRegenBonus = 0,
    this.metaDamageReduction = 0,
    this.metaCooldownReduction = 0,
    this.metaCritChanceBonus = 0,
    this.metaCritDamageBonus = 0,
    this.metaPickupRadiusMult = 0,
    this.maxHpMultiplier = 1.0,
  }) {
    weaponLevels[hero.startingWeapon] = 1;
  }

  int weaponLevel(WeaponId id) => weaponLevels[id] ?? 0;
  int passiveLevel(PassiveId id) => passiveLevels[id] ?? 0;
  bool isEvolved(WeaponId id) => evolvedWeapons.contains(id);

  bool canEvolve(WeaponId id) {
    if (isEvolved(id)) return false;
    final def = kWeapons[id]!;
    return weaponLevel(id) >= def.maxLevel && passiveLevel(def.evolutionPair) >= 1;
  }

  List<WeaponId> get availableEvolutions =>
      weaponLevels.keys.where(canEvolve).toList();

  double get maxHp => max(
        35.0,
        (hero.baseMaxHp + metaMaxHpBonus + passiveLevel(PassiveId.vitalHeart) * 25.0) *
            maxHpMultiplier,
      );

  double get hpRegenPerSecond =>
      metaHpRegenBonus + passiveLevel(PassiveId.vitalHeart) * 0.6;

  double get damageReduction => metaDamageReduction.clamp(0.0, 0.50);

  double get moveSpeed =>
      hero.baseSpeed * (1.0 + metaSpeedBonus + passiveLevel(PassiveId.swiftBoots) * 0.10);

  double get damageMultiplier =>
      1.0 + hero.damageBonus + metaDamageBonus + passiveLevel(PassiveId.mightGauntlet) * 0.14;

  double get cooldownMultiplier {
    final reduction =
        hero.cooldownReduction + metaCooldownReduction + passiveLevel(PassiveId.chronoTome) * 0.09;
    return max(0.35, 1.0 - reduction);
  }

  double get critChance =>
      (0.08 + metaCritChanceBonus + passiveLevel(PassiveId.critLens) * 0.08).clamp(0.0, 0.90);

  double get critMultiplier =>
      1.75 + metaCritDamageBonus + passiveLevel(PassiveId.critLens) * 0.15;

  double get pickupRadius =>
      68.0 * (1.0 + metaPickupRadiusMult + passiveLevel(PassiveId.magnetCharm) * 0.32);

  ({double damage, bool isCrit}) rollDamage(double rawDamage, Random rng) {
    final scaled = rawDamage * damageMultiplier;
    final isCrit = rng.nextDouble() < critChance;
    return (damage: isCrit ? scaled * critMultiplier : scaled, isCrit: isCrit);
  }

  /// Applies an upgrade option and returns any immediate HP heal amount.
  double applyUpgrade(UpgradeOption option) {
    switch (option.kind) {
      case UpgradeOptionKind.evolution:
        final w = option.weaponId!;
        evolvedWeapons.add(w);
        return 15;
      case UpgradeOptionKind.weapon:
        final w = option.weaponId!;
        weaponLevels[w] = weaponLevel(w) + 1;
        return 0;
      case UpgradeOptionKind.passive:
        final p = option.passiveId!;
        passiveLevels[p] = passiveLevel(p) + 1;
        return p == PassiveId.vitalHeart ? 25 : 0;
      case UpgradeOptionKind.healGold:
        return 40;
    }
  }

  List<UpgradeOption> generateChoices(Random rng, {int count = 3}) {
    final pool = <UpgradeOption>[];

    // 1. Always surface eligible evolutions first!
    for (final wId in availableEvolutions) {
      final def = kWeapons[wId]!;
      pool.add(
        UpgradeOption(
          kind: UpgradeOptionKind.evolution,
          weaponId: wId,
          title: def.evolvedName,
          subtitle: def.evolvedDescription,
          badge: 'EVOLVE ★',
          iconAsset: def.iconAsset,
        ),
      );
    }

    // 2. Active weapons
    for (final def in kWeapons.values) {
      final lvl = weaponLevel(def.id);
      if (lvl == 0 && weaponLevels.length >= maxWeaponSlots) continue;
      if (lvl >= def.maxLevel) continue;
      final next = lvl + 1;
      final pairName = kPassives[def.evolutionPair]!.name;
      final hint = next == 1
          ? '${def.description} (Evo: $pairName)'
          : def.levelHint(next);
      pool.add(
        UpgradeOption(
          kind: UpgradeOptionKind.weapon,
          weaponId: def.id,
          title: def.name,
          subtitle: hint,
          badge: lvl == 0 ? 'NEW' : 'LV $next',
          iconAsset: def.iconAsset,
        ),
      );
    }

    // 3. Passives
    for (final def in kPassives.values) {
      final lvl = passiveLevel(def.id);
      if (lvl == 0 && passiveLevels.length >= maxPassiveSlots) continue;
      if (lvl >= def.maxLevel) continue;
      final next = lvl + 1;
      pool.add(
        UpgradeOption(
          kind: UpgradeOptionKind.passive,
          passiveId: def.id,
          title: def.name,
          subtitle: lvl == 0 ? '${def.description} (${def.bonusPerLevel})' : def.bonusPerLevel,
          badge: lvl == 0 ? 'RELIC' : 'LV $next',
          iconAsset: def.iconAsset,
        ),
      );
    }

    // Prioritize evolutions, shuffle the rest
    final evos = pool.where((o) => o.kind == UpgradeOptionKind.evolution).toList();
    final normal = pool.where((o) => o.kind != UpgradeOptionKind.evolution).toList()..shuffle(rng);
    final selected = <UpgradeOption>[...evos, ...normal].take(count).toList();

    while (selected.length < count) {
      selected.add(
        const UpgradeOption(
          kind: UpgradeOptionKind.healGold,
          title: 'Elixir & Coin Pouch',
          subtitle: 'Restore +40 HP and claim +25 bonus Gold.',
          badge: 'BONUS',
          iconAsset: 'icon_vital_heart.png',
        ),
      );
    }
    return selected;
  }
}
