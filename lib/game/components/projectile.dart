import 'dart:math';
import 'dart:ui';
import 'package:flame/components.dart';
import '../emberfall_game.dart';
import 'damage_number_layer.dart';
import 'enemy.dart';

class ProjectileComponent extends PositionComponent with HasGameReference<EmberfallGame> {
  static final Paint _pixelPaint = Paint()..filterQuality = FilterQuality.none;

  final Vector2 velocity;
  final double damage;
  final bool isPlayerProjectile;
  final String spriteAsset;
  final double hitRadius;
  int remainingPierce;
  double lifetime;
  final bool explosive;
  final DamageStyle damageStyle;
  final Set<EnemyComponent> _hitEnemies = {};
  late Sprite _sprite;

  ProjectileComponent({
    required Vector2 position,
    required this.velocity,
    required this.damage,
    required this.isPlayerProjectile,
    required this.spriteAsset,
    this.hitRadius = 12,
    this.remainingPierce = 1,
    this.lifetime = 2.1,
    this.explosive = false,
    this.damageStyle = DamageStyle.normal,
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
    _sprite = game.cachedSprite(spriteAsset);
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
      // O(1) spatial-grid collision query — ZERO List.from allocations!
      EnemyComponent? hitTarget;
      game.spatialGrid.queryRadius(position, hitRadius + 46, (enemy) {
        if (hitTarget != null || _hitEnemies.contains(enemy)) return;
        final combined = hitRadius + enemy.hitRadius;
        if (position.distanceToSquared(enemy.position) <= combined * combined) {
          hitTarget = enemy;
        }
      });

      if (hitTarget != null) {
        final enemy = hitTarget!;
        _hitEnemies.add(enemy);
        if (explosive) {
          game.damageEnemiesInRadius(
            position,
            56,
            damage,
            knockback: 90,
            style: DamageStyle.fire,
          );
          game.spawnExplosion(position);
        } else {
          game.hitEnemy(
            enemy,
            damage,
            knockbackDir: velocity.normalized(),
            knockbackForce: 75,
            style: damageStyle,
          );
        }
        remainingPierce -= 1;
        if (remainingPierce <= 0) {
          removeFromParent();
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
    if (!game.isOnScreen(position.x, position.y, size.x)) return;
    _sprite.render(canvas, size: size, overridePaint: _pixelPaint);
  }
}

class OrbitalRingComponent extends PositionComponent with HasGameReference<EmberfallGame> {
  static final Paint _pixelPaint = Paint()..filterQuality = FilterQuality.none;
  static final Paint _ringNormalPaint = Paint()
    ..color = const Color(0x22F67E24)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.5;
  static final Paint _ringEvoPaint = Paint()
    ..color = const Color(0x33FFD444)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.5;

  double _angle = 0;
  late Sprite _orbSprite;
  final Map<EnemyComponent, double> _hitCooldowns = {};
  final List<EnemyComponent> _expiredBuf = [];
  final Vector2 _orbCenter = Vector2.zero();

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

    // Decay per-enemy hit cooldowns with reusable scratch buffer
    _expiredBuf.clear();
    _hitCooldowns.forEach((enemy, t) {
      final next = t - dt;
      if (next <= 0 || !enemy.isMounted || enemy.isDead) {
        _expiredBuf.add(enemy);
      } else {
        _hitCooldowns[enemy] = next;
      }
    });
    for (int i = 0; i < _expiredBuf.length; i++) {
      _hitCooldowns.remove(_expiredBuf[i]);
    }

    final count = evolved ? 6 : (1 + lvl);
    final radius = evolved ? 82.0 : (58.0 + lvl * 4.0);
    final rawDamage = evolved ? 32.0 : (14.0 + lvl * 4.0);

    for (int i = 0; i < count; i++) {
      final a = _angle + (pi * 2 / count) * i;
      _orbCenter.setValues(position.x + cos(a) * radius, position.y + sin(a) * radius);

      game.spatialGrid.queryRadius(_orbCenter, 46, (enemy) {
        if (_hitCooldowns.containsKey(enemy)) return;
        final dx = enemy.position.x - _orbCenter.x;
        final dy = enemy.position.y - _orbCenter.y;
        final r = 15.0 + enemy.hitRadius;
        if (dx * dx + dy * dy <= r * r) {
          _hitCooldowns[enemy] = evolved ? 0.25 : 0.42;
          final kb = (enemy.position - position).normalized();
          game.hitEnemy(
            enemy,
            rawDamage,
            knockbackDir: kb,
            knockbackForce: 95,
            style: DamageStyle.arcane,
          );
        }
      });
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

    canvas.drawCircle(
      Offset.zero,
      radius,
      evolved ? _ringEvoPaint : _ringNormalPaint,
    );

    final sizeVec = Vector2.all(orbSize);
    for (int i = 0; i < count; i++) {
      final a = _angle + (pi * 2 / count) * i;
      final ox = cos(a) * radius;
      final oy = sin(a) * radius;
      _orbSprite.render(
        canvas,
        position: Vector2(ox - orbSize * 0.5, oy - orbSize * 0.5),
        size: sizeVec,
        overridePaint: _pixelPaint,
      );
    }
  }
}
