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

  // 1-hand floating virtual joystick state
  int? _activePointerId;
  Offset? _joyOrigin;
  Offset _joyKnob = Offset.zero;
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
      _joyKnob = Offset.zero;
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
    setState(() {
      _activePointerId = e.pointer;
      _joyOrigin = e.localPosition;
      _joyKnob = Offset.zero;
    });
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
    setState(() {
      _joyKnob = clamped;
    });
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
    if (mounted) {
      setState(() {
        _activePointerId = null;
        _joyOrigin = null;
        _joyKnob = Offset.zero;
      });
    }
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

              // Subtle floating virtual joystick indicator
              if (_joyOrigin != null && !_hasBlockingOverlay)
                IgnorePointer(
                  child: CustomPaint(
                    size: Size.infinite,
                    painter: _JoystickPainter(
                      origin: _joyOrigin!,
                      knobOffset: _joyKnob,
                      radius: _joyRadius,
                    ),
                  ),
                ),

              // First-time control hint positioned cleanly above any active RPG dialogue box
              ValueListenableBuilder<HudSnapshot>(
                valueListenable: _game.hudNotifier,
                builder: (context, hud, _) {
                  if (hud.elapsedSeconds > 4.5 || _joyOrigin != null) {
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
    final outerFill = Paint()..color = const Color(0x28F67E24);
    final outerStroke = Paint()
      ..color = const Color(0xAAFFD444)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;
    canvas.drawCircle(origin, radius, outerFill);
    canvas.drawCircle(origin, radius, outerStroke);

    final knobCenter = origin + knobOffset;
    final knobRadius = max(18.0, radius * 0.36);
    canvas.drawCircle(knobCenter, knobRadius, Paint()..color = const Color(0xBBF67E24));
    canvas.drawCircle(
      knobCenter,
      knobRadius,
      Paint()
        ..color = PixelColors.gold
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );
  }

  @override
  bool shouldRepaint(covariant _JoystickPainter old) =>
      old.origin != origin || old.knobOffset != knobOffset;
}
