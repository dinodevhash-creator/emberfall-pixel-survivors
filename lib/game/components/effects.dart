import 'dart:math';
import 'package:flame/components.dart';
import 'package:material_ui/material_ui.dart';
import '../emberfall_game.dart';
import 'damage_number_layer.dart';

/// High-performance floating damage text: lays out TextPainter ONCE in constructor
/// (eliminating 1,000+ per-second TextPainter.layout() calls on Android!).
class FloatingTextComponent extends PositionComponent {
  static int activeCount = 0;

  final String text;
  final Color color;
  final double fontSize;
  late final TextPainter _painter;
  late final Offset _drawOffset;
  double _life = 0.56;

  FloatingTextComponent({
    required Vector2 position,
    required this.text,
    required this.color,
    this.fontSize = 13,
  }) : super(position: position, priority: 90) {
    activeCount += 1;
    _painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: 'monospace',
          fontWeight: FontWeight.w900,
          fontSize: fontSize,
          color: color,
          shadows: const [
            Shadow(color: Colors.black, offset: Offset(1.2, 1.2)),
          ],
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    _drawOffset = Offset(-_painter.width / 2, -_painter.height / 2);
  }

  @override
  void update(double dt) {
    super.update(dt);
    _life -= dt;
    position.y -= 38 * dt;
    if (_life <= 0) {
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    _painter.paint(canvas, _drawOffset);
  }

  @override
  void onRemove() {
    activeCount = max(0, activeCount - 1);
    _painter.dispose();
    super.onRemove();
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
  static int activeCount = 0;
  static final Random _rng = Random();
  static final Paint _sharedPaint = Paint();

  final List<_PixelSpark> _sparks = [];
  double _life = 0.30;
  final double _maxLife = 0.30;

  PixelParticleBurst({
    required Vector2 position,
    required Color primaryColor,
    Color? secondaryColor,
    int count = 6,
    double speed = 105,
  }) : super(position: position, priority: 80) {
    activeCount += 1;
    final actualCount = min(count, 10);
    for (int i = 0; i < actualCount; i++) {
      final ang = _rng.nextDouble() * pi * 2;
      final spd = speed * (0.45 + _rng.nextDouble() * 0.7);
      final col = (secondaryColor != null && i.isOdd) ? secondaryColor : primaryColor;
      _sparks.add(_PixelSpark(
        cos(ang) * spd,
        sin(ang) * spd,
        3.0 + _rng.nextInt(2).toDouble(),
        col,
      ));
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    _life -= dt;
    final damp = 1.0 - (dt * 4.2).clamp(0.0, 0.5);
    for (int i = 0; i < _sparks.length; i++) {
      final s = _sparks[i];
      s.x += s.vx * dt;
      s.y += s.vy * dt;
      s.vx *= damp;
      s.vy *= damp;
    }
    if (_life <= 0) removeFromParent();
  }

  @override
  void render(Canvas canvas) {
    final alpha = (_life / _maxLife).clamp(0.0, 1.0);
    for (int i = 0; i < _sparks.length; i++) {
      final s = _sparks[i];
      _sharedPaint.color = s.color.withValues(alpha: alpha);
      canvas.drawRect(
        Rect.fromCenter(center: Offset(s.x, s.y), width: s.size, height: s.size),
        _sharedPaint,
      );
    }
  }

  @override
  void onRemove() {
    activeCount = max(0, activeCount - 1);
    super.onRemove();
  }
}

class FrostNovaEffect extends PositionComponent {
  static final Paint _fillPaint = Paint();
  static final Paint _ringPaint = Paint()..style = PaintingStyle.stroke;

  final double maxRadius;
  final bool evolved;
  double _elapsed = 0;
  final double _duration = 0.34;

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
    _fillPaint.color = (evolved ? const Color(0xFF38A8E8) : const Color(0xFF9EECFF))
        .withValues(alpha: alpha * 0.25);
    _ringPaint
      ..color = const Color(0xFFE0FAFF).withValues(alpha: alpha * 0.9)
      ..strokeWidth = evolved ? 4.5 : 3.0;
    canvas.drawCircle(Offset.zero, r, _fillPaint);
    canvas.drawCircle(Offset.zero, r, _ringPaint);
  }
}

class LightningBoltEffect extends PositionComponent {
  static final Random _rng = Random();
  static final Paint _outerPaint = Paint()..strokeCap = StrokeCap.square;
  static final Paint _corePaint = Paint()..strokeWidth = 2.2;
  static final Paint _flashPaint = Paint();

  final bool evolved;
  double _life = 0.20;
  final double _maxLife = 0.20;
  final List<Offset> _points = [];

  LightningBoltEffect({required Vector2 targetPosition, this.evolved = false})
      : super(position: targetPosition, priority: 85) {
    double y = -200;
    double x = (_rng.nextDouble() - 0.5) * 26;
    _points.add(Offset(x, y));
    for (int i = 1; i < 6; i++) {
      y = -200 + (200 / 6) * i;
      x = (_rng.nextDouble() - 0.5) * 24;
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
    _outerPaint
      ..color = (evolved ? const Color(0xFFFFD444) : const Color(0xFF5CE1E6))
          .withValues(alpha: alpha * 0.85)
      ..strokeWidth = evolved ? 6.5 : 4.5;
    _corePaint.color = Colors.white.withValues(alpha: alpha);
    _flashPaint.color = const Color(0xFF9EECFF).withValues(alpha: alpha * 0.42);

    for (int i = 0; i < _points.length - 1; i++) {
      canvas.drawLine(_points[i], _points[i + 1], _outerPaint);
      canvas.drawLine(_points[i], _points[i + 1], _corePaint);
    }
    canvas.drawCircle(Offset.zero, evolved ? 22 * alpha : 14 * alpha, _flashPaint);
  }
}

class HolyGroundZone extends PositionComponent with HasGameReference<EmberfallGame> {
  static final Paint _fillPaint = Paint();
  static final Paint _ringPaint = Paint()..style = PaintingStyle.stroke;

  final double radius;
  final double tickDamage;
  final bool evolved;
  double _remaining = 4.0;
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
      _tickTimer = evolved ? 0.34 : 0.46;
      game.damageEnemiesInRadius(
        position,
        radius,
        tickDamage,
        knockback: 18,
        style: DamageStyle.holy,
      );
    }
    if (_remaining <= 0) {
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    final fade = (_remaining / 0.8).clamp(0.0, 1.0);
    final pulseFactor = 0.90 + 0.10 * sin(_pulse);
    final baseCol = evolved ? const Color(0xFFFF6B2B) : const Color(0xFFFFC145);

    _fillPaint.color = baseCol.withValues(alpha: 0.16 * fade);
    _ringPaint
      ..color = baseCol.withValues(alpha: 0.65 * fade)
      ..strokeWidth = evolved ? 3.2 : 2.2;

    canvas.drawCircle(Offset.zero, radius * pulseFactor, _fillPaint);
    canvas.drawCircle(Offset.zero, radius, _ringPaint);
  }
}
