import 'dart:math';
import 'package:material_ui/material_ui.dart';

import '../game/data/enemies_data.dart';
import '../game/data/heroes_data.dart';
import '../game/data/story_data.dart';
import '../game/systems/audio_manager.dart';
import '../game/systems/save_manager.dart';
import 'pixel_theme.dart';
import 'story_cutscene_screen.dart';

/// Movie-style ending sequence: Act V Finale Cutscene -> Rolling Cinema End Credits + Post-Credits Stinger!
class EndingCreditsScreen extends StatefulWidget {
  final SaveManager saveManager;
  final bool playFinaleCutsceneFirst;
  final VoidCallback onDone;

  const EndingCreditsScreen({
    super.key,
    required this.saveManager,
    required this.onDone,
    this.playFinaleCutsceneFirst = true,
  });

  @override
  State<EndingCreditsScreen> createState() => _EndingCreditsScreenState();
}

class _EndingCreditsScreenState extends State<EndingCreditsScreen>
    with TickerProviderStateMixin {
  bool _showingCutscene = true;
  bool _completed = false;
  bool _fastForward = false;

  late AnimationController _emberCtrl;
  late ScrollController _scrollCtrl;
  late AnimationController _tickerCtrl;

  @override
  void initState() {
    super.initState();
    _showingCutscene = widget.playFinaleCutsceneFirst;
    _scrollCtrl = ScrollController();
    _emberCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();
    _tickerCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )
      ..addListener(_autoScrollStep)
      ..repeat();

    if (!_showingCutscene) {
      AudioManager.instance.startBgm();
    }
  }

  void _autoScrollStep() {
    if (_showingCutscene || !_scrollCtrl.hasClients || _completed) return;
    final maxScroll = _scrollCtrl.position.maxScrollExtent;
    if (maxScroll <= 0) return;
    final next = _scrollCtrl.offset + (_fastForward ? 2.6 : 0.95);
    if (next < maxScroll) {
      _scrollCtrl.jumpTo(next);
    }
  }

  void _finishOnce() {
    if (_completed) return;
    _completed = true;
    AudioManager.instance.playSfx('click');
    widget.onDone();
  }

  @override
  void dispose() {
    _tickerCtrl.dispose();
    _emberCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final save = widget.saveManager;
    final lang = save.storyLanguage;

    if (_showingCutscene) {
      final actV = actForArena('rift');
      return StoryCutsceneScreen(
        saveManager: save,
        slides: actV.epilogue,
        finalButtonLabel: lang == 'id' ? 'PUTAR CREDIT FILM ★' : 'ROLL END CREDITS ★',
        onFinished: () {
          if (mounted) {
            setState(() => _showingCutscene = false);
            AudioManager.instance.startBgm();
          }
        },
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFF090612),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Cinematic dark-dawn vertical gradient
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFF090612),
                  Color(0xFF170D29),
                  Color(0xFF24121E),
                  Color(0xFF0B0714),
                ],
              ),
            ),
          ),

          // Rising golden & crimson pixel ember particles
          AnimatedBuilder(
            animation: _emberCtrl,
            builder: (_, _) => CustomPaint(
              painter: _EmberStarfieldPainter(_emberCtrl.value),
            ),
          ),

          // Rolling Cinema Credits
          SafeArea(
            child: GestureDetector(
              onTapDown: (_) => setState(() => _fastForward = true),
              onTapUp: (_) => setState(() => _fastForward = false),
              onTapCancel: () => setState(() => _fastForward = false),
              child: SingleChildScrollView(
                controller: _scrollCtrl,
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    const SizedBox(height: 110),
                    // Film Title Card
                    Container(
                      width: 116,
                      height: 116,
                      decoration: BoxDecoration(
                        border: Border.all(color: PixelColors.gold, width: 3),
                        boxShadow: const [
                          BoxShadow(color: Color(0x99F67E24), blurRadius: 28),
                        ],
                      ),
                      child: Image.asset(
                        'assets/images/logo_emblem.png',
                        fit: BoxFit.cover,
                        filterQuality: FilterQuality.none,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'EMBERFALL',
                      textAlign: TextAlign.center,
                      style: pixelText(size: 34, color: PixelColors.gold, letterSpacing: 5),
                    ),
                    Text(
                      'PIXEL SURVIVORS',
                      textAlign: TextAlign.center,
                      style: pixelText(size: 14, color: PixelColors.ember, letterSpacing: 4),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      lang == 'id'
                          ? '— API ABADI VALEN TELAH KEMBALI —'
                          : '— THE ETERNAL EMBER REKINDLED —',
                      textAlign: TextAlign.center,
                      style: pixelText(size: 11, color: PixelColors.cyan),
                    ),

                    const SizedBox(height: 64),

                    // Cast: Heroes
                    _CreditSectionHeader(
                      lang == 'id' ? 'DIBINTANGI OLEH • PARA PEWARIS BARA' : 'STARRING • THE SHARDBEARERS',
                    ),
                    const SizedBox(height: 16),
                    for (final hero in kHeroes) ...[
                      _CastRow(
                        spriteAsset: hero.spriteAsset,
                        name: hero.name.toUpperCase(),
                        role: hero.title,
                        accent: hero.accentColor,
                      ),
                      const SizedBox(height: 12),
                    ],

                    const SizedBox(height: 54),

                    // Cast: Bosses
                    _CreditSectionHeader(
                      lang == 'id' ? 'PASUKAN KEGELAPAN • PARA BOSS' : 'THE DREAD LEGION • BOSSES',
                    ),
                    const SizedBox(height: 16),
                    for (final kind in const [
                      EnemyKind.miniBoss,
                      EnemyKind.finalBoss,
                      EnemyKind.glacialBoss,
                      EnemyKind.ascendedBoss,
                    ]) ...[
                      _CastRow(
                        spriteAsset: kEnemies[kind]!.spriteAsset,
                        name: kEnemies[kind]!.name.toUpperCase(),
                        role: kind == EnemyKind.ascendedBoss
                            ? (lang == 'id' ? 'Dewa Kehampaan • Act V' : 'Ascended Void Lord • Act V')
                            : (kind == EnemyKind.glacialBoss
                                ? (lang == 'id' ? 'Penguasa Es • Act IV' : 'Frost Warden • Act IV')
                                : (kind == EnemyKind.finalBoss
                                    ? (lang == 'id' ? 'Penguasa Citadel • Act I–III' : 'Lord of Citadel • Act I–III')
                                    : (lang == 'id' ? 'Jenderal Makam' : 'Elite Crypt Warden'))),
                        accent: kind == EnemyKind.glacialBoss
                            ? PixelColors.cyan
                            : (kind == EnemyKind.ascendedBoss ? PixelColors.violet : PixelColors.crimson),
                      ),
                      const SizedBox(height: 12),
                    ],

                    const SizedBox(height: 54),

                    // Player Journey Summary (Just like RPG movie endings!)
                    _CreditSectionHeader(
                      lang == 'id' ? 'JEJAK PERJALANANMU' : 'YOUR LEGEND IN VALEN',
                    ),
                    const SizedBox(height: 14),
                    PixelPanel(
                      borderColor: PixelColors.gold,
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          _CreditStat(
                            lang == 'id' ? 'GELAR PENYINTAS' : 'SURVIVOR TITLE',
                            save.currentPlayerTitle(lang).toUpperCase(),
                            PixelColors.gold,
                          ),
                          _CreditStat(
                            lang == 'id' ? 'BABAK TAMAT' : 'ACTS CLEARED',
                            '${save.completedActs.length} / 5',
                            PixelColors.cyan,
                          ),
                          _CreditStat(
                            lang == 'id' ? 'BABAK NIGHTMARE' : 'NIGHTMARE CLEARED',
                            '${save.nightmareCompletedActs.length} / 5',
                            PixelColors.violet,
                          ),
                          _CreditStat(
                            lang == 'id' ? 'TOTAL MONSTER' : 'MONSTERS SLAIN',
                            '${save.totalKills}',
                            PixelColors.ember,
                          ),
                          _CreditStat(
                            lang == 'id' ? 'REKOR BERTAHAN' : 'BEST SURVIVAL',
                            formatTime(save.bestSurvivalSeconds.toDouble()),
                            PixelColors.emerald,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 54),

                    // Studio Credits
                    _CreditSectionHeader(lang == 'id' ? 'KREDIT PRODUKSI' : 'PRODUCTION CREDITS'),
                    const SizedBox(height: 14),
                    _CreditLine(lang == 'id' ? 'ARAHAN & DESAIN GAME' : 'GAME DIRECTION & DESIGN', 'EMBERFALL STUDIO'),
                    _CreditLine(lang == 'id' ? 'SENI PIXEL 16-BIT' : '16-BIT PIXEL ART & VFX', 'EMBERFALL PIXEL FORGE'),
                    _CreditLine(lang == 'id' ? 'MUSIK CHIPTUNE 8-BIT' : '8-BIT CHIPTUNE OST & SFX', 'RETRO SYNTH ENGINE'),
                    _CreditLine(lang == 'id' ? 'CERITA & DUNIA VALEN' : 'STORY & WORLD OF VALEN', 'THE SHATTERED EMBER'),
                    _CreditLine(lang == 'id' ? 'MESIN GAME' : 'POWERED BY', 'FLUTTER & FLAME ENGINE'),

                    const SizedBox(height: 68),

                    // Post-Credits Stinger Scene (Classic Cinema Surprise!)
                    PixelPanel(
                      color: const Color(0xFF190C24),
                      borderColor: PixelColors.violet,
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                            color: PixelColors.violet,
                            child: Text(
                              lang == 'id' ? 'ADEGAN PASCA-KREDIT' : 'POST-CREDITS SCENE',
                              style: pixelText(size: 10, color: PixelColors.bgDeep),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            lang == 'id'
                                ? 'Jauh di celah sunyi Abyssal Rift, sebutir bara ungu kembali berdenyut pelan... Gema kegelapan tidak pernah benar-benar mati.'
                                : 'Deep within the silent Abyssal Rift, a lone violet ember pulses once more... Echoes of the dark never truly sleep.',
                            textAlign: TextAlign.center,
                            style: pixelText(
                              size: 11,
                              color: PixelColors.textPrimary,
                              weight: FontWeight.w600,
                            ).copyWith(height: 1.5),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            lang == 'id'
                                ? 'NIGHTMARE MODE & ENDLESS LEGEND MENANTIMU...'
                                : 'NIGHTMARE MODE & ENDLESS LEGEND AWAIT...',
                            textAlign: TextAlign.center,
                            style: pixelText(size: 10, color: PixelColors.gold),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 60),
                    Text(
                      lang == 'id' ? 'TERIMA KASIH TELAH BERMAIN' : 'THANK YOU FOR PLAYING',
                      textAlign: TextAlign.center,
                      style: pixelText(size: 18, color: PixelColors.gold, letterSpacing: 2.5),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '— FIN —',
                      style: pixelText(size: 14, color: PixelColors.ember, letterSpacing: 4),
                    ),
                    const SizedBox(height: 28),
                    PixelButton(
                      label: lang == 'id' ? 'KEMBALI KE SANCTUARY' : 'RETURN TO SANCTUARY',
                      icon: Icons.home,
                      color: PixelColors.ember,
                      borderColor: PixelColors.gold,
                      onPressed: _finishOnce,
                    ),
                    const SizedBox(height: 60),
                  ],
                ),
              ),
            ),
          ),

          // Top Skip & Hold-for-2x hint
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                      color: PixelColors.bgDeep.withValues(alpha: 0.78),
                      child: Text(
                        _fastForward
                            ? '2X SPEED >>'
                            : (lang == 'id' ? 'TAHAN LAYAR: 2X' : 'HOLD SCREEN: 2X'),
                        style: pixelText(size: 9, color: PixelColors.textMuted),
                      ),
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: _finishOnce,
                      child: PixelPanel(
                        color: PixelColors.panelDark.withValues(alpha: 0.9),
                        borderColor: PixelColors.gold,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        child: Text(
                          lang == 'id' ? 'LEWATI >>' : 'SKIP >>',
                          style: pixelText(size: 10, color: PixelColors.gold),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CreditSectionHeader extends StatelessWidget {
  final String text;
  const _CreditSectionHeader(this.text);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          text,
          textAlign: TextAlign.center,
          style: pixelText(size: 12, color: PixelColors.gold, letterSpacing: 2.0),
        ),
        const SizedBox(height: 6),
        Container(width: 120, height: 2, color: PixelColors.ember),
      ],
    );
  }
}

class _CastRow extends StatelessWidget {
  final String spriteAsset;
  final String name;
  final String role;
  final Color accent;

  const _CastRow({
    required this.spriteAsset,
    required this.name,
    required this.role,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return PixelPanel(
      color: PixelColors.panelDark.withValues(alpha: 0.85),
      borderColor: accent,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: PixelColors.bgDeep,
              border: Border.all(color: accent, width: 1.8),
            ),
            child: Center(
              child: PixelSpriteIcon(
                assetName: spriteAsset,
                size: 38,
                isFourFrameStrip: true,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: pixelText(size: 13, color: accent)),
                const SizedBox(height: 3),
                Text(
                  role,
                  style: pixelText(size: 10, color: PixelColors.textMuted, weight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CreditStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _CreditStat(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: pixelText(size: 10, color: PixelColors.textMuted)),
          Text(value, style: pixelText(size: 12, color: color)),
        ],
      ),
    );
  }
}

class _CreditLine extends StatelessWidget {
  final String role;
  final String name;

  const _CreditLine(this.role, this.name);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Column(
        children: [
          Text(role, style: pixelText(size: 10, color: PixelColors.textMuted)),
          const SizedBox(height: 3),
          Text(name, style: pixelText(size: 13, color: PixelColors.textPrimary)),
        ],
      ),
    );
  }
}

class _EmberStarfieldPainter extends CustomPainter {
  final double t;
  _EmberStarfieldPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final rng = Random(77);
    final paint = Paint();
    for (int i = 0; i < 42; i++) {
      final baseX = rng.nextDouble() * size.width;
      final baseY = rng.nextDouble() * size.height;
      final speed = 0.5 + rng.nextDouble() * 1.4;
      final y = (baseY - t * size.height * speed) % size.height;
      final x = baseX + sin(t * pi * 2 + i) * 12;
      final sz = (i % 3 == 0) ? 4.0 : 2.5;
      paint.color = (i % 4 == 0
              ? PixelColors.gold
              : (i % 3 == 0 ? PixelColors.ember : PixelColors.violet))
          .withValues(alpha: 0.35 + 0.35 * sin(t * pi * 4 + i).abs());
      canvas.drawRect(Rect.fromLTWH(x, y, sz, sz), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _EmberStarfieldPainter old) => old.t != t;
}
