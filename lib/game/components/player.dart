import 'dart:ui';
import 'package:flame/components.dart';
import 'package:flame/sprite.dart';
import '../emberfall_game.dart';

class PlayerComponent extends PositionComponent with HasGameReference<EmberfallGame> {
  final String spriteAsset;
  late SpriteAnimation _anim;
  late SpriteAnimationTicker _ticker;

  final Vector2 facingDir = Vector2(1, 0);
  bool _facingLeft = false;
  double invulnTimer = 0;

  final Paint _pixelPaint = Paint()..filterQuality = FilterQuality.none;

  PlayerComponent({required this.spriteAsset})
      : super(
          position: Vector2.zero(),
          size: Vector2.all(40),
          anchor: Anchor.center,
          priority: 40,
        );

  @override
  Future<void> onLoad() async {
    final img = game.images.fromCache(spriteAsset);
    final sheet = SpriteSheet(image: img, srcSize: Vector2(32, 32));
    _anim = sheet.createAnimation(row: 0, stepTime: 0.13, from: 0, to: 4);
    _ticker = _anim.createTicker();
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (invulnTimer > 0) invulnTimer -= dt;

    final input = game.moveInput;
    if (input.length2 > 0.01) {
      final dir = input.normalized();
      facingDir.setFrom(dir);
      if (dir.x < -0.1) _facingLeft = true;
      if (dir.x > 0.1) _facingLeft = false;
      position.addScaled(dir, game.build.moveSpeed * dt);
      _ticker.update(dt);
    } else {
      _ticker.update(dt * 0.35);
    }
  }

  @override
  void render(Canvas canvas) {
    // Blink briefly during post-hit invulnerability
    if (invulnTimer > 0 && ((invulnTimer * 18).floor().isEven)) {
      return;
    }

    // Crisp drop shadow
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.x / 2, size.y - 3),
        width: 24,
        height: 9,
      ),
      Paint()..color = const Color(0x80000000),
    );

    canvas.save();
    if (_facingLeft) {
      canvas.translate(size.x, 0);
      canvas.scale(-1, 1);
    }
    _ticker.getSprite().render(canvas, size: size, overridePaint: _pixelPaint);
    canvas.restore();

    // Compact crisp pixel HP bar underneath feet
    const barW = 34.0;
    const barH = 4.5;
    final bx = (size.x - barW) / 2;
    final by = size.y + 4;
    final pct = (game.hp / game.build.maxHp).clamp(0.0, 1.0);
    canvas.drawRect(
      Rect.fromLTWH(bx - 1, by - 1, barW + 2, barH + 2),
      Paint()..color = const Color(0xFF0E0B16),
    );
    canvas.drawRect(
      Rect.fromLTWH(bx, by, barW * pct, barH),
      Paint()
        ..color = pct > 0.35 ? const Color(0xFF44C454) : const Color(0xFFFF3855),
    );
  }
}
