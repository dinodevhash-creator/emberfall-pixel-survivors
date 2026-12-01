import 'package:material_ui/material_ui.dart';
import '../game/data/enemies_data.dart';
import '../game/data/heroes_data.dart';
import '../game/data/story_data.dart';
import '../game/systems/audio_manager.dart';
import '../game/systems/save_manager.dart';
import 'pixel_theme.dart';
import 'story_cutscene_screen.dart';

class ChronicleScreen extends StatefulWidget {
  final SaveManager saveManager;

  const ChronicleScreen({super.key, required this.saveManager});

  @override
  State<ChronicleScreen> createState() => _ChronicleScreenState();
}

class _ChronicleScreenState extends State<ChronicleScreen> {
  int _tab = 0; // 0 = Acts, 1 = Heroes, 2 = Bestiary

  void _openCutscene(List<StorySlide> slides, String cta) {
    AudioManager.instance.playSfx('click');
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (ctx) => StoryCutsceneScreen(
          saveManager: widget.saveManager,
          slides: slides,
          finalButtonLabel: cta,
          onFinished: () => Navigator.of(ctx).pop(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.saveManager,
      builder: (context, _) {
        final save = widget.saveManager;
        final lang = save.storyLanguage;

        return Scaffold(
          backgroundColor: PixelColors.bgDeep,
          body: SafeArea(
            child: Column(
              children: [
                // Top Bar
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () {
                          AudioManager.instance.playSfx('click');
                          Navigator.of(context).pop();
                        },
                        child: const PixelPanel(
                          padding: EdgeInsets.all(8),
                          child: Icon(Icons.arrow_back, color: PixelColors.textPrimary, size: 20),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          lang == 'id' ? 'KRONIK VALEN' : 'VALEN CHRONICLE',
                          style: pixelText(size: 18, color: PixelColors.gold, letterSpacing: 1.6),
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          AudioManager.instance.playSfx('click');
                          save.setStoryLanguage(lang == 'id' ? 'en' : 'id');
                        },
                        child: PixelPanel(
                          color: PixelColors.panelMid,
                          borderColor: PixelColors.cyan,
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          child: Text(
                            lang.toUpperCase(),
                            style: pixelText(size: 12, color: PixelColors.cyan),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // 3-Tab Switcher
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                  child: Row(
                    children: [
                      _TabChip(
                        label: lang == 'id' ? 'CERITA' : 'ACTS',
                        active: _tab == 0,
                        onTap: () => setState(() => _tab = 0),
                      ),
                      const SizedBox(width: 6),
                      _TabChip(
                        label: 'HEROES',
                        active: _tab == 1,
                        onTap: () => setState(() => _tab = 1),
                      ),
                      const SizedBox(width: 6),
                      _TabChip(
                        label: 'BESTIARY (${save.discoveredEnemies.length}/${kEnemies.length})',
                        active: _tab == 2,
                        onTap: () => setState(() => _tab = 2),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),

                Expanded(
                  child: _tab == 0
                      ? _buildActsTab(save, lang)
                      : (_tab == 1 ? _buildHeroesTab(save, lang) : _buildBestiaryTab(save, lang)),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildActsTab(SaveManager save, String lang) {
    final doneCount = save.completedActs.length;
    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 4, 14, 24),
      children: [
        PixelPanel(
          borderColor: PixelColors.gold,
          child: Row(
            children: [
              const PixelSpriteIcon(assetName: 'logo_emblem.png', size: 52),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      lang == 'id' ? 'PROLOG • THE SHATTERED EMBER' : 'PROLOGUE • THE SHATTERED EMBER',
                      style: pixelText(size: 12, color: PixelColors.gold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      lang == 'id'
                          ? 'Progres Campaign: $doneCount / 3 Babak Selesai'
                          : 'Campaign Progress: $doneCount / 3 Acts Cleared',
                      style: pixelText(size: 10, color: PixelColors.cyan, weight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
              SizedBox(
                width: 86,
                child: PixelButton(
                  label: lang == 'id' ? 'TONTON' : 'WATCH',
                  height: 36,
                  fontSize: 10,
                  color: PixelColors.panelMid,
                  borderColor: PixelColors.gold,
                  onPressed: () => _openCutscene(
                    kPrologueSlides,
                    lang == 'id' ? 'TUTUP' : 'CLOSE',
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        for (final act in kStoryActs) ...[
          Builder(
            builder: (_) {
              final cleared = save.completedActs.contains(act.arenaId);
              final unlocked = save.unlockedArenas.contains(act.arenaId);
              return PixelPanel(
                borderColor: cleared ? PixelColors.gold : act.accentColor,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          color: cleared ? PixelColors.gold : act.accentColor,
                          child: Text(
                            cleared ? '${act.actNumber} ★' : act.actNumber,
                            style: pixelText(size: 10, color: PixelColors.bgDeep),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            act.title.of(lang).toUpperCase(),
                            style: pixelText(size: 13, color: PixelColors.textPrimary),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      act.summary.of(lang),
                      style: pixelText(
                        size: 11,
                        color: PixelColors.textMuted,
                        weight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: PixelButton(
                            label: lang == 'id' ? 'BRIEFING' : 'BRIEFING',
                            height: 36,
                            fontSize: 10,
                            color: PixelColors.panelMid,
                            borderColor: unlocked ? act.accentColor : PixelColors.borderLight,
                            onPressed: unlocked
                                ? () => _openCutscene(
                                      act.briefing,
                                      lang == 'id' ? 'TUTUP' : 'CLOSE',
                                    )
                                : null,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: PixelButton(
                            label: cleared
                                ? (lang == 'id' ? 'EPILOG ★' : 'EPILOGUE ★')
                                : (lang == 'id' ? 'TERKUNCI' : 'LOCKED'),
                            height: 36,
                            fontSize: 10,
                            color: cleared ? PixelColors.goldDark : PixelColors.panelMid,
                            borderColor: cleared ? PixelColors.gold : PixelColors.borderLight,
                            onPressed: cleared
                                ? () => _openCutscene(
                                      act.epilogue,
                                      lang == 'id' ? 'TUTUP' : 'CLOSE',
                                    )
                                : null,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }

  Widget _buildHeroesTab(SaveManager save, String lang) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 4, 14, 24),
      children: [
        for (final hero in kHeroes) ...[
          Builder(
            builder: (_) {
              final lore = kHeroLore[hero.id]!;
              final unlocked = save.unlockedHeroes.contains(hero.id);
              return PixelPanel(
                borderColor: hero.accentColor,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 54,
                          height: 54,
                          decoration: BoxDecoration(
                            color: PixelColors.bgDeep,
                            border: Border.all(color: hero.accentColor, width: 2),
                          ),
                          child: Center(
                            child: PixelSpriteIcon(
                              assetName: hero.spriteAsset,
                              size: 42,
                              isFourFrameStrip: true,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${hero.name.toUpperCase()} — ${hero.title}',
                                style: pixelText(size: 13, color: hero.accentColor),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                lore.origin.of(lang),
                                style: pixelText(size: 10, color: PixelColors.gold),
                              ),
                            ],
                          ),
                        ),
                        if (!unlocked)
                          const Icon(Icons.lock, color: PixelColors.textMuted, size: 18),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      lore.story.of(lang),
                      style: pixelText(
                        size: 11,
                        color: PixelColors.textPrimary,
                        weight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      lore.quote.of(lang),
                      style: pixelText(
                        size: 10,
                        color: PixelColors.cyan,
                        weight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }

  Widget _buildBestiaryTab(SaveManager save, String lang) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 4, 14, 24),
      children: [
        for (final def in kEnemies.values) ...[
          Builder(
            builder: (_) {
              final discovered = save.discoveredEnemies.contains(def.kind.name);
              final lore = kBestiaryLore[def.kind]!;
              return PixelPanel(
                borderColor: discovered
                    ? (def.isBoss
                        ? PixelColors.crimson
                        : (def.isMiniBoss ? PixelColors.gold : PixelColors.borderLight))
                    : PixelColors.panelMid,
                child: Row(
                  children: [
                    Container(
                      width: 54,
                      height: 54,
                      decoration: BoxDecoration(
                        color: PixelColors.bgDeep,
                        border: Border.all(
                          color: discovered ? PixelColors.ember : PixelColors.borderLight,
                          width: 2,
                        ),
                      ),
                      child: Center(
                        child: discovered
                            ? PixelSpriteIcon(
                                assetName: def.spriteAsset,
                                size: 42,
                                isFourFrameStrip: true,
                              )
                            : const Icon(Icons.help_outline, color: PixelColors.textMuted, size: 28),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            discovered ? def.name.toUpperCase() : '???',
                            style: pixelText(
                              size: 13,
                              color: discovered
                                  ? (def.isBoss ? PixelColors.crimson : PixelColors.gold)
                                  : PixelColors.textMuted,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            discovered
                                ? lore.of(lang)
                                : (lang == 'id'
                                    ? 'Kalahkan monster ini di pertempuran untuk membuka catatannya.'
                                    : 'Defeat this foe in battle to unlock its chronicle entry.'),
                            style: pixelText(
                              size: 10,
                              color: PixelColors.textMuted,
                              weight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class _TabChip extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _TabChip({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: active ? PixelColors.gold : PixelColors.panelDark,
            border: Border.all(
              color: active ? PixelColors.gold : PixelColors.borderLight,
              width: 2,
            ),
          ),
          child: Center(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: pixelText(
                size: 10,
                color: active ? PixelColors.bgDeep : PixelColors.textMuted,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
