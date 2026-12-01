import 'package:flame/components.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:emberfall_survivors/game/components/enemy.dart';
import 'package:emberfall_survivors/game/data/achievements_data.dart';
import 'package:emberfall_survivors/game/data/arenas_data.dart';
import 'package:emberfall_survivors/game/data/enemies_data.dart';
import 'package:emberfall_survivors/game/data/heroes_data.dart';
import 'package:emberfall_survivors/game/emberfall_game.dart';
import 'package:emberfall_survivors/game/systems/audio_manager.dart';
import 'package:emberfall_survivors/game/systems/save_manager.dart';
import 'package:emberfall_survivors/game/systems/wave_director.dart';
import 'package:emberfall_survivors/ui/achievements_screen.dart';
import 'package:emberfall_survivors/ui/ending_credits_screen.dart';
import 'package:emberfall_survivors/ui/game_screen.dart';

void main() {
  setUp(() {
    AudioManager.instance.bgmEnabled = false;
    AudioManager.instance.sfxEnabled = false;
  });

  test('WaveDirector supports Act IV (7m Glacial Sovereign), Act V (8m Malakor Ascended) & Nightmare scaling', () {
    final sanctum = arenaById('sanctum');
    final d4 = WaveDirector(
      arenaDifficulty: sanctum.difficultyMultiplier,
      targetDurationSeconds: sanctum.durationSeconds,
      finalBossKind: sanctum.finalBossKind,
    );
    expect(d4.pollMilestoneSpawn(130), EnemyKind.miniBoss);
    expect(d4.pollMilestoneSpawn(255), EnemyKind.miniBoss);
    expect(d4.pollMilestoneSpawn(350), EnemyKind.miniBoss);
    expect(d4.pollMilestoneSpawn(420), EnemyKind.glacialBoss);

    final rift = arenaById('rift');
    final normal = WaveDirector(
      arenaDifficulty: rift.difficultyMultiplier,
      targetDurationSeconds: rift.durationSeconds,
      finalBossKind: rift.finalBossKind,
      nightmareMode: false,
    );
    final nightmare = WaveDirector(
      arenaDifficulty: rift.difficultyMultiplier,
      targetDurationSeconds: rift.durationSeconds,
      finalBossKind: rift.finalBossKind,
      nightmareMode: true,
    );
    expect(nightmare.pollMilestoneSpawn(150), EnemyKind.miniBoss);
    expect(nightmare.pollMilestoneSpawn(290), EnemyKind.miniBoss);
    expect(nightmare.pollMilestoneSpawn(400), EnemyKind.miniBoss);
    expect(nightmare.pollMilestoneSpawn(480), EnemyKind.ascendedBoss);
    expect(nightmare.planForTime(60).hpScale, greaterThan(normal.planForTime(60).hpScale));
    expect(nightmare.planForTime(60).maxActiveEnemies, greaterThan(normal.planForTime(60).maxActiveEnemies));
  });

  testWidgets('15 Achievements screen claims Gold reward and updates player title', (tester) async {
    SharedPreferences.setMockInitialValues({
      'totalKills': 120,
      'gold': 50,
      'storyLanguage': 'en',
    });
    final save = SaveManager();
    await save.init();

    expect(kAchievements.length, 15);
    expect(save.unclaimedAchievementCount, 1);

    await tester.pumpWidget(MaterialApp(home: AchievementsScreen(saveManager: save)));
    await tester.pumpAndSettle();

    expect(find.text('QUESTS & FEATS'), findsOneWidget);
    expect(find.text('+80G'), findsOneWidget);

    await tester.tap(find.text('+80G'));
    await tester.pumpAndSettle();

    expect(save.gold, 130);
    expect(save.unclaimedAchievementCount, 0);
    expect(save.currentPlayerTitle('en'), 'Sparkbearer');
  });

  testWidgets('Act V Abyssal Rift Nightmare Victory unlocks Movie Ending & Secret Nightmare Epilogue', (tester) async {
    SharedPreferences.setMockInitialValues({
      'storyLanguage': 'en',
      'completedActs': ['rift'],
      'unlockedArenas': ['crypt', 'forest', 'citadel', 'sanctum', 'rift'],
    });
    final save = SaveManager();
    await save.init();

    await tester.pumpWidget(
      MaterialApp(
        home: GameScreen(
          saveManager: save,
          hero: heroById('kael'),
          arena: arenaById('rift'),
          nightmareMode: true,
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

    // Spawn & defeat Malakor Ascended on Nightmare
    final boss = EnemyComponent(
      position: Vector2(20, 0),
      def: kEnemies[EnemyKind.ascendedBoss]!,
      hpScale: 1.0,
    );
    game.activeEnemies.add(boss);
    game.world.add(boss);
    await tester.pump();
    game.onEnemyKilled(boss);
    await tester.pump();

    expect(save.trueEndingUnlocked, isTrue);
    expect(save.nightmareCompletedActs.contains('rift'), isTrue);
    expect(find.text('NIGHTMARE VICTORY!'), findsOneWidget);
    expect(find.text('WATCH MOVIE ENDING & CREDITS ★'), findsOneWidget);
    expect(find.text('SECRET NIGHTMARE EPILOGUE ★'), findsOneWidget);
  });

  testWidgets('Movie Ending transitions from Finale Cutscene to Rolling Credits & Post-Credits Stinger', (tester) async {
    SharedPreferences.setMockInitialValues({
      'storyLanguage': 'id',
      'completedActs': ['crypt', 'forest', 'citadel', 'sanctum', 'rift'],
      'totalKills': 1337,
    });
    final save = SaveManager();
    await save.init();

    int doneCount = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: EndingCreditsScreen(
          saveManager: save,
          onDone: () => doneCount += 1,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 80));

    // Phase 1: Finale Cutscene
    expect(find.text('FINAL SCENE I'), findsOneWidget);
    await tester.tap(find.text('LEWATI >>'));
    await tester.pump(const Duration(milliseconds: 120));

    // Phase 2: Rolling Movie Credits & Post-Credits Stinger
    expect(find.text('EMBERFALL'), findsOneWidget);
    expect(find.text('ADEGAN PASCA-KREDIT'), findsOneWidget);
    expect(find.text('TERIMA KASIH TELAH BERMAIN'), findsOneWidget);
    expect(find.text('— FIN —'), findsOneWidget);

    // Double-tap SKIP guards against double callback
    await tester.tap(find.text('LEWATI >>'));
    await tester.tap(find.text('LEWATI >>'));
    await tester.pump();
    expect(doneCount, 1);
  });
}
