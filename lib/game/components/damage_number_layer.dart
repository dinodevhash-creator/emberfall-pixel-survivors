import 'dart:math';
import 'dart:ui' as ui;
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
  final double baseScale;
  final double popPeak;
  final double duration;
  final double initialVy;

  const _StyleSpec({
    required this.color,
    this.baseScale = 0.86,
    this.popPeak = 1.28,
    this.duration = 0.74,
    this.initialVy = -66.0,
  });
}

const Map<DamageStyle, _StyleSpec> _kStyleSpecs = {
  DamageStyle.normal: _StyleSpec(color: Color(0xFFFFFFFF), baseScale: 0.85),
  DamageStyle.crit: _StyleSpec(
    color: Color(0xFFFFD444),
    baseScale: 1.18,
    popPeak: 1.44,
    duration: 0.88,
    initialVy: -88.0,
  ),
  DamageStyle.fire: _StyleSpec(color: Color(0xFFFF9138), baseScale: 0.90),
  DamageStyle.lightning: _StyleSpec(color: Color(0xFF5CE1E6), baseScale: 0.90),
  DamageStyle.frost: _StyleSpec(color: Color(0xFF9EECFF), baseScale: 0.90),
  DamageStyle.holy: _StyleSpec(color: Color(0xFFFFF08A), baseScale: 0.88),
  DamageStyle.arcane: _StyleSpec(color: Color(0xFFE6D6FF), baseScale: 0.88),
  DamageStyle.playerHurt: _StyleSpec(
    color: Color(0xFFFF3855),
    baseScale: 1.02,
    popPeak: 1.35,
    duration: 0.82,
    initialVy: -76.0,
  ),
  DamageStyle.heal: _StyleSpec(color: Color(0xFF4AE86A), baseScale: 0.86, duration: 0.80),
  DamageStyle.gold: _StyleSpec(color: Color(0xFFFFD444), baseScale: 0.78, duration: 0.68),
};

class _DamageSlot {
  bool active = false;
  double x = 0;
  double y = 0;
  double vx = 0;
  double vy = 0;
  double age = 0;
  double maxLife = 0.74;
  double baseScale = 0.86;
  double popPeak = 1.28;
  Color color = Colors.white;
  String text = '';
}

/// Ultra-fast 1-draw-call GPU bitmap damage numbers layer.
/// Replaces stroked TextPainter (which caused Impeller vector path tessellation lag)
/// with a single batched `Canvas.drawAtlas` call over `damage_font.png`!
class DamageNumberLayer extends PositionComponent with HasGameReference<EmberfallGame> {
  static const int _maxPoolSize = 32;
  static const int _litePoolSize = 18;
  static const String _glyphOrder = '0123456789+-!gHP';
  static const double _cellW = 16.0;
  static const double _cellH = 20.0;
  static const double _charAdvance = 13.0;

  static final Paint _atlasPaint = Paint()..filterQuality = FilterQuality.none;
  static final List<ui.Rect> _glyphRects = List.generate(
    _glyphOrder.length,
    (i) => ui.Rect.fromLTWH(i * _cellW, 0, _cellW, _cellH),
  );

  final Random _rng = Random();
  final List<_DamageSlot> _slots = List.generate(_maxPoolSize, (_) => _DamageSlot());

  // Reusable GPU drawAtlas batch buffers — ZERO per-frame allocations!
  final List<ui.RSTransform> _transforms = [];
  final List<ui.Rect> _rects = [];
  final List<ui.Color> _colors = [];

  ui.Image? _fontAtlas;
  int totalSpawned = 0;

  DamageNumberLayer() : super(priority: 95);

  @override
  Future<void> onLoad() async {
    _fontAtlas = game.images.fromCache('damage_font.png');
  }

  int get activeCount {
    int count = 0;
    for (int i = 0; i < _slots.length; i++) {
      if (_slots[i].active) count += 1;
    }
    return count;
  }

  int _glyphIndex(int codeUnit) {
    if (codeUnit >= 48 && codeUnit <= 57) return codeUnit - 48; // '0'..'9'
    switch (codeUnit) {
      case 43:
        return 10; // '+'
      case 45:
        return 11; // '-'
      case 33:
        return 12; // '!'
      case 103:
        return 13; // 'g'
      case 72:
        return 14; // 'H'
      case 80:
        return 15; // 'P'
      default:
        return -1;
    }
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
      ..vx = (_rng.nextDouble() - 0.5) * 42.0
      ..vy = spec.initialVy * (0.9 + _rng.nextDouble() * 0.2)
      ..age = 0.0
      ..maxLife = spec.duration
      ..baseScale = spec.baseScale
      ..popPeak = spec.popPeak
      ..color = spec.color
      ..text = text;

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
        continue;
      }
      s.x += s.vx * dt;
      s.y += s.vy * dt;
      s.vy += 115.0 * dt;
      if (s.vy > -6.0) s.vy = -6.0;
      s.vx *= (1.0 - (dt * 3.0).clamp(0.0, 0.5));
    }
  }

  @override
  void render(Canvas canvas) {
    final atlas = _fontAtlas;
    if (atlas == null) return;

    _transforms.clear();
    _rects.clear();
    _colors.clear();

    for (int i = 0; i < _slots.length; i++) {
      final s = _slots[i];
      if (!s.active) continue;

      final t = (s.age / s.maxLife).clamp(0.0, 1.0);
      double animScale;
      if (t < 0.14) {
        final p = t / 0.14;
        animScale = s.popPeak + (1.0 - s.popPeak) * p;
      } else if (t > 0.74) {
        final p = (t - 0.74) / 0.26;
        animScale = (1.0 - 0.35 * p).clamp(0.55, 1.0);
      } else {
        animScale = 1.0;
      }

      final scale = s.baseScale * animScale;
      final str = s.text;
      final len = str.length;
      final totalW = len * _charAdvance * scale;
      double cursorX = s.x - totalW * 0.5;
      final drawY = s.y - (_cellH * scale * 0.5);

      for (int c = 0; c < len; c++) {
        final code = str.codeUnitAt(c);
        if (code == 32) {
          cursorX += _charAdvance * 0.55 * scale;
          continue;
        }
        final gi = _glyphIndex(code);
        if (gi < 0) continue;
        _rects.add(_glyphRects[gi]);
        _transforms.add(ui.RSTransform(scale, 0.0, cursorX, drawY));
        _colors.add(s.color);
        cursorX += _charAdvance * scale;
      }
    }

    if (_transforms.isNotEmpty) {
      canvas.drawAtlas(
        atlas,
        _transforms,
        _rects,
        _colors,
        BlendMode.modulate,
        null,
        _atlasPaint,
      );
    }
  }
}
