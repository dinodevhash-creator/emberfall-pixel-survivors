import 'dart:math';
import 'dart:ui';
import 'package:flame/components.dart';
import '../emberfall_game.dart';
import 'enemy.dart';

class ProjectileComponent extends PositionComponent with HasGameReference<EmberfallGame> {
  final Vector2 velocity;
  final double damage;
  final bool isPlayerProjectile;
  final String spriteAsset;
  final double hitRadius;
  int remainingPierce;
  double lifetime;
  final bool explosive;
  final Set<EnemyComponent> _hitEnemies = {};
  late Sprite _sprite;
  final Paint _pixelPaint = Paint()..filterQuality = FilterQuality.none;

  ProjectileComponent({
    required Vector2 position,
    required this.velocity,
    required this.damage,
    required this.isPlayerProjectile,
    required this.spriteAsset,
    this.hitRadius = 12,
    this.remainingPierce = 1,
    this.lifetime = 2.2,
    this.explosive = false,
  }) : super(
          position: position,
          size: Vector2.all(hitRadius * 2.1),
          anchor: Anchor.center,
          priority: 55,
        ) {
    angle = atan2(velocity.y, velocity.x);
  }

  @override
  Future<void> onLoad() async {
    _sprite = Sprite(game.images.fromCache(spriteAsset));
  }

  @override
  void update(double dt) {
    super.update(dt);
    position.addScaled(velocity, dt);
    lifetime -= dt;
    if (lifetime <= 0) {
      removeFromParent();
      return;
    }

    if (isPlayerProjectile) {
      final enemies = List<EnemyComponent>.from(game.activeEnemies);
      for (final enemy in enemies) {
        if (!enemy.isMounted || enemy.isDead || _hitEnemies.contains(enemy)) {
          continue;
        }
        final combined = hitRadius + enemy.hitRadius;
        if (position.distanceToSquared(enemy.position) <= combined * combined) {
          _hitEnemies.add(enemy);
          if (explosive) {
            game.damageEnemiesInRadius(position, 56, damage, knockback: 90);
            game.spawnExplosion(position);
          } else {
            game.hitEnemy(
              enemy,
              damage,
              knockbackDir: velocity.normalized(),
              knockbackForce: 75,
            );
          }
          remainingPierce -= 1;
          if (remainingPierce <= 0) {
            removeFromParent();
            return;
          }
        }
      }
    } else {
      // Enemy spell orb hitting player
      final combined = hitRadius + 14;
      if (position.distanceToSquared(game.player.position) <= combined * combined) {
        game.damagePlayer(damage);
        removeFromParent();
      }
    }
  }

  @override
  void render(Canvas canvas) {
    _sprite.render(canvas, size: size, overridePaint: _pixelPaint);
  }
}

class OrbitalRingComponent extends PositionComponent with HasGameReference<EmberfallGame> {
  double _angle = 0;
  late Sprite _orbSprite;
  final Map<EnemyComponent, double> _hitCooldowns = {};
  final Paint _pixelPaint = Paint()..filterQuality = FilterQuality.none;

  OrbitalRingComponent() : super(priority: 52);

  @override
  Future<void> onLoad() async {
    _orbSprite = Sprite(game.images.fromCache('proj_orbital.png'));
  }

  @override
  void update(double dt) {
    super.update(dt);
    final lvl = game.build.weaponLevel(game.orbitalWeaponId);
    if (lvl <= 0) return;

    final evolved = game.build.isEvolved(game.orbitalWeaponId);
    final rotSpeed = evolved ? 4.4 : (2.3 + lvl * 0.28);
    _angle += rotSpeed * dt;
    position.setFrom(game.player.position);

    // Decay per-enemy hit cooldowns
    final expired = <EnemyComponent>[];
    _hitCooldowns.forEach((enemy, t) {
      final next = t - dt;
      if (next <= 0 || !enemy.isMounted || enemy.isDead) {
        expired.add(enemy);
      } else {
        _hitCooldowns[enemy] = next;
      }
    });
    for (final e in expired) {
      _hitCooldowns.remove(e);
    }

    final count = evolved ? 6 : (1 + lvl);
    final radius = evolved ? 82.0 : (58.0 + lvl * 4.0);
    final rawDamage = evolved ? 32.0 : (14.0 + lvl * 4.0);

    final enemies = List<EnemyComponent>.from(game.activeEnemies);
    for (int i = 0; i < count; i++) {
      final a = _angle + (pi * 2 / count) * i;
      final ox = position.x + cos(a) * radius;
      final oy = position.y + sin(a) * radius;

      for (final enemy in enemies) {
        if (!enemy.isMounted || enemy.isDead || _hitCooldowns.containsKey(enemy)) {
          continue;
        }
        final dx = enemy.position.x - ox;
        final dy = enemy.position.y - oy;
        final r = 15.0 + enemy.hitRadius;
        if (dx * dx + dy * dy <= r * r) {
          _hitCooldowns[enemy] = evolved ? 0.25 : 0.42;
          final kb = (enemy.position - position).normalized();
          game.hitEnemy(enemy, rawDamage, knockbackDir: kb, knockbackForce: 95);
        }
      }
    }
  }

  @override
  void render(Canvas canvas) {
    final lvl = game.build.weaponLevel(game.orbitalWeaponId);
    if (lvl <= 0) return;

    final evolved = game.build.isEvolved(game.orbitalWeaponId);
    final count = evolved ? 6 : (1 + lvl);
    final radius = evolved ? 82.0 : (58.0 + lvl * 4.0);
    final orbSize = evolved ? 26.0 : 21.0;

    // Subtle orbit ring trace
    canvas.drawCircle(
      Offset.zero,
      radius,
      Paint()
        ..color = (evolved ? const Color(0x33FFD444) : const Color(0x22F67E24))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    for (int i = 0; i < count; i++) {
      final a = _angle + (pi * 2 / count) * i;
      final ox = cos(a) * radius;
      final oy = sin(a) * radius;
      _orbSprite.render(
        canvas,
        position: Vector2(ox - orbSize / 2, oy - orbSize / 2),
        size: Vector2.all(orbSize),
        overridePaint: _pixelPaint,
      );
    }
  }
}
