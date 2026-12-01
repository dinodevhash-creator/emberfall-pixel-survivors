import 'package:material_ui/material_ui.dart';

enum WeaponId {
  emberBolt,
  orbitalRunes,
  arcLightning,
  frostNova,
  shadowKunai,
  holyGround,
}

enum PassiveId {
  swiftBoots,
  vitalHeart,
  magnetCharm,
  chronoTome,
  mightGauntlet,
  critLens,
}

class WeaponDef {
  final WeaponId id;
  final String name;
  final String evolvedName;
  final String description;
  final String evolvedDescription;
  final String iconAsset;
  final Color accentColor;
  final PassiveId evolutionPair;
  final double baseDamage;
  final double baseCooldown;
  final int maxLevel;

  const WeaponDef({
    required this.id,
    required this.name,
    required this.evolvedName,
    required this.description,
    required this.evolvedDescription,
    required this.iconAsset,
    required this.accentColor,
    required this.evolutionPair,
    required this.baseDamage,
    required this.baseCooldown,
    this.maxLevel = 5,
  });

  String levelHint(int nextLevel) {
    if (nextLevel == 1) return description;
    switch (id) {
      case WeaponId.emberBolt:
        return '+1 Ember projectile & +20% fire damage';
      case WeaponId.orbitalRunes:
        return '+1 orbiting solar rune & faster rotation';
      case WeaponId.arcLightning:
        return '+1 lightning strike & +25% shock damage';
      case WeaponId.frostNova:
        return '+18% frost radius, longer slow & +22% damage';
      case WeaponId.shadowKunai:
        return '+1 piercing kunai & faster barrage';
      case WeaponId.holyGround:
        return '+18% sacred zone size & +24% burn DPS';
    }
  }
}

const Map<WeaponId, WeaponDef> kWeapons = {
  WeaponId.emberBolt: WeaponDef(
    id: WeaponId.emberBolt,
    name: 'Ember Bolt',
    evolvedName: 'Inferno Barrage',
    description: 'Fires homing fireballs at the nearest foe.',
    evolvedDescription: 'Unleashes rapid explosive phoenix bolts that pierce foes.',
    iconAsset: 'icon_ember_bolt.png',
    accentColor: Color(0xFFF67E24),
    evolutionPair: PassiveId.mightGauntlet,
    baseDamage: 22,
    baseCooldown: 1.05,
  ),
  WeaponId.orbitalRunes: WeaponDef(
    id: WeaponId.orbitalRunes,
    name: 'Orbital Runes',
    evolvedName: 'Solar Tempest',
    description: 'Blazing runes orbit around you, scorching foes.',
    evolvedDescription: 'Permanent swirling ring of 6 incandescent solar blades.',
    iconAsset: 'icon_orbital_runes.png',
    accentColor: Color(0xFFFFD444),
    evolutionPair: PassiveId.chronoTome,
    baseDamage: 16,
    baseCooldown: 0.1,
  ),
  WeaponId.arcLightning: WeaponDef(
    id: WeaponId.arcLightning,
    name: 'Arc Lightning',
    evolvedName: 'Storm Sovereign',
    description: 'Calls down chain lightning onto random nearby enemies.',
    evolvedDescription: 'Tempest of high-voltage bolts that stun & vaporize crowds.',
    iconAsset: 'icon_arc_lightning.png',
    accentColor: Color(0xFF5CE1E6),
    evolutionPair: PassiveId.critLens,
    baseDamage: 34,
    baseCooldown: 1.75,
  ),
  WeaponId.frostNova: WeaponDef(
    id: WeaponId.frostNova,
    name: 'Frost Nova',
    evolvedName: 'Absolute Zero',
    description: 'Emits an icy pulse that damages and chills enemies.',
    evolvedDescription: 'Massive glacial shockwave that freezes hordes in place.',
    iconAsset: 'icon_frost_nova.png',
    accentColor: Color(0xFF9EECFF),
    evolutionPair: PassiveId.vitalHeart,
    baseDamage: 24,
    baseCooldown: 2.35,
  ),
  WeaponId.shadowKunai: WeaponDef(
    id: WeaponId.shadowKunai,
    name: 'Shadow Kunai',
    evolvedName: 'Phantom Volley',
    description: 'Throws piercing daggers along your movement direction.',
    evolvedDescription: 'Fires twin fan volleys of high-crit phantom blades.',
    iconAsset: 'icon_shadow_kunai.png',
    accentColor: Color(0xFFD070F8),
    evolutionPair: PassiveId.swiftBoots,
    baseDamage: 26,
    baseCooldown: 0.92,
  ),
  WeaponId.holyGround: WeaponDef(
    id: WeaponId.holyGround,
    name: 'Holy Ground',
    evolvedName: 'Sanctuary Blaze',
    description: 'Consecrates ground nearby, burning enemies over time.',
    evolvedDescription: 'Radiant fire sanctuaries pulse with devastating AoE burns.',
    iconAsset: 'icon_holy_ground.png',
    accentColor: Color(0xFFFFB84D),
    evolutionPair: PassiveId.magnetCharm,
    baseDamage: 14,
    baseCooldown: 2.8,
  ),
};
