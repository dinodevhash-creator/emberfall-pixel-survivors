import 'dart:math';
import 'package:flame/components.dart';
import '../components/enemy.dart';

/// Lightweight zero-churn 2D spatial hash grid for O(1) enemy collision,
/// separation, and AoE queries at 60fps on mobile Android devices.
class EnemySpatialGrid {
  final double cellSize;
  final double _invCellSize;
  final Map<int, List<EnemyComponent>> _cells = {};
  final List<List<EnemyComponent>> _bucketPool = [];

  EnemySpatialGrid({this.cellSize = 72.0}) : _invCellSize = 1.0 / cellSize;

  int _hash(int cx, int cy) => ((cx + 32768) << 16) | ((cy + 32768) & 0xFFFF);

  void rebuild(List<EnemyComponent> enemies) {
    for (final bucket in _cells.values) {
      bucket.clear();
      _bucketPool.add(bucket);
    }
    _cells.clear();

    for (int i = 0; i < enemies.length; i++) {
      final e = enemies[i];
      if (e.isDead || !e.isMounted) continue;
      final cx = (e.position.x * _invCellSize).floor();
      final cy = (e.position.y * _invCellSize).floor();
      final key = _hash(cx, cy);
      var bucket = _cells[key];
      if (bucket == null) {
        bucket = _bucketPool.isNotEmpty ? _bucketPool.removeLast() : <EnemyComponent>[];
        _cells[key] = bucket;
      }
      bucket.add(e);
    }
  }

  /// Visits all alive enemies in cells intersecting the square [center ± radius].
  void queryRadius(
    Vector2 center,
    double radius,
    void Function(EnemyComponent enemy) visitor,
  ) {
    final minX = ((center.x - radius) * _invCellSize).floor();
    final maxX = ((center.x + radius) * _invCellSize).floor();
    final minY = ((center.y - radius) * _invCellSize).floor();
    final maxY = ((center.y + radius) * _invCellSize).floor();

    for (int cy = minY; cy <= maxY; cy++) {
      for (int cx = minX; cx <= maxX; cx++) {
        final bucket = _cells[_hash(cx, cy)];
        if (bucket == null) continue;
        for (int i = 0; i < bucket.length; i++) {
          final e = bucket[i];
          if (!e.isDead && e.isMounted) {
            visitor(e);
          }
        }
      }
    }
  }

  /// Returns first alive enemy within radius matching optional filter (for fast separation/hits).
  EnemyComponent? findFirstInRadius(
    Vector2 center,
    double radius,
    bool Function(EnemyComponent enemy) predicate,
  ) {
    final minX = ((center.x - radius) * _invCellSize).floor();
    final maxX = ((center.x + radius) * _invCellSize).floor();
    final minY = ((center.y - radius) * _invCellSize).floor();
    final maxY = ((center.y + radius) * _invCellSize).floor();

    for (int cy = minY; cy <= maxY; cy++) {
      for (int cx = minX; cx <= maxX; cx++) {
        final bucket = _cells[_hash(cx, cy)];
        if (bucket == null) continue;
        for (int i = 0; i < bucket.length; i++) {
          final e = bucket[i];
          if (!e.isDead && e.isMounted && predicate(e)) {
            return e;
          }
        }
      }
    }
    return null;
  }

  /// Finds the nearest alive enemy within maxRange using expanding ring search.
  EnemyComponent? findNearest(Vector2 origin, double maxRange) {
    EnemyComponent? best;
    double bestDistSq = maxRange * maxRange;
    final maxCells = (maxRange * _invCellSize).ceil();
    final ocx = (origin.x * _invCellSize).floor();
    final ocy = (origin.y * _invCellSize).floor();

    for (int r = 0; r <= min(maxCells, 7); r++) {
      for (int dy = -r; dy <= r; dy++) {
        for (int dx = -r; dx <= r; dx++) {
          if (r > 0 && dx.abs() != r && dy.abs() != r) continue;
          final bucket = _cells[_hash(ocx + dx, ocy + dy)];
          if (bucket == null) continue;
          for (int i = 0; i < bucket.length; i++) {
            final e = bucket[i];
            if (e.isDead || !e.isMounted) continue;
            final dSq = origin.distanceToSquared(e.position);
            if (dSq < bestDistSq) {
              bestDistSq = dSq;
              best = e;
            }
          }
        }
      }
      if (best != null && bestDistSq <= (r * cellSize) * (r * cellSize)) {
        return best;
      }
    }
    return best;
  }
}
