enum EnemyKind {
  slime,
  bat,
  skeleton,
  goblin,
  mage,
  golem,
  miniBoss,
  finalBoss,
}

class EnemyDef {
  final EnemyKind kind;
  final String name;
  final String spriteAsset;
  final double frameWidth;
  final double frameHeight;
  final double renderSize;
  final double baseHp;
  final double speed;
  final double contactDamage;
  final int xpValue;
  final double goldDropChance;
  final bool shootsProjectiles;
  final bool isBoss;
  final bool isMiniBoss;

  const EnemyDef({
    required this.kind,
    required this.name,
    required this.spriteAsset,
    required this.frameWidth,
    required this.frameHeight,
    required this.renderSize,
    required this.baseHp,
    required this.speed,
    required this.contactDamage,
    required this.xpValue,
    required this.goldDropChance,
    this.shootsProjectiles = false,
    this.isBoss = false,
    this.isMiniBoss = false,
  });
}

const Map<EnemyKind, EnemyDef> kEnemies = {
  EnemyKind.slime: EnemyDef(
    kind: EnemyKind.slime,
    name: 'Venom Slime',
    spriteAsset: 'enemy_slime.png',
    frameWidth: 32,
    frameHeight: 32,
    renderSize: 30,
    baseHp: 26,
    speed: 48,
    contactDamage: 8,
    xpValue: 5,
    goldDropChance: 0.08,
  ),
  EnemyKind.bat: EnemyDef(
    kind: EnemyKind.bat,
    name: 'Crypt Bat',
    spriteAsset: 'enemy_bat.png',
    frameWidth: 32,
    frameHeight: 32,
    renderSize: 28,
    baseHp: 18,
    speed: 82,
    contactDamage: 7,
    xpValue: 5,
    goldDropChance: 0.07,
  ),
  EnemyKind.skeleton: EnemyDef(
    kind: EnemyKind.skeleton,
    name: 'Bone Warrior',
    spriteAsset: 'enemy_skeleton.png',
    frameWidth: 32,
    frameHeight: 32,
    renderSize: 34,
    baseHp: 46,
    speed: 58,
    contactDamage: 12,
    xpValue: 9,
    goldDropChance: 0.12,
  ),
  EnemyKind.goblin: EnemyDef(
    kind: EnemyKind.goblin,
    name: 'Goblin Raider',
    spriteAsset: 'enemy_goblin.png',
    frameWidth: 32,
    frameHeight: 32,
    renderSize: 32,
    baseHp: 38,
    speed: 92,
    contactDamage: 13,
    xpValue: 11,
    goldDropChance: 0.14,
  ),
  EnemyKind.mage: EnemyDef(
    kind: EnemyKind.mage,
    name: 'Ember Cultist',
    spriteAsset: 'enemy_mage.png',
    frameWidth: 32,
    frameHeight: 32,
    renderSize: 34,
    baseHp: 54,
    speed: 50,
    contactDamage: 11,
    xpValue: 15,
    goldDropChance: 0.18,
    shootsProjectiles: true,
  ),
  EnemyKind.golem: EnemyDef(
    kind: EnemyKind.golem,
    name: 'Magma Golem',
    spriteAsset: 'enemy_golem.png',
    frameWidth: 48,
    frameHeight: 48,
    renderSize: 52,
    baseHp: 185,
    speed: 40,
    contactDamage: 20,
    xpValue: 28,
    goldDropChance: 0.30,
  ),
  EnemyKind.miniBoss: EnemyDef(
    kind: EnemyKind.miniBoss,
    name: 'Bone Warden',
    spriteAsset: 'enemy_miniboss.png',
    frameWidth: 64,
    frameHeight: 64,
    renderSize: 72,
    baseHp: 780,
    speed: 62,
    contactDamage: 24,
    xpValue: 90,
    goldDropChance: 1.0,
    shootsProjectiles: true,
    isMiniBoss: true,
  ),
  EnemyKind.finalBoss: EnemyDef(
    kind: EnemyKind.finalBoss,
    name: 'Crimson Dreadlord',
    spriteAsset: 'enemy_boss.png',
    frameWidth: 96,
    frameHeight: 96,
    renderSize: 108,
    baseHp: 3600,
    speed: 68,
    contactDamage: 30,
    xpValue: 300,
    goldDropChance: 1.0,
    shootsProjectiles: true,
    isBoss: true,
  ),
};
