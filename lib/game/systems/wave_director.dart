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
  bool miniBoss1Spawned = false;
  bool miniBoss2Spawned = false;
  bool finalBossSpawned = false;
  bool endlessMode = false;
  int _endlessBossIndex = 0;

  WaveDirector({this.arenaDifficulty = 1.0});

  WaveSpawnPlan planForTime(double elapsedSeconds) {
    final minute = elapsedSeconds / 60.0;
    final baseHpScale = (1.0 + minute * 0.42 + (minute * minute) * 0.05) * arenaDifficulty;

    if (elapsedSeconds < 45) {
      return WaveSpawnPlan(
        spawnInterval: 1.05,
        maxActiveEnemies: 26,
        hpScale: baseHpScale,
        pool: const [EnemyKind.slime, EnemyKind.slime, EnemyKind.bat],
      );
    } else if (elapsedSeconds < 90) {
      return WaveSpawnPlan(
        spawnInterval: 0.85,
        maxActiveEnemies: 40,
        hpScale: baseHpScale,
        pool: const [EnemyKind.slime, EnemyKind.bat, EnemyKind.skeleton, EnemyKind.skeleton],
      );
    } else if (elapsedSeconds < 150) {
      return WaveSpawnPlan(
        spawnInterval: 0.72,
        maxActiveEnemies: 55,
        hpScale: baseHpScale,
        pool: const [
          EnemyKind.bat,
          EnemyKind.skeleton,
          EnemyKind.goblin,
          EnemyKind.goblin,
          EnemyKind.mage,
        ],
      );
    } else if (elapsedSeconds < 225) {
      return WaveSpawnPlan(
        spawnInterval: 0.62,
        maxActiveEnemies: 68,
        hpScale: baseHpScale,
        pool: const [
          EnemyKind.skeleton,
          EnemyKind.goblin,
          EnemyKind.mage,
          EnemyKind.mage,
          EnemyKind.golem,
        ],
      );
    } else if (elapsedSeconds < 300) {
      return WaveSpawnPlan(
        spawnInterval: 0.54,
        maxActiveEnemies: 80,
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
      // Endless escalation beyond 5:00
      final extraMinutes = max(0.0, (elapsedSeconds - 300) / 60.0);
      return WaveSpawnPlan(
        spawnInterval: max(0.32, 0.50 - extraMinutes * 0.04),
        maxActiveEnemies: min(115, 85 + (extraMinutes * 8).round()),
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
    if (!miniBoss1Spawned && elapsedSeconds >= 90) {
      miniBoss1Spawned = true;
      return EnemyKind.miniBoss;
    }
    if (!miniBoss2Spawned && elapsedSeconds >= 180) {
      miniBoss2Spawned = true;
      return EnemyKind.miniBoss;
    }
    if (!finalBossSpawned && elapsedSeconds >= 300) {
      finalBossSpawned = true;
      return EnemyKind.finalBoss;
    }
    if (endlessMode && elapsedSeconds >= 360 + _endlessBossIndex * 90) {
      _endlessBossIndex += 1;
      return _endlessBossIndex.isEven ? EnemyKind.finalBoss : EnemyKind.miniBoss;
    }
    return null;
  }

  EnemyKind pickEnemy(double elapsedSeconds, Random rng) {
    final plan = planForTime(elapsedSeconds);
    return plan.pool[rng.nextInt(plan.pool.length)];
  }
}
