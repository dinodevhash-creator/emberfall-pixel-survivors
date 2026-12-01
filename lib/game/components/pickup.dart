import 'dart:math';
import 'dart:ui';
import 'package:flame/components.dart';
import '../emberfall_game.dart';

enum PickupKind {
  xpSmall,
  xpMedium,
  xpLarge,
  gold,
  heart,
  magnet,
  chest,
}

class PickupComponent extends PositionComponent with HasGameReference<EmberfallGame> {
  static final Random _rng = Random();
  static final Paint _pixelPaint = Paint()..filterQuality = FilterQuality.none;
  static final Paint _chestGlowPaint = Paint()..color = const Color(0x44FFD444);

  final PickupKind kind;
  final int value;
  bool magnetized = false;
  late Sprite _sprite;
  double _bobPhase;

  PickupComponent({
    required Vector2 position,
    required this.kind,
    this.value = 5,
  })  : _bobPhase = _rng.nextDouble() * pi * 2,
        super(
          position: position,
          size: Vector2.all(kind == PickupKind.chest ? 34 : 18),
          anchor: Anchor.center,
          priority: kind == PickupKind.chest ? 30 : 15,
        );

  String get _assetName {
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
    _sprite = Sprite(game.images.fromCache(_assetName));
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (!game.lowGraphicsMode) {
      _bobPhase += dt * 4.5;
    }

    final playerPos = game.player.position;
    final dx = playerPos.x - position.x;
    final dy = playerPos.y - position.y;
    final distSq = dx * dx + dy * dy;

    if (kind != PickupKind.chest) {
      final pullRadius = game.build.pickupRadius;
      if (!magnetized && distSq <= pullRadius * pullRadius) {
        magnetized = true;
      }
      if (magnetized) {
        final dist = sqrt(distSq).clamp(1.0, 99999.0);
        const speed = 380.0;
        position.x += (dx / dist) * speed * dt;
        position.y += (dy / dist) * speed * dt;
      }
    }

    final collectDist = kind == PickupKind.chest ? 32.0 : 20.0;
    if (distSq <= collectDist * collectDist) {
      game.collectPickup(this);
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    final bobY = game.lowGraphicsMode
        ? 0.0
        : sin(_bobPhase) * (kind == PickupKind.chest ? 2.5 : 1.6);
    if (kind == PickupKind.chest) {
      canvas.drawCircle(
        Offset(size.x * 0.5, size.y * 0.5),
        22 + sin(_bobPhase) * 2.5,
        _chestGlowPaint,
      );
    }
    _sprite.render(
      canvas,
      position: Vector2(0, bobY),
      size: size,
      overridePaint: _pixelPaint,
    );
  }
}
