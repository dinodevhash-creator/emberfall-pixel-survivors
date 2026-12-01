import 'package:material_ui/material_ui.dart';
import 'enemies_data.dart';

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
  final double durationSeconds;
  final EnemyKind finalBossKind;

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
    required this.durationSeconds,
    required this.finalBossKind,
  });

  int get durationMinutes => (durationSeconds / 60).round();
}

const List<ArenaDef> kArenas = [
  ArenaDef(
    id: 'crypt',
    name: 'Ashen Crypt',
    subtitle: '5m • Ancient catacombs crawling with undead hordes.',
    tileAsset: 'tile_crypt.png',
    altTileAsset: 'tile_crypt_alt.png',
    bgColor: Color(0xFF181422),
    accentColor: Color(0xFFF67E24),
    difficultyMultiplier: 1.0,
    goldMultiplier: 1.0,
    unlockCost: 0,
    durationSeconds: 300,
    finalBossKind: EnemyKind.finalBoss,
  ),
  ArenaDef(
    id: 'forest',
    name: 'Cursed Forest',
    subtitle: '5m • Twilight thicket of swift swarms. +25% Gold.',
    tileAsset: 'tile_forest.png',
    altTileAsset: 'tile_forest_alt.png',
    bgColor: Color(0xFF121E1A),
    accentColor: Color(0xFF44C454),
    difficultyMultiplier: 1.25,
    goldMultiplier: 1.25,
    unlockCost: 250,
    durationSeconds: 300,
    finalBossKind: EnemyKind.finalBoss,
  ),
  ArenaDef(
    id: 'citadel',
    name: 'Obsidian Citadel',
    subtitle: '5m • Molten demon fortress of Malakor. +50% Gold.',
    tileAsset: 'tile_citadel.png',
    altTileAsset: 'tile_citadel_alt.png',
    bgColor: Color(0xFF1A1016),
    accentColor: Color(0xFFDA3038),
    difficultyMultiplier: 1.5,
    goldMultiplier: 1.5,
    unlockCost: 500,
    durationSeconds: 300,
    finalBossKind: EnemyKind.finalBoss,
  ),
  ArenaDef(
    id: 'sanctum',
    name: 'Frozen Sanctum',
    subtitle: '7m • Glacial temple of the Ice Sovereign. +80% Gold.',
    tileAsset: 'tile_sanctum.png',
    altTileAsset: 'tile_sanctum_alt.png',
    bgColor: Color(0xFF101C2E),
    accentColor: Color(0xFF56C8F0),
    difficultyMultiplier: 1.85,
    goldMultiplier: 1.8,
    unlockCost: 800,
    durationSeconds: 420,
    finalBossKind: EnemyKind.glacialBoss,
  ),
  ArenaDef(
    id: 'rift',
    name: 'Abyssal Rift',
    subtitle: '8m • Cosmic finale vs Malakor Ascended. +120% Gold.',
    tileAsset: 'tile_rift.png',
    altTileAsset: 'tile_rift_alt.png',
    bgColor: Color(0xFF120C1E),
    accentColor: Color(0xFFE060E0),
    difficultyMultiplier: 2.25,
    goldMultiplier: 2.2,
    unlockCost: 1200,
    durationSeconds: 480,
    finalBossKind: EnemyKind.ascendedBoss,
  ),
];

ArenaDef arenaById(String id) {
  return kArenas.firstWhere((a) => a.id == id, orElse: () => kArenas.first);
}
