import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:emberfall_survivors/game/data/enemies_data.dart';
import 'package:emberfall_survivors/game/data/story_data.dart';
import 'package:emberfall_survivors/game/systems/audio_manager.dart';
import 'package:emberfall_survivors/game/systems/save_manager.dart';
import 'package:emberfall_survivors/main.dart';
import 'package:emberfall_survivors/ui/chronicle_screen.dart';
import 'package:emberfall_survivors/ui/story_cutscene_screen.dart';

void main() {
  setUp(() {
    AudioManager.instance.bgmEnabled = false;
    AudioManager.instance.sfxEnabled = false;
  });

  test('Story data covers all 3 Acts, all 3 Heroes, and all 8 Bestiary enemies in ID & EN', () {
    expect(kPrologueSlides.length, 3);
    expect(kStoryActs.length, 3);
    expect(kHeroLore.keys, containsAll(['kael', 'lyra', 'vex']));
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

  testWidgets('Prologue cutscene renders, toggles ID/EN, and completes cleanly on skip', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final save = SaveManager();
    await save.init();

    bool finished = false;
    await tester.pumpWidget(
      MaterialApp(
        home: StoryCutsceneScreen(
          saveManager: save,
          slides: kPrologueSlides,
          onFinished: () => finished = true,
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

    await tester.tap(find.text('SKIP >>'));
    await tester.pump();
    expect(finished, isTrue);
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
    await tester.tap(find.text('BESTIARY (2/8)'));
    await tester.pumpAndSettle();
    expect(find.text('VENOM SLIME'), findsOneWidget);
    expect(find.text('???'), findsWidgets);
  });

  testWidgets('MainMenu displays Chronicle & Prologue story buttons and language toggle', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final save = SaveManager();
    await save.init();

    await tester.pumpWidget(EmberfallApp(saveManager: save));
    await tester.pumpAndSettle();

    expect(find.text('CHRONICLE & LORE'), findsOneWidget);
    expect(find.text('PROLOG ★'), findsOneWidget);
    expect(find.text('ID'), findsOneWidget);

    await tester.tap(find.text('ID'));
    await tester.pumpAndSettle();
    expect(find.text('EN'), findsOneWidget);
    expect(find.text('CHRONICLE CODEX'), findsOneWidget);
  });
}
