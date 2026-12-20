import 'dart:math';
import 'package:flame/game.dart';
import 'package:material_ui/material_ui.dart';

import '../game/data/arenas_data.dart';
import '../game/data/heroes_data.dart';
import '../game/data/retention_data.dart';
import '../game/emberfall_game.dart';
import '../game/systems/audio_manager.dart';
import '../game/systems/save_manager.dart';
import 'chest_overlay.dart';
import 'hud_overlay.dart';
import 'level_up_overlay.dart';
import 'pause_overlay.dart';
import 'pixel_theme.dart';
import 'result_overlay.dart';

class GameScreen extends StatefulWidget {
  final SaveManager saveManager;
  final HeroDef hero;
  final ArenaDef arena;
  final bool nightmareMode;
  final DailyMutatorDef? dailyMutator;

  const GameScreen({
    super.key,
    required this.saveManager,
    required this.hero,
    required this.arena,
    this.nightmareMode = false,
    this.dailyMutator,
  });

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with WidgetsBindingObserver {
  late EmberfallGame _game;
  int _runInstanceKey = 0;

  // 1-hand floating virtual joystick state via ValueNotifier (ZERO GameScreen.setState on 120-240Hz touch move!)
  int? _activePointerId;
  Offset? _joyOrigin;
  final ValueNotifier<({Offset? origin, Offset knob})> _joyNotifier =
      ValueNotifier((origin: null, knob: Offset.zero));
  static const double _joyRadius = 54.0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _createGame();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _joyNotifier.dispose();
    AudioManager.instance.stopBgm();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.hidden) {
      _clearJoystick();
      _game.pauseForBackground();
    }
  }

  void _createGame() {
    _game = EmberfallGame(
      saveManager: widget.saveManager,
      hero: widget.hero,
      arena: widget.arena,
      nightmareMode: widget.nightmareMode,
      dailyMutator: widget.dailyMutator,
      onExitToMenu: () {
        if (mounted) Navigator.of(context).pop();
      },
    );
  }

  void _restartRun() {
    setState(() {
      _activePointerId = null;
      _joyOrigin = null;
      _joyNotifier.value = (origin: null, knob: Offset.zero);
      _runInstanceKey += 1;
      _createGame();
    });
  }

  bool get _hasBlockingOverlay =>
      _game.overlays.isActive('levelUp') ||
      _game.overlays.isActive('chest') ||
      _game.overlays.isActive('pause') ||
      _game.overlays.isActive('result');

  void _onPointerDown(PointerDownEvent e) {
    if (_hasBlockingOverlay || _activePointerId != null) return;
    // Dynamically respect status bar / notch height so top HUD taps (Pause) never trigger joystick
    final topSafeZone = MediaQuery.of(context).padding.top + 92;
    if (e.localPosition.dy < topSafeZone) return;
    _activePointerId = e.pointer;
    _joyOrigin = e.localPosition;
    _joyNotifier.value = (origin: _joyOrigin, knob: Offset.zero);
  }

  void _onPointerMove(PointerMoveEvent e) {
    if (e.pointer != _activePointerId || _joyOrigin == null) return;
    if (_hasBlockingOverlay) {
      _clearJoystick();
      return;
    }
    final delta = e.localPosition - _joyOrigin!;
    final dist = delta.distance;
    final clamped = dist > _joyRadius ? (delta / dist) * _joyRadius : delta;
    _joyNotifier.value = (origin: _joyOrigin, knob: clamped);
    if (dist > 6) {
      _game.setTouchDirection(clamped / _joyRadius);
    } else {
      _game.setTouchDirection(Offset.zero);
    }
  }

  void _onPointerEnd(PointerEvent e) {
    if (e.pointer != _activePointerId) return;
    _clearJoystick();
  }

  void _clearJoystick() {
    _game.setTouchDirection(Offset.zero);
    _activePointerId = null;
    _joyOrigin = null;
    _joyNotifier.value = (origin: null, knob: Offset.zero);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_hasBlockingOverlay) {
          _clearJoystick();
          _game.togglePause();
        }
      },
      child: Scaffold(
        backgroundColor: widget.arena.bgColor,
        body: Listener(
          behavior: HitTestBehavior.translucent,
          onPointerDown: _onPointerDown,
          onPointerMove: _onPointerMove,
          onPointerUp: _onPointerEnd,
          onPointerCancel: _onPointerEnd,
          child: Stack(
            children: [
              GameWidget<EmberfallGame>(
                key: ValueKey(_runInstanceKey),
                game: _game,
                initialActiveOverlays: const ['hud'],
                overlayBuilderMap: {
                  'hud': (_, game) => HudOverlay(game: game),
                  'levelUp': (_, game) => LevelUpOverlay(game: game),
                  'chest': (_, game) => ChestOverlay(game: game),
                  'pause': (_, game) => PauseOverlay(game: game),
                  'result': (_, game) => ResultOverlay(
                        game: game,
                        onRestart: _restartRun,
                      ),
                },
              ),

              // Isolated RepaintBoundary joystick indicator — ZERO root rebuilds while dragging!
              RepaintBoundary(
                child: IgnorePointer(
                  child: ValueListenableBuilder<({Offset? origin, Offset knob})>(
                    valueListenable: _joyNotifier,
                    builder: (_, joy, _) {
                      if (joy.origin == null || _hasBlockingOverlay) {
                        return const SizedBox.shrink();
                      }
                      return CustomPaint(
                        size: Size.infinite,
                        painter: _JoystickPainter(
                          origin: joy.origin!,
                          knobOffset: joy.knob,
                          radius: _joyRadius,
                        ),
                      );
                    },
                  ),
                ),
              ),

              // First-time control hint positioned cleanly above any active RPG dialogue box
              ValueListenableBuilder<HudSnapshot>(
                valueListenable: _game.hudNotifier,
                builder: (context, hud, _) {
                  if (hud.elapsedSeconds > 4.5 || _joyNotifier.value.origin != null) {
                    return const SizedBox.shrink();
                  }
                  final bottomOffset = hud.activeDialogue != null ? 108.0 : 34.0;
                  return Positioned(
                    left: 0,
                    right: 0,
                    bottom: bottomOffset,
                    child: SafeArea(
                      top: false,
                      child: IgnorePointer(
                        child: Center(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                            decoration: BoxDecoration(
                              color: PixelColors.bgDeep.withValues(alpha: 0.82),
                              border: Border.all(color: PixelColors.borderLight, width: 1.5),
                            ),
                            child: Text(
                              'DRAG ANYWHERE TO MOVE • AUTO-ATTACK',
                              style: pixelText(size: 10, color: PixelColors.textMuted),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _JoystickPainter extends CustomPainter {
  static final Paint _outerFill = Paint()..color = const Color(0x28F67E24);
  static final Paint _outerStroke = Paint()
    ..color = const Color(0xAAFFD444)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.5;
  static final Paint _knobFill = Paint()..color = const Color(0xBBF67E24);
  static final Paint _knobStroke = Paint()
    ..color = PixelColors.gold
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.0;

  final Offset origin;
  final Offset knobOffset;
  final double radius;

  _JoystickPainter({
    required this.origin,
    required this.knobOffset,
    required this.radius,
  });

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawCircle(origin, radius, _outerFill);
    canvas.drawCircle(origin, radius, _outerStroke);

    final knobCenter = origin + knobOffset;
    final knobRadius = max(18.0, radius * 0.36);
    canvas.drawCircle(knobCenter, knobRadius, _knobFill);
    canvas.drawCircle(knobCenter, knobRadius, _knobStroke);
  }

  @override
  bool shouldRepaint(covariant _JoystickPainter old) =>
      old.origin != origin || old.knobOffset != knobOffset;
}
