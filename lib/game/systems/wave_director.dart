import 'dart:math';
import '../data/enemies_data.dart';

class WaveSpawnPlan {
  final double spawnInterval;
  final int maxActiveEnemies;
  final double hpScale;
  final List<EnemyKind> pool;

  const WaveSpawnPlan({
    required this.spawnInterval,
    required this.maxActiveEnemies,
    required this.hpScale,
    required this.pool,
  });
}

class WaveDirector {
  final double arenaDifficulty;
  final double targetDurationSeconds;
  final EnemyKind finalBossKind;
  final bool nightmareMode;

  bool miniBoss1Spawned = false;
  bool miniBoss2Spawned = false;
  bool miniBoss3Spawned = false;
  bool finalBossSpawned = false;
  bool endlessMode = false;
  int _endlessBossIndex = 0;

  WaveDirector({
    this.arenaDifficulty = 1.0,
    this.targetDurationSeconds = 300.0,
    this.finalBossKind = EnemyKind.finalBoss,
    this.nightmareMode = false,
  });

  double get _nightmareHpMult => nightmareMode ? 1.65 : 1.0;
  double get _nightmareIntervalMult => nightmareMode ? 0.78 : 1.0;
  int get _nightmareCapBonus => nightmareMode ? 18 : 0;

  WaveSpawnPlan planForTime(double elapsedSeconds) {
    final minute = elapsedSeconds / 60.0;
    final baseHpScale =
        (1.0 + minute * 0.42 + (minute * minute) * 0.05) * arenaDifficulty * _nightmareHpMult;

    final pct = (elapsedSeconds / targetDurationSeconds).clamp(0.0, 2.5);

    if (pct < 0.15) {
      return WaveSpawnPlan(
        spawnInterval: 1.05 * _nightmareIntervalMult,
        maxActiveEnemies: 26 + _nightmareCapBonus,
        hpScale: baseHpScale,
        pool: const [EnemyKind.slime, EnemyKind.slime, EnemyKind.bat],
      );
    } else if (pct < 0.30) {
      return WaveSpawnPlan(
        spawnInterval: 0.85 * _nightmareIntervalMult,
        maxActiveEnemies: 40 + _nightmareCapBonus,
        hpScale: baseHpScale,
        pool: const [EnemyKind.slime, EnemyKind.bat, EnemyKind.skeleton, EnemyKind.skeleton],
      );
    } else if (pct < 0.50) {
      return WaveSpawnPlan(
        spawnInterval: 0.72 * _nightmareIntervalMult,
        maxActiveEnemies: 55 + _nightmareCapBonus,
        hpScale: baseHpScale,
        pool: const [
          EnemyKind.bat,
          EnemyKind.skeleton,
          EnemyKind.goblin,
          EnemyKind.goblin,
          EnemyKind.mage,
        ],
      );
    } else if (pct < 0.75) {
      return WaveSpawnPlan(
        spawnInterval: 0.62 * _nightmareIntervalMult,
        maxActiveEnemies: 68 + _nightmareCapBonus,
        hpScale: baseHpScale,
        pool: const [
          EnemyKind.skeleton,
          EnemyKind.goblin,
          EnemyKind.mage,
          EnemyKind.mage,
          EnemyKind.golem,
        ],
      );
    } else if (elapsedSeconds < targetDurationSeconds) {
      return WaveSpawnPlan(
        spawnInterval: 0.54 * _nightmareIntervalMult,
        maxActiveEnemies: 80 + _nightmareCapBonus,
        hpScale: baseHpScale,
        pool: const [
          EnemyKind.goblin,
          EnemyKind.mage,
          EnemyKind.golem,
          EnemyKind.golem,
          EnemyKind.bat,
        ],
      );
    } else {
      // Endless escalation beyond act duration
      final extraMinutes = max(0.0, (elapsedSeconds - targetDurationSeconds) / 60.0);
      return WaveSpawnPlan(
        spawnInterval: max(0.28, (0.50 - extraMinutes * 0.04) * _nightmareIntervalMult),
        maxActiveEnemies: min(125, 85 + _nightmareCapBonus + (extraMinutes * 8).round()),
        hpScale: baseHpScale * (1.0 + extraMinutes * 0.35),
        pool: const [
          EnemyKind.goblin,
          EnemyKind.mage,
          EnemyKind.golem,
          EnemyKind.skeleton,
          EnemyKind.bat,
        ],
      );
    }
  }

  /// Returns an elite/boss kind if a milestone spawn should trigger right now.
  EnemyKind? pollMilestoneSpawn(double elapsedSeconds) {
    final mb1 = targetDurationSeconds * 0.30; // 90s on 5m, 126s on 7m, 144s on 8m
    final mb2 = targetDurationSeconds * 0.60; // 180s on 5m, 252s on 7m, 288s on 8m
    final mb3 = targetDurationSeconds >= 420 ? targetDurationSeconds * 0.82 : double.infinity;

    if (!miniBoss1Spawned && elapsedSeconds >= mb1) {
      miniBoss1Spawned = true;
      return EnemyKind.miniBoss;
    }
    if (!miniBoss2Spawned && elapsedSeconds >= mb2) {
      miniBoss2Spawned = true;
      return EnemyKind.miniBoss;
    }
    if (!miniBoss3Spawned && elapsedSeconds >= mb3) {
      miniBoss3Spawned = true;
      return EnemyKind.miniBoss;
    }
    if (!finalBossSpawned && elapsedSeconds >= targetDurationSeconds) {
      finalBossSpawned = true;
      return finalBossKind;
    }
    if (endlessMode && elapsedSeconds >= targetDurationSeconds + 60 + _endlessBossIndex * 90) {
      _endlessBossIndex += 1;
      return _endlessBossIndex.isEven ? finalBossKind : EnemyKind.miniBoss;
    }
    return null;
  }

  EnemyKind pickEnemy(double elapsedSeconds, Random rng) {
    final plan = planForTime(elapsedSeconds);
    return plan.pool[rng.nextInt(plan.pool.length)];
  }
}
