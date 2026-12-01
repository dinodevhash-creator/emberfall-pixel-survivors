import 'package:material_ui/material_ui.dart';
import 'weapons_data.dart';

class HeroDef {
  final String id;
  final String name;
  final String title;
  final String spriteAsset;
  final WeaponId startingWeapon;
  final String perkSummary;
  final Color accentColor;
  final int unlockCost;
  final double baseMaxHp;
  final double baseSpeed;
  final double damageBonus;
  final double cooldownReduction;

  const HeroDef({
    required this.id,
    required this.name,
    required this.title,
    required this.spriteAsset,
    required this.startingWeapon,
    required this.perkSummary,
    required this.accentColor,
    required this.unlockCost,
    required this.baseMaxHp,
    required this.baseSpeed,
    this.damageBonus = 0.0,
    this.cooldownReduction = 0.0,
  });
}

const List<HeroDef> kHeroes = [
  HeroDef(
    id: 'kael',
    name: 'Kael',
    title: 'The Pyromancer',
    spriteAsset: 'hero_kael.png',
    startingWeapon: WeaponId.emberBolt,
    perkSummary: 'Starts with Ember Bolt • +10% All Damage',
    accentColor: Color(0xFFF67E24),
    unlockCost: 0,
    baseMaxHp: 110,
    baseSpeed: 128,
    damageBonus: 0.10,
  ),
  HeroDef(
    id: 'lyra',
    name: 'Lyra',
    title: 'The Frostblade',
    spriteAsset: 'hero_lyra.png',
    startingWeapon: WeaponId.frostNova,
    perkSummary: 'Starts with Frost Nova • +15% Move Speed',
    accentColor: Color(0xFF56C8F0),
    unlockCost: 300,
    baseMaxHp: 100,
    baseSpeed: 148,
  ),
  HeroDef(
    id: 'vex',
    name: 'Vex',
    title: 'The Stormcaller',
    spriteAsset: 'hero_vex.png',
    startingWeapon: WeaponId.arcLightning,
    perkSummary: 'Starts with Arc Lightning • -12% Cooldown',
    accentColor: Color(0xFFA855F7),
    unlockCost: 600,
    baseMaxHp: 95,
    baseSpeed: 134,
    cooldownReduction: 0.12,
  ),
];

HeroDef heroById(String id) {
  return kHeroes.firstWhere((h) => h.id == id, orElse: () => kHeroes.first);
}
