import 'dart:math';
import 'package:flame/components.dart';
import 'package:material_ui/material_ui.dart';
import '../emberfall_game.dart';

class FloatingTextComponent extends PositionComponent {
  final String text;
  final Color color;
  final double fontSize;
  double _life = 0.68;
  final double _maxLife = 0.68;

  FloatingTextComponent({
    required Vector2 position,
    required this.text,
    required this.color,
    this.fontSize = 13,
  }) : super(position: position, priority: 90);

  @override
  void update(double dt) {
    super.update(dt);
    _life -= dt;
    position.y -= 36 * dt;
    if (_life <= 0) {
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    final alpha = (_life / _maxLife).clamp(0.0, 1.0);
    final style = TextStyle(
      fontFamily: 'monospace',
      fontWeight: FontWeight.w900,
      fontSize: fontSize,
      color: color.withValues(alpha: alpha),
      shadows: [
        Shadow(
          color: Colors.black.withValues(alpha: alpha * 0.9),
          offset: const Offset(1.5, 1.5),
        ),
      ],
    );
    final tp = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
  }
}

class _PixelSpark {
  double x = 0;
  double y = 0;
  double vx;
  double vy;
  double size;
  Color color;

  _PixelSpark(this.vx, this.vy, this.size, this.color);
}

class PixelParticleBurst extends PositionComponent {
  final List<_PixelSpark> _sparks = [];
  double _life = 0.36;
  final double _maxLife = 0.36;
  final Paint _paint = Paint();

  PixelParticleBurst({
    required Vector2 position,
    required Color primaryColor,
    Color? secondaryColor,
    int count = 8,
    double speed = 110,
  }) : super(position: position, priority: 80) {
    final rng = Random();
    for (int i = 0; i < count; i++) {
      final ang = rng.nextDouble() * pi * 2;
      final spd = speed * (0.4 + rng.nextDouble() * 0.8);
      final col = (secondaryColor != null && i.isOdd) ? secondaryColor : primaryColor;
      _sparks.add(_PixelSpark(
        cos(ang) * spd,
        sin(ang) * spd,
        3.0 + rng.nextInt(3).toDouble(),
        col,
      ));
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    _life -= dt;
    for (final s in _sparks) {
      s.x += s.vx * dt;
      s.y += s.vy * dt;
      s.vx *= 0.92;
      s.vy *= 0.92;
    }
    if (_life <= 0) removeFromParent();
  }

  @override
  void render(Canvas canvas) {
    final alpha = (_life / _maxLife).clamp(0.0, 1.0);
    for (final s in _sparks) {
      _paint.color = s.color.withValues(alpha: alpha);
      canvas.drawRect(
        Rect.fromCenter(center: Offset(s.x, s.y), width: s.size, height: s.size),
        _paint,
      );
    }
  }
}

class FrostNovaEffect extends PositionComponent {
  final double maxRadius;
  final bool evolved;
  double _elapsed = 0;
  final double _duration = 0.38;

  FrostNovaEffect({
    required Vector2 position,
    required this.maxRadius,
    this.evolved = false,
  }) : super(position: position, priority: 45);

  @override
  void update(double dt) {
    super.update(dt);
    _elapsed += dt;
    if (_elapsed >= _duration) removeFromParent();
  }

  @override
  void render(Canvas canvas) {
    final t = (_elapsed / _duration).clamp(0.0, 1.0);
    final r = maxRadius * (0.2 + 0.8 * t);
    final alpha = (1.0 - t);
    final fillPaint = Paint()
      ..color = (evolved ? const Color(0xFF38A8E8) : const Color(0xFF9EECFF))
          .withValues(alpha: alpha * 0.28);
    final ringPaint = Paint()
      ..color = const Color(0xFFE0FAFF).withValues(alpha: alpha * 0.9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = evolved ? 5.0 : 3.5;
    canvas.drawCircle(Offset.zero, r, fillPaint);
    canvas.drawCircle(Offset.zero, r, ringPaint);
  }
}

class LightningBoltEffect extends PositionComponent {
  final bool evolved;
  double _life = 0.22;
  final double _maxLife = 0.22;
  final List<Offset> _points = [];

  LightningBoltEffect({required Vector2 targetPosition, this.evolved = false})
      : super(position: targetPosition, priority: 85) {
    final rng = Random();
    double y = -220;
    double x = (rng.nextDouble() - 0.5) * 30;
    _points.add(Offset(x, y));
    for (int i = 1; i < 7; i++) {
      y = -220 + (220 / 7) * i;
      x = (rng.nextDouble() - 0.5) * 28;
      _points.add(Offset(x, y));
    }
    _points.add(Offset.zero);
  }

  @override
  void update(double dt) {
    super.update(dt);
    _life -= dt;
    if (_life <= 0) removeFromParent();
  }

  @override
  void render(Canvas canvas) {
    final alpha = (_life / _maxLife).clamp(0.0, 1.0);
    final outer = Paint()
      ..color = (evolved ? const Color(0xFFFFD444) : const Color(0xFF5CE1E6))
          .withValues(alpha: alpha * 0.85)
      ..strokeWidth = evolved ? 7.0 : 5.0
      ..strokeCap = StrokeCap.square;
    final core = Paint()
      ..color = Colors.white.withValues(alpha: alpha)
      ..strokeWidth = 2.5;

    for (int i = 0; i < _points.length - 1; i++) {
      canvas.drawLine(_points[i], _points[i + 1], outer);
      canvas.drawLine(_points[i], _points[i + 1], core);
    }
    canvas.drawCircle(
      Offset.zero,
      evolved ? 24 * alpha : 16 * alpha,
      Paint()..color = const Color(0xFF9EECFF).withValues(alpha: alpha * 0.45),
    );
  }
}

class HolyGroundZone extends PositionComponent with HasGameReference<EmberfallGame> {
  final double radius;
  final double tickDamage;
  final bool evolved;
  double _remaining = 4.2;
  double _tickTimer = 0.0;
  double _pulse = 0.0;

  HolyGroundZone({
    required Vector2 position,
    required this.radius,
    required this.tickDamage,
    this.evolved = false,
  }) : super(position: position, priority: 5);

  @override
  void update(double dt) {
    super.update(dt);
    _remaining -= dt;
    _pulse += dt * 4.0;
    _tickTimer -= dt;
    if (_tickTimer <= 0) {
      _tickTimer = evolved ? 0.32 : 0.45;
      game.damageEnemiesInRadius(
        position,
        radius,
        tickDamage,
        knockback: 18,
      );
    }
    if (_remaining <= 0) {
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    final fade = (_remaining / 0.8).clamp(0.0, 1.0);
    final pulseFactor = 0.88 + 0.12 * sin(_pulse);
    final baseCol = evolved ? const Color(0xFFFF6B2B) : const Color(0xFFFFC145);

    canvas.drawCircle(
      Offset.zero,
      radius * pulseFactor,
      Paint()..color = baseCol.withValues(alpha: 0.16 * fade),
    );
    canvas.drawCircle(
      Offset.zero,
      radius,
      Paint()
        ..color = baseCol.withValues(alpha: 0.65 * fade)
        ..style = PaintingStyle.stroke
        ..strokeWidth = evolved ? 3.5 : 2.5,
    );
    canvas.drawCircle(
      Offset.zero,
      radius * 0.55 * pulseFactor,
      Paint()
        ..color = const Color(0xFFFFE58F).withValues(alpha: 0.35 * fade)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
  }
}
