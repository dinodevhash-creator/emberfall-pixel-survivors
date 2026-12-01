import 'dart:ui' as ui;
import 'package:flame/components.dart';
import '../data/arenas_data.dart';
import '../emberfall_game.dart';

/// Ultra-fast infinite deterministic pixel-art arena floor rendered in ONLY 2 batched
/// GPU `Canvas.drawAtlas` calls (down from ~120 individual sprite draws per frame!).
class ArenaBackground extends Component with HasGameReference<EmberfallGame> {
  final ArenaDef arena;
  late ui.Image _baseImage;
  late ui.Image _altImage;
  late ui.Rect _srcRect;

  static const double tileSize = 64.0;
  static final ui.Paint _pixelPaint = ui.Paint()..filterQuality = ui.FilterQuality.none;

  // Reusable batch buffers — zero per-frame allocations!
  final List<ui.RSTransform> _baseTransforms = [];
  final List<ui.Rect> _baseRects = [];
  final List<ui.RSTransform> _altTransforms = [];
  final List<ui.Rect> _altRects = [];

  int _lastMinTx = 1 << 30;
  int _lastMaxTx = 1 << 30;
  int _lastMinTy = 1 << 30;
  int _lastMaxTy = 1 << 30;

  ArenaBackground({required this.arena}) : super(priority: -100);

  @override
  Future<void> onLoad() async {
    _baseImage = game.images.fromCache(arena.tileAsset);
    _altImage = game.images.fromCache(arena.altTileAsset);
    _srcRect = ui.Rect.fromLTWH(
      0,
      0,
      _baseImage.width.toDouble(),
      _baseImage.height.toDouble(),
    );
  }

  void _rebuildTileBatches(int minTx, int maxTx, int minTy, int maxTy) {
    _baseTransforms.clear();
    _baseRects.clear();
    _altTransforms.clear();
    _altRects.clear();

    final scale = tileSize / _baseImage.width;
    for (int ty = minTy; ty <= maxTy; ty++) {
      final py = ty * tileSize;
      for (int tx = minTx; tx <= maxTx; tx++) {
        final h = ((tx * 73856093) ^ (ty * 19349663)) & 0x7fffffff;
        final xform = ui.RSTransform(scale, 0.0, tx * tileSize, py);
        if ((h % 5) == 0) {
          _altTransforms.add(xform);
          _altRects.add(_srcRect);
        } else {
          _baseTransforms.add(xform);
          _baseRects.add(_srcRect);
        }
      }
    }
    _lastMinTx = minTx;
    _lastMaxTx = maxTx;
    _lastMinTy = minTy;
    _lastMaxTy = maxTy;
  }

  @override
  void render(ui.Canvas canvas) {
    final camPos = game.camera.viewfinder.position;
    final viewSize = game.camera.viewport.virtualSize;
    final halfW = viewSize.x * 0.56 + tileSize;
    final halfH = viewSize.y * 0.56 + tileSize;

    final minTx = ((camPos.x - halfW) / tileSize).floor();
    final maxTx = ((camPos.x + halfW) / tileSize).ceil();
    final minTy = ((camPos.y - halfH) / tileSize).floor();
    final maxTy = ((camPos.y + halfH) / tileSize).ceil();

    // Only rebuild batch transforms when camera crosses a 64px tile boundary!
    if (minTx != _lastMinTx ||
        maxTx != _lastMaxTx ||
        minTy != _lastMinTy ||
        maxTy != _lastMaxTy) {
      _rebuildTileBatches(minTx, maxTx, minTy, maxTy);
    }

    if (_baseTransforms.isNotEmpty) {
      canvas.drawAtlas(_baseImage, _baseTransforms, _baseRects, null, null, null, _pixelPaint);
    }
    if (_altTransforms.isNotEmpty) {
      canvas.drawAtlas(_altImage, _altTransforms, _altRects, null, null, null, _pixelPaint);
    }
  }
}
