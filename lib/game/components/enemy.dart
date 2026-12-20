import 'dart:math';
import 'package:flame/components.dart';
import 'package:flame/sprite.dart';
import 'package:material_ui/material_ui.dart';
import '../data/enemies_data.dart';
import '../emberfall_game.dart';

class EnemyComponent extends PositionComponent with HasGameReference<EmberfallGame> {
  static final Random _rng = Random();
  static final Paint _normalPaint = Paint()..filterQuality = FilterQuality.none;
  static final Paint _shadowPaint = Paint()..color = const Color(0x55000000);
  static final Paint _hitOverlayPaint = Paint()..color = const Color(0xAAFFFFFF);
  static final Paint _chillRingPaint = Paint()
    ..color = const Color(0xCC5CE1E6)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.0;
  static final Paint _hpBgPaint = Paint()..color = Colors.black;
  static final Paint _hpBossPaint = Paint()..color = const Color(0xFFFF3855);
  static final Paint _hpMiniPaint = Paint()..color = const Color(0xFFFFB84D);
  static final Paint _hpMobPaint = Paint()..color = const Color(0xFFDA3038);

  final EnemyDef def;
  double maxHp;
  double hp;
  bool isDead = false;

  late SpriteAnimation _anim;
  late SpriteAnimationTicker _ticker;
  bool _facingLeft = false;

  double _hitFlashTimer = 0;
  double _slowTimer = 0;
  double _stunTimer = 0;
  final Vector2 _knockbackVel = Vector2.zero();
  double _attackCooldown = 2.4;

  EnemyComponent({
    required Vector2 position,
    required this.def,
    required double hpScale,
  })  : maxHp = def.baseHp * hpScale,
        hp = def.baseHp * hpScale,
        super(
          position: position,
          size: Vector2.all(def.renderSize),
          anchor: Anchor.center,
          priority: def.isBoss ? 48 : (def.isMiniBoss ? 44 : 35),
        );

  double get hitRadius => def.renderSize * 0.36;

  @override
  Future<void> onLoad() async {
    final img = game.images.fromCache(def.spriteAsset);
    final sheet = SpriteSheet(
      image: img,
      srcSize: Vector2(def.frameWidth, def.frameHeight),
    );
    _anim = sheet.createAnimation(
      row: 0,
      stepTime: def.isBoss ? 0.16 : 0.14,
      from: 0,
      to: 4,
    );
    _ticker = _anim.createTicker();
    _attackCooldown = 1.6 + _rng.nextDouble() * 1.4;
  }

  void applyHit({
    required double damage,
    Vector2? knockbackDir,
    double knockbackForce = 70,
  }) {
    if (isDead) return;
    hp -= damage;
    _hitFlashTimer = 0.09;
    if (knockbackDir != null && !def.isBoss) {
      final resist = def.isMiniBoss ? 0.25 : 1.0;
      _knockbackVel.setFrom(knockbackDir * (knockbackForce * resist));
    }
    if (hp <= 0) {
      isDead = true;
      game.onEnemyKilled(this);
      removeFromParent();
    }
  }

  void applyChill(double duration) {
    _slowTimer = max(_slowTimer, duration);
  }

  void applyStun(double duration) {
    if (def.isBoss) return;
    _stunTimer = max(_stunTimer, duration);
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (isDead) return;
    _ticker.update(dt);

    if (_hitFlashTimer > 0) _hitFlashTimer -= dt;
    if (_slowTimer > 0) _slowTimer -= dt;
    if (_stunTimer > 0) _stunTimer -= dt;

    final playerPos = game.player.position;
    final dx = playerPos.x - position.x;
    final dy = playerPos.y - position.y;
    final distSq = dx * dx + dy * dy;

    if (dx < -2) _facingLeft = true;
    if (dx > 2) _facingLeft = false;

    if (_stunTimer <= 0 && distSq > 4) {
      final invDist = 1.0 / sqrt(distSq);
      final speedMult = _slowTimer > 0 ? 0.48 : 1.0;
      final keepDist = (def.shootsProjectiles && !def.isBoss && !def.isMiniBoss) ? 145.0 : 0.0;
      if (distSq > keepDist * keepDist) {
        final step = def.speed * speedMult * game.enemySpeedMultiplier * dt;
        position.x += dx * invDist * step;
        position.y += dy * invDist * step;
      }
    }

    // Apply knockback decay (fast exponential approximation without pow())
    if (_knockbackVel.length2 > 1) {
      position.addScaled(_knockbackVel, dt);
      final damp = (1.0 - dt * 6.5).clamp(0.0, 1.0);
      _knockbackVel.scale(damp);
    }

    // O(1) spatial-grid separation against immediate neighbor only!
    final sepRadius = hitRadius * 1.6;
    final other = game.spatialGrid.findFirstInRadius(position, sepRadius, (e) {
      if (identical(e, this)) return false;
      final ox = position.x - e.position.x;
      final oy = position.y - e.position.y;
      final minD = (hitRadius + e.hitRadius) * 0.72;
      final dSq = ox * ox + oy * oy;
      return dSq > 0.01 && dSq < minD * minD;
    });
    if (other != null) {
      final ox = position.x - other.position.x;
      final oy = position.y - other.position.y;
      final minD = (hitRadius + other.hitRadius) * 0.72;
      final d = sqrt(ox * ox + oy * oy);
      final push = (minD - d) * 0.5;
      position.x += (ox / d) * push;
      position.y += (oy / d) * push;
    }

    // Contact damage with player
    final hitDist = hitRadius + 13.0;
    if (distSq <= hitDist * hitDist) {
      game.damagePlayer(def.contactDamage);
    }

    // Ranged / Boss spell patterns
    if (def.shootsProjectiles && _stunTimer <= 0) {
      _attackCooldown -= dt;
      if (_attackCooldown <= 0 && distSq < 340 * 340) {
        final dir = distSq > 1 ? Vector2(dx, dy).normalized() : Vector2(1, 0);
        if (def.isBoss) {
          _attackCooldown = game.nightmareMode ? 2.1 : 2.6;
          game.fireBossRing(position, def.contactDamage * 0.75);
        } else if (def.isMiniBoss) {
          _attackCooldown = 2.4;
          game.fireEnemySpread(position, dir, 3, def.contactDamage * 0.65);
        } else {
          _attackCooldown = 2.8;
          game.fireEnemySpread(position, dir, 1, def.contactDamage * 0.75);
        }
      }
    }

    // Recycle very far normal enemies near player
    if (!def.isBoss && !def.isMiniBoss && distSq > 760 * 760) {
      game.repositionFarEnemy(this);
    }
  }

  @override
  void render(Canvas canvas) {
    // Skip drop shadow in low-graphics mode for extra mobile FPS
    if (!game.lowGraphicsMode) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(size.x * 0.5, size.y - 3),
          width: size.x * 0.62,
          height: size.y * 0.20,
        ),
        _shadowPaint,
      );
    }

    // Lightweight frost ring indicator (zero offscreen ColorFilter saveLayer!)
    if (_slowTimer > 0) {
      canvas.drawCircle(
        Offset(size.x * 0.5, size.y * 0.55),
        size.x * 0.42,
        _chillRingPaint,
      );
    }

    if (_facingLeft) {
      canvas.save();
      canvas.translate(size.x, 0);
      canvas.scale(-1, 1);
      _ticker.getSprite().render(canvas, size: size, overridePaint: _normalPaint);
      canvas.restore();
    } else {
      _ticker.getSprite().render(canvas, size: size, overridePaint: _normalPaint);
    }

    // Lightweight hit flash rect (avoids expensive offscreen ColorFilter pass on mobile GPUs!)
    if (_hitFlashTimer > 0) {
      canvas.drawRect(
        Rect.fromLTWH(size.x * 0.18, size.y * 0.15, size.x * 0.64, size.y * 0.68),
        _hitOverlayPaint,
      );
    }

    // HP bar for bosses, mini-bosses, or damaged enemies
    if (def.isMiniBoss || def.isBoss || hp < maxHp) {
      final barW = def.isBoss ? 72.0 : (def.isMiniBoss ? 52.0 : 24.0);
      final barH = def.isBoss ? 6.0 : 3.5;
      final bx = (size.x - barW) * 0.5;
      const by = -7.0;
      final pct = (hp / maxHp).clamp(0.0, 1.0);
      canvas.drawRect(Rect.fromLTWH(bx - 1, by - 1, barW + 2, barH + 2), _hpBgPaint);
      canvas.drawRect(
        Rect.fromLTWH(bx, by, barW * pct, barH),
        def.isBoss ? _hpBossPaint : (def.isMiniBoss ? _hpMiniPaint : _hpMobPaint),
      );
    }
  }
}
