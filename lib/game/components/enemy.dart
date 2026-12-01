import 'dart:math';
import 'package:flame/components.dart';
import 'package:flame/sprite.dart';
import 'package:material_ui/material_ui.dart';
import '../data/enemies_data.dart';
import '../emberfall_game.dart';

class EnemyComponent extends PositionComponent with HasGameReference<EmberfallGame> {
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

  final Paint _normalPaint = Paint()..filterQuality = FilterQuality.none;
  final Paint _flashPaint = Paint()
    ..filterQuality = FilterQuality.none
    ..colorFilter = const ColorFilter.mode(Colors.white, BlendMode.srcATop);
  final Paint _chillPaint = Paint()
    ..filterQuality = FilterQuality.none
    ..colorFilter = const ColorFilter.mode(Color(0x995CE1E6), BlendMode.srcATop);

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
    _attackCooldown = 1.6 + Random().nextDouble() * 1.4;
  }

  void applyHit({
    required double damage,
    Vector2? knockbackDir,
    double knockbackForce = 70,
  }) {
    if (isDead) return;
    hp -= damage;
    _hitFlashTimer = 0.10;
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

    final toPlayer = game.player.position - position;
    final distSq = toPlayer.length2;
    if (toPlayer.x < -2) _facingLeft = true;
    if (toPlayer.x > 2) _facingLeft = false;

    if (_stunTimer <= 0 && distSq > 4) {
      final dir = toPlayer.normalized();
      final speedMult = _slowTimer > 0 ? 0.48 : 1.0;
      // Ranged enemies stop slightly further out to cast
      final keepDist = (def.shootsProjectiles && !def.isBoss && !def.isMiniBoss) ? 145.0 : 0.0;
      if (distSq > keepDist * keepDist) {
        position.addScaled(dir, def.speed * speedMult * dt);
      }
    }

    // Apply knockback decay
    if (_knockbackVel.length2 > 1) {
      position.addScaled(_knockbackVel, dt);
      _knockbackVel.scale(pow(0.08, dt).toDouble());
    }

    // Soft separation from immediate neighbors to keep swarms crisp and readable
    final enemies = game.activeEnemies;
    for (int i = 0; i < enemies.length; i++) {
      final other = enemies[i];
      if (identical(other, this) || other.isDead) continue;
      final dx = position.x - other.position.x;
      final dy = position.y - other.position.y;
      final minD = (hitRadius + other.hitRadius) * 0.72;
      final dSq = dx * dx + dy * dy;
      if (dSq > 0.01 && dSq < minD * minD) {
        final d = sqrt(dSq);
        final push = (minD - d) * 0.5;
        position.x += (dx / d) * push;
        position.y += (dy / d) * push;
        break; // single pair pass per frame keeps O(N) smooth
      }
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
        if (def.isBoss) {
          _attackCooldown = 2.6;
          game.fireBossRing(position, def.contactDamage * 0.75);
        } else if (def.isMiniBoss) {
          _attackCooldown = 2.4;
          game.fireEnemySpread(position, toPlayer.normalized(), 3, def.contactDamage * 0.65);
        } else {
          _attackCooldown = 2.8;
          game.fireEnemySpread(position, toPlayer.normalized(), 1, def.contactDamage * 0.75);
        }
      }
    }

    // Despawn very far normal enemies so they recycle near player
    if (!def.isBoss && !def.isMiniBoss && distSq > 820 * 820) {
      game.repositionFarEnemy(this);
    }
  }

  @override
  void render(Canvas canvas) {
    // Ground drop shadow
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.x / 2, size.y - 3),
        width: size.x * 0.65,
        height: size.y * 0.22,
      ),
      Paint()..color = const Color(0x66000000),
    );

    final paint = _hitFlashTimer > 0
        ? _flashPaint
        : (_slowTimer > 0 ? _chillPaint : _normalPaint);

    canvas.save();
    if (_facingLeft) {
      canvas.translate(size.x, 0);
      canvas.scale(-1, 1);
    }
    _ticker.getSprite().render(canvas, size: size, overridePaint: paint);
    canvas.restore();

    // Mini-boss / injured elite HP bar
    if (def.isMiniBoss || def.isBoss || hp < maxHp) {
      final barW = def.isBoss ? 72.0 : (def.isMiniBoss ? 52.0 : 26.0);
      final barH = def.isBoss ? 6.0 : 4.0;
      final bx = (size.x - barW) / 2;
      final by = -8.0;
      final pct = (hp / maxHp).clamp(0.0, 1.0);
      canvas.drawRect(
        Rect.fromLTWH(bx - 1, by - 1, barW + 2, barH + 2),
        Paint()..color = Colors.black,
      );
      canvas.drawRect(
        Rect.fromLTWH(bx, by, barW * pct, barH),
        Paint()
          ..color = def.isBoss
              ? const Color(0xFFFF3855)
              : (def.isMiniBoss ? const Color(0xFFFFB84D) : const Color(0xFFDA3038)),
      );
    }
  }
}
