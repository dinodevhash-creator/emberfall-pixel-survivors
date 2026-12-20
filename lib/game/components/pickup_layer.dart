import 'dart:math';
import 'dart:ui' as ui;
import 'package:flame/components.dart';
import '../emberfall_game.dart';
import 'pickup.dart';

class _PickupSlot {
  bool active = false;
  double x = 0;
  double y = 0;
  PickupKind kind = PickupKind.xpSmall;
  int value = 5;
  bool magnetized = false;
  double bobPhase = 0;
}

/// High-performance pooled & GPU-batched pickup layer.
/// Replaces up to 110 individual Flame PickupComponent nodes (110 draw calls & 6,600 Vector2/s)
/// with 1 component rendering all visible pickups via Canvas.drawAtlas + viewport frustum culling!
class PickupLayer extends Component with HasGameReference<EmberfallGame> {
  static const int _maxPool = 96;
  static const int _litePool = 60;
  static final ui.Paint _pixelPaint = ui.Paint()..filterQuality = ui.FilterQuality.none;
  static final ui.Paint _chestGlowPaint = ui.Paint()..color = const ui.Color(0x44FFD444);

  final Random _rng = Random();
  final List<_PickupSlot> _slots = List.generate(_maxPool, (_) => _PickupSlot());

  final Map<PickupKind, ui.Image> _images = {};
  final Map<PickupKind, ui.Rect> _srcRects = {};
  final Map<PickupKind, List<ui.RSTransform>> _batchTransforms = {
    for (final k in PickupKind.values) k: <ui.RSTransform>[],
  };
  final Map<PickupKind, List<ui.Rect>> _batchRects = {
    for (final k in PickupKind.values) k: <ui.Rect>[],
  };

  int activeCount = 0;

  PickupLayer() : super(priority: 15);

  static String _assetFor(PickupKind kind) {
    switch (kind) {
      case PickupKind.xpSmall:
        return 'xp_gem_small.png';
      case PickupKind.xpMedium:
        return 'xp_gem_medium.png';
      case PickupKind.xpLarge:
        return 'xp_gem_large.png';
      case PickupKind.gold:
        return 'gold_coin.png';
      case PickupKind.heart:
        return 'heart_pickup.png';
      case PickupKind.magnet:
        return 'magnet_pickup.png';
      case PickupKind.chest:
        return 'chest.png';
    }
  }

  @override
  Future<void> onLoad() async {
    for (final k in PickupKind.values) {
      final img = game.images.fromCache(_assetFor(k));
      _images[k] = img;
      _srcRects[k] = ui.Rect.fromLTWH(0, 0, img.width.toDouble(), img.height.toDouble());
    }
  }

  void spawn(double x, double y, PickupKind kind, {required int value}) {
    final cap = game.lowGraphicsMode ? _litePool : _maxPool;
    if (activeCount >= cap && kind != PickupKind.chest && kind != PickupKind.gold) {
      if (kind == PickupKind.xpSmall ||
          kind == PickupKind.xpMedium ||
          kind == PickupKind.xpLarge) {
        game.grantXp(value.toDouble());
        return;
      }
    }

    _PickupSlot? slot;
    for (int i = 0; i < _slots.length; i++) {
      if (!_slots[i].active) {
        slot = _slots[i];
        break;
      }
    }
    if (slot == null) {
      if (kind == PickupKind.xpSmall ||
          kind == PickupKind.xpMedium ||
          kind == PickupKind.xpLarge) {
        game.grantXp(value.toDouble());
      }
      return;
    }

    slot
      ..active = true
      ..x = x
      ..y = y
      ..kind = kind
      ..value = value
      ..magnetized = false
      ..bobPhase = _rng.nextDouble() * pi * 2;
    activeCount += 1;
  }

  void magnetizeAll() {
    for (int i = 0; i < _slots.length; i++) {
      final s = _slots[i];
      if (s.active && s.kind != PickupKind.chest) {
        s.magnetized = true;
      }
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    final playerPos = game.player.position;
    final px = playerPos.x;
    final py = playerPos.y;
    final pullRadiusSq = game.build.pickupRadius * game.build.pickupRadius;
    final animateBob = !game.lowGraphicsMode;

    int count = 0;
    for (int i = 0; i < _slots.length; i++) {
      final s = _slots[i];
      if (!s.active) continue;

      if (animateBob) {
        s.bobPhase += dt * 4.5;
      }

      final dx = px - s.x;
      final dy = py - s.y;
      final distSq = dx * dx + dy * dy;

      if (s.kind != PickupKind.chest) {
        if (!s.magnetized && distSq <= pullRadiusSq) {
          s.magnetized = true;
        }
        if (s.magnetized) {
          final dist = sqrt(distSq).clamp(1.0, 99999.0);
          const speed = 380.0;
          s.x += (dx / dist) * speed * dt;
          s.y += (dy / dist) * speed * dt;
        }
      }

      final collectDist = s.kind == PickupKind.chest ? 32.0 : 20.0;
      if (distSq <= collectDist * collectDist) {
        s.active = false;
        game.collectPickupData(s.kind, s.value);
        continue;
      }
      count += 1;
    }
    activeCount = count;
  }

  @override
  void render(ui.Canvas canvas) {
    if (activeCount == 0) return;

    final cam = game.camera.viewfinder.position;
    final view = game.camera.viewport.virtualSize;
    final halfW = view.x * 0.56 + 32.0;
    final halfH = view.y * 0.56 + 32.0;
    final minX = cam.x - halfW;
    final maxX = cam.x + halfW;
    final minY = cam.y - halfH;
    final maxY = cam.y + halfH;
    final animateBob = !game.lowGraphicsMode;

    for (final k in PickupKind.values) {
      _batchTransforms[k]!.clear();
      _batchRects[k]!.clear();
    }

    for (int i = 0; i < _slots.length; i++) {
      final s = _slots[i];
      if (!s.active) continue;
      // Viewport Frustum Culling: skip off-screen pickups completely!
      if (s.x < minX || s.x > maxX || s.y < minY || s.y > maxY) continue;

      final isChest = s.kind == PickupKind.chest;
      final drawSize = isChest ? 34.0 : 18.0;
      final bobY = animateBob ? sin(s.bobPhase) * (isChest ? 2.5 : 1.6) : 0.0;
      if (isChest) {
        canvas.drawCircle(
          ui.Offset(s.x, s.y),
          22.0 + bobY,
          _chestGlowPaint,
        );
      }
      final img = _images[s.kind];
      if (img == null) continue;
      final scale = drawSize / img.width;
      final tx = s.x - drawSize * 0.5;
      final ty = s.y - drawSize * 0.5 + bobY;
      _batchTransforms[s.kind]!.add(ui.RSTransform(scale, 0.0, tx, ty));
      _batchRects[s.kind]!.add(_srcRects[s.kind]!);
    }

    for (final k in PickupKind.values) {
      final xforms = _batchTransforms[k]!;
      if (xforms.isEmpty) continue;
      final img = _images[k];
      if (img == null) continue;
      canvas.drawAtlas(img, xforms, _batchRects[k]!, null, null, null, _pixelPaint);
    }
  }
}
