import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../game/data/story_data.dart';
import '../game/systems/audio_manager.dart';
import '../game/systems/save_manager.dart';
import 'pixel_theme.dart';

class StoryCutsceneScreen extends StatefulWidget {
  final SaveManager saveManager;
  final List<StorySlide> slides;
  final String finalButtonLabel;
  final VoidCallback onFinished;

  const StoryCutsceneScreen({
    super.key,
    required this.saveManager,
    required this.slides,
    required this.onFinished,
    this.finalButtonLabel = 'CONTINUE',
  });

  @override
  State<StoryCutsceneScreen> createState() => _StoryCutsceneScreenState();
}

class _StoryCutsceneScreenState extends State<StoryCutsceneScreen> {
  int _index = 0;
  int _visibleChars = 0;
  bool _completed = false;
  Timer? _typeTimer;

  StorySlide get _currentSlide => widget.slides[_index];
  String get _fullText => _currentSlide.body.of(widget.saveManager.storyLanguage);
  bool get _isTypingDone => _visibleChars >= _fullText.length;

  @override
  void initState() {
    super.initState();
    _startTyping();
  }

  @override
  void dispose() {
    _typeTimer?.cancel();
    super.dispose();
  }

  void _startTyping() {
    _typeTimer?.cancel();
    _visibleChars = 0;
    _typeTimer = Timer.periodic(const Duration(milliseconds: 18), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_visibleChars < _fullText.length) {
        setState(() {
          _visibleChars = (_visibleChars + 2).clamp(0, _fullText.length);
        });
      } else {
        timer.cancel();
      }
    });
  }

  void _finishOnce() {
    if (_completed) return;
    _completed = true;
    _typeTimer?.cancel();
    widget.onFinished();
  }

  void _advance() {
    if (_completed) return;
    AudioManager.instance.playSfx('click', volume: 0.30);
    if (!_isTypingDone) {
      _typeTimer?.cancel();
      setState(() => _visibleChars = _fullText.length);
      return;
    }
    if (_index < widget.slides.length - 1) {
      setState(() => _index += 1);
      _startTyping();
    } else {
      _finishOnce();
    }
  }

  void _skip() {
    if (_completed) return;
    AudioManager.instance.playSfx('click', volume: 0.30);
    _finishOnce();
  }

  @override
  Widget build(BuildContext context) {
    final slide = _currentSlide;
    final lang = widget.saveManager.storyLanguage;
    final isLast = _index == widget.slides.length - 1;
    final shownText = _fullText.substring(0, _visibleChars.clamp(0, _fullText.length));

    return Scaffold(
      backgroundColor: PixelColors.bgDeep,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _advance,
        child: Stack(
          children: [
            if (slide.showBackdrop)
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: 360,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(
                      'assets/images/menu_backdrop.png',
                      fit: BoxFit.cover,
                      filterQuality: FilterQuality.none,
                    ),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Colors.transparent, PixelColors.bgDeep],
                          stops: [0.36, 1.0],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 22),
                child: Column(
                  children: [
                    // Top bar: Language toggle + Skip
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () {
                            final next = lang == 'id' ? 'en' : 'id';
                            widget.saveManager.setStoryLanguage(next);
                            _typeTimer?.cancel();
                            setState(() {
                              _visibleChars = _currentSlide.body.of(next).length;
                            });
                          },
                          child: PixelPanel(
                            color: PixelColors.panelDark.withValues(alpha: 0.92),
                            borderColor: PixelColors.cyan,
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            child: Text(
                              lang == 'id' ? 'BAHASA: ID' : 'LANG: EN',
                              style: pixelText(size: 10, color: PixelColors.cyan),
                            ),
                          ),
                        ),
                        const Spacer(),
                        GestureDetector(
                          onTap: _skip,
                          child: PixelPanel(
                            color: PixelColors.panelDark.withValues(alpha: 0.92),
                            borderColor: PixelColors.borderLight,
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            child: Text(
                              lang == 'id' ? 'LEWATI >>' : 'SKIP >>',
                              style: pixelText(size: 10, color: PixelColors.textMuted),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const Spacer(),

                    // Center Portrait Frame
                    if (slide.portraitAsset != null)
                      Container(
                        width: 124,
                        height: 124,
                        decoration: BoxDecoration(
                          color: PixelColors.panelDark,
                          border: Border.all(color: slide.accentColor, width: 3),
                          boxShadow: [
                            BoxShadow(
                              color: slide.accentColor.withValues(alpha: 0.35),
                              blurRadius: 22,
                            ),
                          ],
                        ),
                        child: Center(
                          child: PixelSpriteIcon(
                            assetName: slide.portraitAsset!,
                            size: slide.isFourFrameStrip ? 96 : 114,
                            isFourFrameStrip: slide.isFourFrameStrip,
                          ),
                        ),
                      ),
                    const SizedBox(height: 18),

                    // Speaker Header
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      color: slide.accentColor,
                      child: Text(
                        slide.speakerTitle.of(lang),
                        style: pixelText(size: 11, color: PixelColors.bgDeep),
                      ),
                    ),
                    const SizedBox(height: 10),

                    // RPG Dialogue Panel
                    PixelPanel(
                      color: PixelColors.panelDark.withValues(alpha: 0.96),
                      borderColor: slide.accentColor,
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            slide.speaker,
                            style: pixelText(size: 15, color: slide.accentColor),
                          ),
                          const SizedBox(height: 10),
                          SizedBox(
                            height: 126,
                            child: SingleChildScrollView(
                              child: Text(
                                shownText,
                                style: pixelText(
                                  size: 13,
                                  color: PixelColors.textPrimary,
                                  weight: FontWeight.w600,
                                  letterSpacing: 0.4,
                                ).copyWith(height: 1.5),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(widget.slides.length, (i) {
                              final active = i == _index;
                              return Container(
                                width: active ? 22 : 8,
                                height: 6,
                                margin: const EdgeInsets.symmetric(horizontal: 3),
                                color: active ? slide.accentColor : PixelColors.borderLight,
                              );
                            }),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 18),
                    PixelButton(
                      label: !_isTypingDone
                          ? (lang == 'id' ? 'TAMPILKAN SEMUA' : 'REVEAL TEXT')
                          : (isLast
                              ? widget.finalButtonLabel
                              : (lang == 'id' ? 'LANJUT' : 'NEXT')),
                      icon: isLast ? Icons.local_fire_department : Icons.arrow_forward,
                      color: isLast ? PixelColors.ember : PixelColors.panelMid,
                      borderColor: slide.accentColor,
                      onPressed: _advance,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
