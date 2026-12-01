import 'package:material_ui/material_ui.dart';
import 'weapons_data.dart';

class PassiveDef {
  final PassiveId id;
  final String name;
  final String description;
  final String bonusPerLevel;
  final String iconAsset;
  final Color accentColor;
  final int maxLevel;

  const PassiveDef({
    required this.id,
    required this.name,
    required this.description,
    required this.bonusPerLevel,
    required this.iconAsset,
    required this.accentColor,
    this.maxLevel = 5,
  });
}

const Map<PassiveId, PassiveDef> kPassives = {
  PassiveId.swiftBoots: PassiveDef(
    id: PassiveId.swiftBoots,
    name: 'Swift Boots',
    description: 'Boosts movement speed for agile dodging.',
    bonusPerLevel: '+10% Move Speed',
    iconAsset: 'icon_swift_boots.png',
    accentColor: Color(0xFF44C454),
  ),
  PassiveId.vitalHeart: PassiveDef(
    id: PassiveId.vitalHeart,
    name: 'Vital Heart',
    description: 'Increases max HP and restores vitality over time.',
    bonusPerLevel: '+25 Max HP & +0.6 HP/s Regen',
    iconAsset: 'icon_vital_heart.png',
    accentColor: Color(0xFFDA3038),
  ),
  PassiveId.magnetCharm: PassiveDef(
    id: PassiveId.magnetCharm,
    name: 'Magnet Charm',
    description: 'Pulls XP gems and gold coins from further away.',
    bonusPerLevel: '+32% Pickup Radius',
    iconAsset: 'icon_magnet_charm.png',
    accentColor: Color(0xFFE060E0),
  ),
  PassiveId.chronoTome: PassiveDef(
    id: PassiveId.chronoTome,
    name: 'Chrono Tome',
    description: 'Accelerates all weapon attack cooldowns.',
    bonusPerLevel: '-9% Weapon Cooldown',
    iconAsset: 'icon_chrono_tome.png',
    accentColor: Color(0xFF9242D0),
  ),
  PassiveId.mightGauntlet: PassiveDef(
    id: PassiveId.mightGauntlet,
    name: 'Might Gauntlet',
    description: 'Empowers every weapon and evolution with raw force.',
    bonusPerLevel: '+14% All Damage',
    iconAsset: 'icon_might_gauntlet.png',
    accentColor: Color(0xFFF67E24),
  ),
  PassiveId.critLens: PassiveDef(
    id: PassiveId.critLens,
    name: 'Crit Lens',
    description: 'Sharpens precision for devastating critical strikes.',
    bonusPerLevel: '+8% Crit Chance & +15% Crit DMG',
    iconAsset: 'icon_crit_lens.png',
    accentColor: Color(0xFFFFD444),
  ),
};
