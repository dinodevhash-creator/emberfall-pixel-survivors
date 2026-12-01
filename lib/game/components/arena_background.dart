import 'dart:ui';
import 'package:flame/components.dart';
import '../data/arenas_data.dart';
import '../emberfall_game.dart';

/// Infinite deterministic tiling pixel-art arena background centered on the camera.
class ArenaBackground extends Component with HasGameReference<EmberfallGame> {
  final ArenaDef arena;
  late Sprite _baseTile;
  late Sprite _altTile;
  static const double tileSize = 64.0;
  final Paint _pixelPaint = Paint()..filterQuality = FilterQuality.none;
  final Paint _glowPaint = Paint();

  ArenaBackground({required this.arena}) : super(priority: -100);

  @override
  Future<void> onLoad() async {
    _baseTile = Sprite(game.images.fromCache(arena.tileAsset));
    _altTile = Sprite(game.images.fromCache(arena.altTileAsset));
  }

  @override
  void render(Canvas canvas) {
    final camPos = game.camera.viewfinder.position;
    final viewSize = game.camera.viewport.virtualSize;
    final halfW = viewSize.x * 0.65 + tileSize;
    final halfH = viewSize.y * 0.65 + tileSize;

    final minTx = ((camPos.x - halfW) / tileSize).floor();
    final maxTx = ((camPos.x + halfW) / tileSize).ceil();
    final minTy = ((camPos.y - halfH) / tileSize).floor();
    final maxTy = ((camPos.y + halfH) / tileSize).ceil();

    final sizeVec = Vector2.all(tileSize);
    for (int ty = minTy; ty <= maxTy; ty++) {
      for (int tx = minTx; tx <= maxTx; tx++) {
        // Deterministic fast integer hash for tile variation
        final h = ((tx * 73856093) ^ (ty * 19349663)) & 0x7fffffff;
        final isAlt = (h % 5) == 0;
        final sprite = isAlt ? _altTile : _baseTile;
        final pos = Vector2(tx * tileSize, ty * tileSize);
        sprite.render(canvas, position: pos, size: sizeVec, overridePaint: _pixelPaint);

        // Occasional subtle ambient rune/ember glow on special tiles
        if ((h % 19) == 0) {
          _glowPaint.color = arena.accentColor.withValues(alpha: 0.09);
          canvas.drawCircle(
            Offset(pos.x + tileSize * 0.5, pos.y + tileSize * 0.5),
            22,
            _glowPaint,
          );
        }
      }
    }
  }
}
