import 'package:material_ui/material_ui.dart';

class ArenaDef {
  final String id;
  final String name;
  final String subtitle;
  final String tileAsset;
  final String altTileAsset;
  final Color bgColor;
  final Color accentColor;
  final double difficultyMultiplier;
  final double goldMultiplier;
  final int unlockCost;

  const ArenaDef({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.tileAsset,
    required this.altTileAsset,
    required this.bgColor,
    required this.accentColor,
    required this.difficultyMultiplier,
    required this.goldMultiplier,
    required this.unlockCost,
  });
}

const List<ArenaDef> kArenas = [
  ArenaDef(
    id: 'crypt',
    name: 'Ashen Crypt',
    subtitle: 'Ancient catacombs crawling with undead hordes.',
    tileAsset: 'tile_crypt.png',
    altTileAsset: 'tile_crypt_alt.png',
    bgColor: Color(0xFF181422),
    accentColor: Color(0xFFF67E24),
    difficultyMultiplier: 1.0,
    goldMultiplier: 1.0,
    unlockCost: 0,
  ),
  ArenaDef(
    id: 'forest',
    name: 'Cursed Forest',
    subtitle: 'Twilight thicket of swift swarms. +25% Gold.',
    tileAsset: 'tile_forest.png',
    altTileAsset: 'tile_forest_alt.png',
    bgColor: Color(0xFF121E1A),
    accentColor: Color(0xFF44C454),
    difficultyMultiplier: 1.25,
    goldMultiplier: 1.25,
    unlockCost: 250,
  ),
  ArenaDef(
    id: 'citadel',
    name: 'Obsidian Citadel',
    subtitle: 'Molten demon fortress for true veterans. +50% Gold.',
    tileAsset: 'tile_citadel.png',
    altTileAsset: 'tile_citadel_alt.png',
    bgColor: Color(0xFF1A1016),
    accentColor: Color(0xFFDA3038),
    difficultyMultiplier: 1.5,
    goldMultiplier: 1.5,
    unlockCost: 500,
  ),
];

ArenaDef arenaById(String id) {
  return kArenas.firstWhere((a) => a.id == id, orElse: () => kArenas.first);
}
