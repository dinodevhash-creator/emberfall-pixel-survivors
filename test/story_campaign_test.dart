import 'package:flame/components.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:emberfall_survivors/game/components/enemy.dart';
import 'package:emberfall_survivors/game/data/arenas_data.dart';
import 'package:emberfall_survivors/game/data/enemies_data.dart';
import 'package:emberfall_survivors/game/data/heroes_data.dart';
import 'package:emberfall_survivors/game/data/story_data.dart';
import 'package:emberfall_survivors/game/data/weapons_data.dart';
import 'package:emberfall_survivors/game/emberfall_game.dart';
import 'package:emberfall_survivors/game/systems/audio_manager.dart';
import 'package:emberfall_survivors/game/systems/save_manager.dart';
import 'package:emberfall_survivors/game/systems/upgrade_logic.dart';
import 'package:emberfall_survivors/main.dart';
import 'package:emberfall_survivors/ui/chronicle_screen.dart';
import 'package:emberfall_survivors/ui/game_screen.dart';
import 'package:emberfall_survivors/ui/story_cutscene_screen.dart';

void main() {
  setUp(() {
    AudioManager.instance.bgmEnabled = false;
    AudioManager.instance.sfxEnabled = false;
  });

  Future<({EmberfallGame game, SaveManager save})> mountStoryGame(
    WidgetTester tester, {
    String arenaId = 'crypt',
    String lang = 'id',
  }) async {
    SharedPreferences.setMockInitialValues({'storyLanguage': lang});
    final save = SaveManager();
    await save.init();

    await tester.pumpWidget(
      MaterialApp(
        home: GameScreen(
          saveManager: save,
          hero: heroById('kael'),
          arena: arenaById(arenaId),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));

    final gameWidget = tester.widget<StatefulWidget>(
      find.byWidgetPredicate((w) => w.runtimeType.toString().startsWith('GameWidget')),
    );
    final game = (gameWidget as dynamic).game as EmberfallGame;

    await tester.runAsync(() async {
      for (int i = 0; i < 40; i++) {
        if (game.isLoaded) break;
        await Future<void>.delayed(const Duration(milliseconds: 25));
      }
    });
    for (int i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 30));
    }
    return (game: game, save: save);
  }

  test('Story data covers all 5 Acts, all 3 Heroes, and all 10 Bestiary enemies in ID & EN', () {
    expect(kPrologueSlides.length, 3);
    expect(kStoryActs.length, 5);
    expect(kHeroLore.keys, containsAll(['kael', 'lyra', 'vex']));
    expect(EnemyKind.values.length, 10);
    for (final kind in EnemyKind.values) {
      final lore = kBestiaryLore[kind]!;
      expect(lore.of('id'), isNotEmpty);
      expect(lore.of('en'), isNotEmpty);
    }
    for (final act in kStoryActs) {
      expect(act.briefing, isNotEmpty);
      expect(act.epilogue, isNotEmpty);
    }
  });

  test('SaveManager persists story language, completed acts, and discovered bestiary entries', () async {
    SharedPreferences.setMockInitialValues({});
    final save = SaveManager();
    await save.init();

    expect(save.storyLanguage, 'id');
    expect(save.prologueSeen, isFalse);

    await save.setStoryLanguage('en');
    await save.markPrologueSeen();
    await save.markBriefingSeen('crypt');
    await save.markActCompleted('crypt');
    await save.recordDiscoveredEnemies(['slime', 'finalBoss']);

    final reloaded = SaveManager();
    await reloaded.init();
    expect(reloaded.storyLanguage, 'en');
    expect(reloaded.prologueSeen, isTrue);
    expect(reloaded.seenBriefings.contains('crypt'), isTrue);
    expect(reloaded.completedActs.contains('crypt'), isTrue);
    expect(reloaded.discoveredEnemies, containsAll(['slime', 'finalBoss']));
  });

  testWidgets('Prologue cutscene renders, toggles ID/EN, and guards rapid double-taps', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final save = SaveManager();
    await save.init();

    int finishCalls = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: StoryCutsceneScreen(
          saveManager: save,
          slides: kPrologueSlides,
          onFinished: () => finishCalls += 1,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('CHRONICLE OF VALEN'), findsOneWidget);
    expect(find.text('BAHASA: ID'), findsOneWidget);

    await tester.tap(find.text('BAHASA: ID'));
    await tester.pump();
    expect(save.storyLanguage, 'en');
    expect(find.text('LANG: EN'), findsOneWidget);

    // Rapid triple-tap on SKIP must fire onFinished EXACTLY once!
    await tester.tap(find.text('SKIP >>'));
    await tester.tap(find.text('SKIP >>'));
    await tester.tap(find.text('SKIP >>'));
    await tester.pump();
    expect(finishCalls, 1);
  });

  testWidgets('Chronicle Codex displays Acts, Heroes, and unlocked Bestiary entries', (tester) async {
    SharedPreferences.setMockInitialValues({
      'storyLanguage': 'id',
      'completedActs': ['crypt'],
      'discoveredEnemies': ['slime', 'finalBoss'],
    });
    final save = SaveManager();
    await save.init();

    await tester.pumpWidget(MaterialApp(home: ChronicleScreen(saveManager: save)));
    await tester.pumpAndSettle();

    expect(find.text('KRONIK VALEN'), findsOneWidget);
    expect(find.text('ACT I ★'), findsOneWidget);

    // Switch to Heroes tab
    await tester.tap(find.text('HEROES'));
    await tester.pumpAndSettle();
    expect(find.textContaining('KAEL'), findsOneWidget);

    // Switch to Bestiary tab
    await tester.tap(find.text('BESTIARY (2/10)'));
    await tester.pumpAndSettle();
    expect(find.text('VENOM SLIME'), findsOneWidget);
    expect(find.text('???'), findsWidgets);
  });

  testWidgets('MainMenu displays Chronicle, Quests & Prologue story buttons and language toggle', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final save = SaveManager();
    await save.init();

    await tester.pumpWidget(EmberfallApp(saveManager: save));
    await tester.pumpAndSettle();

    expect(find.text('KRONIK'), findsOneWidget);
    expect(find.text('MISI 15'), findsOneWidget);
    expect(find.text('PROLOG ★'), findsOneWidget);
    expect(find.text('ID'), findsOneWidget);

    await tester.tap(find.text('ID'));
    await tester.pumpAndSettle();
    expect(find.text('EN'), findsOneWidget);
    expect(find.text('CHRONICLE'), findsOneWidget);
    expect(find.text('QUESTS'), findsOneWidget);
  });

  testWidgets('Opening Hero dialogue and drag hint never overlap vertically', (tester) async {
    await mountStoryGame(tester, arenaId: 'crypt', lang: 'id');
    await tester.pump(const Duration(milliseconds: 100));

    final hintFinder = find.text('DRAG ANYWHERE TO MOVE • AUTO-ATTACK');
    final dialogueFinder = find.textContaining('Ashen Crypt bergetar');

    expect(hintFinder, findsOneWidget);
    expect(dialogueFinder, findsOneWidget);

    final hintRect = tester.getRect(hintFinder);
    final dialogueRect = tester.getRect(dialogueFinder);
    expect(hintRect.bottom, lessThan(dialogueRect.top));
  });

  testWidgets('In-run dialogues fire for run start, Mini-Boss 1/2, Final Boss, Evolution, and unlock 8/8 Bestiary + Act clear', (tester) async {
    final env = await mountStoryGame(tester, arenaId: 'citadel', lang: 'en');
    final game = env.game;
    final save = env.save;

    // 1. Opening Citadel dialogue
    expect(game.hudNotifier.value.activeDialogue?.speaker, 'KAEL');
    expect(game.hudNotifier.value.activeDialogue?.text, contains('Obsidian Citadel'));

    // 2. Mini-Boss 1 at 90s
    game.elapsedSeconds = 90.0;
    game.update(0.05);
    expect(game.hudNotifier.value.activeDialogue?.speaker, 'BONE WARDEN');

    // 3. Mini-Boss 2 at 180s
    game.elapsedSeconds = 180.0;
    game.update(0.05);
    expect(game.hudNotifier.value.activeDialogue?.speaker, 'BONE WARDEN');
    expect(game.hudNotifier.value.activeDialogue?.text, contains('Still breathing'));

    // 4. Final Boss Malakor at 300s
    game.elapsedSeconds = 300.0;
    game.update(0.05);
    expect(game.hudNotifier.value.activeDialogue?.speaker, 'CRIMSON DREADLORD');
    expect(game.hudNotifier.value.activeDialogue?.text, contains('Malakor'));

    // 5. Weapon Evolution dialogue
    game.build.weaponLevels[WeaponId.emberBolt] = 5;
    game.build.passiveLevels[PassiveId.mightGauntlet] = 1;
    game.selectUpgrade(
      const UpgradeOption(
        kind: UpgradeOptionKind.evolution,
        weaponId: WeaponId.emberBolt,
        title: 'Inferno Barrage',
        subtitle: 'Evo',
        badge: 'EVOLVE ★',
        iconAsset: 'icon_ember_bolt.png',
      ),
    );
    expect(game.hudNotifier.value.activeDialogue?.text, contains('Inferno Barrage'));

    // 6. Kill all 8 enemy types -> verify 8/8 Bestiary + Citadel Act III cleared!
    for (final kind in EnemyKind.values) {
      final enemy = EnemyComponent(
        position: Vector2(30, 0),
        def: kEnemies[kind]!,
        hpScale: 1.0,
      );
      game.activeEnemies.add(enemy);
      game.world.add(enemy);
      await tester.pump();
      game.onEnemyKilled(enemy);
    }
    await tester.pump();

    expect(save.discoveredEnemies.length, EnemyKind.values.length);
    expect(save.completedActs.contains('citadel'), isTrue);
    expect(find.text('WATCH ACT III EPILOGUE'), findsOneWidget);
  });
}
