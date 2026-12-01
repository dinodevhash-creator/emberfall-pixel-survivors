import 'dart:collection';
import 'dart:math';
import 'package:flame/components.dart';
import 'package:material_ui/material_ui.dart';
import '../emberfall_game.dart';

enum DamageStyle {
  normal,
  crit,
  fire,
  lightning,
  frost,
  holy,
  arcane,
  playerHurt,
  heal,
  gold,
}

class _StyleSpec {
  final Color color;
  final double fontSize;
  final double strokeWidth;
  final double popPeak;
  final double duration;
  final double initialVy;

  const _StyleSpec({
    required this.color,
    required this.fontSize,
    required this.strokeWidth,
    this.popPeak = 1.28,
    this.duration = 0.76,
    this.initialVy = -68.0,
  });
}

const Map<DamageStyle, _StyleSpec> _kStyleSpecs = {
  DamageStyle.normal: _StyleSpec(
    color: Color(0xFFFFFFFF),
    fontSize: 14.5,
    strokeWidth: 3.2,
  ),
  DamageStyle.crit: _StyleSpec(
    color: Color(0xFFFFD444),
    fontSize: 20.0,
    strokeWidth: 4.2,
    popPeak: 1.48,
    duration: 0.90,
    initialVy: -92.0,
  ),
  DamageStyle.fire: _StyleSpec(
    color: Color(0xFFFF9138),
    fontSize: 15.5,
    strokeWidth: 3.4,
  ),
  DamageStyle.lightning: _StyleSpec(
    color: Color(0xFF5CE1E6),
    fontSize: 15.5,
    strokeWidth: 3.4,
  ),
  DamageStyle.frost: _StyleSpec(
    color: Color(0xFF9EECFF),
    fontSize: 15.5,
    strokeWidth: 3.4,
  ),
  DamageStyle.holy: _StyleSpec(
    color: Color(0xFFFFF08A),
    fontSize: 15.0,
    strokeWidth: 3.4,
  ),
  DamageStyle.arcane: _StyleSpec(
    color: Color(0xFFE6D6FF),
    fontSize: 15.0,
    strokeWidth: 3.4,
  ),
  DamageStyle.playerHurt: _StyleSpec(
    color: Color(0xFFFF3855),
    fontSize: 17.0,
    strokeWidth: 3.8,
    popPeak: 1.38,
    duration: 0.84,
    initialVy: -76.0,
  ),
  DamageStyle.heal: _StyleSpec(
    color: Color(0xFF4AE86A),
    fontSize: 14.5,
    strokeWidth: 3.2,
    duration: 0.82,
  ),
  DamageStyle.gold: _StyleSpec(
    color: Color(0xFFFFD444),
    fontSize: 13.5,
    strokeWidth: 3.0,
    duration: 0.72,
  ),
};

class _CachedLabel {
  final TextPainter outline;
  final TextPainter fill;
  late final Offset _offset;

  _CachedLabel(String text, _StyleSpec spec)
      : outline = TextPainter(
          text: TextSpan(
            text: text,
            style: TextStyle(
              fontFamily: 'monospace',
              fontWeight: FontWeight.w900,
              fontSize: spec.fontSize,
              foreground: Paint()
                ..style = PaintingStyle.stroke
                ..strokeWidth = spec.strokeWidth
                ..strokeJoin = StrokeJoin.round
                ..color = const Color(0xFF0A0610),
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout(),
        fill = TextPainter(
          text: TextSpan(
            text: text,
            style: TextStyle(
              fontFamily: 'monospace',
              fontWeight: FontWeight.w900,
              fontSize: spec.fontSize,
              color: spec.color,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout() {
    _offset = Offset(-fill.width * 0.5, -fill.height * 0.5);
  }

  void paint(Canvas canvas) {
    outline.paint(canvas, _offset);
    fill.paint(canvas, _offset);
  }

  void dispose() {
    outline.dispose();
    fill.dispose();
  }
}

class _DamageSlot {
  bool active = false;
  double x = 0;
  double y = 0;
  double vx = 0;
  double vy = 0;
  double age = 0;
  double maxLife = 0.76;
  double popPeak = 1.28;
  _CachedLabel? label;
}

/// High-visibility, zero-churn pooled floating damage numbers layer.
/// Uses a fixed 32-slot ring buffer + 128-entry LRU TextPainter cache so
/// every hit displays crisp outlined arcade numbers at a locked 60 FPS.
class DamageNumberLayer extends PositionComponent with HasGameReference<EmberfallGame> {
  static const int _maxPoolSize = 32;
  static const int _litePoolSize = 20;
  static const int _maxCacheEntries = 128;

  final Random _rng = Random();
  final List<_DamageSlot> _slots = List.generate(_maxPoolSize, (_) => _DamageSlot());
  final LinkedHashMap<String, _CachedLabel> _labelCache = LinkedHashMap();

  int totalSpawned = 0;

  DamageNumberLayer() : super(priority: 95);

  int get activeCount {
    int count = 0;
    for (int i = 0; i < _slots.length; i++) {
      if (_slots[i].active) count += 1;
    }
    return count;
  }

  _CachedLabel _getLabel(String text, DamageStyle style) {
    final key = '${style.index}_$text';
    final existing = _labelCache.remove(key);
    if (existing != null) {
      _labelCache[key] = existing;
      return existing;
    }

    if (_labelCache.length >= _maxCacheEntries) {
      final oldestKey = _labelCache.keys.first;
      final removed = _labelCache.remove(oldestKey);
      // Do not dispose if still referenced by an active slot; mark detached
      bool inUse = false;
      for (int i = 0; i < _slots.length; i++) {
        if (_slots[i].active && identical(_slots[i].label, removed)) {
          inUse = true;
          break;
        }
      }
      if (!inUse) {
        removed?.dispose();
      }
    }

    final created = _CachedLabel(text, _kStyleSpecs[style]!);
    _labelCache[key] = created;
    return created;
  }

  void spawn({
    required Vector2 position,
    required String text,
    DamageStyle style = DamageStyle.normal,
    bool ignoreSetting = false,
  }) {
    if (!ignoreSetting && !game.saveManager.showDamageNumbers) return;

    final cap = game.lowGraphicsMode ? _litePoolSize : _maxPoolSize;
    _DamageSlot? target;
    double oldestAge = -1.0;
    _DamageSlot? oldestSlot;

    for (int i = 0; i < cap; i++) {
      final s = _slots[i];
      if (!s.active) {
        target = s;
        break;
      }
      if (s.age > oldestAge) {
        oldestAge = s.age;
        oldestSlot = s;
      }
    }
    target ??= oldestSlot ?? _slots[0];

    final spec = _kStyleSpecs[style]!;
    final spreadX = (_rng.nextDouble() - 0.5) * 18.0;
    final spreadY = (_rng.nextDouble() - 0.5) * 6.0;

    target
      ..active = true
      ..x = position.x + spreadX
      ..y = position.y - 16.0 + spreadY
      ..vx = (_rng.nextDouble() - 0.5) * 44.0
      ..vy = spec.initialVy * (0.9 + _rng.nextDouble() * 0.2)
      ..age = 0.0
      ..maxLife = spec.duration
      ..popPeak = spec.popPeak
      ..label = _getLabel(text, style);

    totalSpawned += 1;
  }

  @override
  void update(double dt) {
    super.update(dt);
    for (int i = 0; i < _slots.length; i++) {
      final s = _slots[i];
      if (!s.active) continue;
      s.age += dt;
      if (s.age >= s.maxLife) {
        s.active = false;
        s.label = null;
        continue;
      }
      s.x += s.vx * dt;
      s.y += s.vy * dt;
      // Smooth arcade arc deceleration (rises briskly, settles gently)
      s.vy += 115.0 * dt;
      if (s.vy > -6.0) s.vy = -6.0;
      s.vx *= (1.0 - (dt * 3.0).clamp(0.0, 0.5));
    }
  }

  @override
  void render(Canvas canvas) {
    for (int i = 0; i < _slots.length; i++) {
      final s = _slots[i];
      if (!s.active || s.label == null) continue;

      final t = (s.age / s.maxLife).clamp(0.0, 1.0);
      double scale;
      if (t < 0.14) {
        // Snappy pop-in from popPeak -> 1.0
        final p = t / 0.14;
        scale = s.popPeak + (1.0 - s.popPeak) * p;
      } else if (t > 0.74) {
        // Gentle shrink-out (no offscreen saveLayer alpha needed!)
        final p = (t - 0.74) / 0.26;
        scale = (1.0 - 0.35 * p).clamp(0.55, 1.0);
      } else {
        scale = 1.0;
      }

      canvas.save();
      canvas.translate(s.x, s.y);
      if ((scale - 1.0).abs() > 0.01) {
        canvas.scale(scale, scale);
      }
      s.label!.paint(canvas);
      canvas.restore();
    }
  }

  @override
  void onRemove() {
    for (final slot in _slots) {
      slot.active = false;
      slot.label = null;
    }
    for (final label in _labelCache.values) {
      label.dispose();
    }
    _labelCache.clear();
    super.onRemove();
  }
}
