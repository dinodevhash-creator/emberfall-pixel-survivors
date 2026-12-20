import 'package:flame/components.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:emberfall_survivors/game/components/enemy.dart';
import 'package:emberfall_survivors/game/data/arenas_data.dart';
import 'package:emberfall_survivors/game/data/enemies_data.dart';
import 'package:emberfall_survivors/game/data/heroes_data.dart';
import 'package:emberfall_survivors/game/data/weapons_data.dart';
import 'package:emberfall_survivors/game/emberfall_game.dart';
import 'package:emberfall_survivors/game/systems/audio_manager.dart';
import 'package:emberfall_survivors/game/systems/save_manager.dart';
import 'package:emberfall_survivors/ui/game_screen.dart';

void main() {
  setUp(() {
    AudioManager.instance.bgmEnabled = false;
    AudioManager.instance.sfxEnabled = false;
  });

  Future<({EmberfallGame game, SaveManager save})> mountGame(
    WidgetTester tester, {
    Map<String, Object> initialPrefs = const {},
  }) async {
    SharedPreferences.setMockInitialValues(initialPrefs);
    final save = SaveManager();
    await save.init();

    EmberfallGame? captured;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => GameScreen(
            saveManager: save,
            hero: heroById('kael'),
            arena: arenaById('crypt'),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    // Locate running EmberfallGame from the widget tree's GameWidget
    final gameWidget = tester.widget<StatefulWidget>(
      find.byWidgetPredicate((w) => w.runtimeType.toString().startsWith('GameWidget')),
    );
    captured = (gameWidget as dynamic).game as EmberfallGame;

    // Wait for real async PNG image decoding & Flame onLoad inside testWidgets
    await tester.runAsync(() async {
      for (int i = 0; i < 40; i++) {
        if (captured!.isLoaded) break;
        await Future<void>.delayed(const Duration(milliseconds: 25));
      }
    });
    for (int i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 30));
    }
    return (game: captured, save: save);
  }

  testWidgets('Camera tracks player motion and auto-pauses when Android app backgrounds', (tester) async {
    final env = await mountGame(tester);
    final game = env.game;

    game.setTouchDirection(const Offset(1, 0));
    for (int i = 0; i < 20; i++) {
      game.update(0.05);
    }
    game.setTouchDirection(Offset.zero);

    expect(game.player.position.x, greaterThan(80));
    expect(game.camera.viewfinder.position.x, greaterThan(60));
    expect(game.player.position.x.isNaN, isFalse);

    // Simulate incoming phone call / Home button on Android
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    expect(game.paused, isTrue);
    expect(game.overlays.isActive('pause'), isTrue);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
  });

  testWidgets('Stress test: 6 evolved weapons + 80 enemies run cleanly with zero NaN or crashes', (tester) async {
    final env = await mountGame(tester);
    final game = env.game;

    // Equip & evolve all 6 weapons + all 6 passives
    for (final w in WeaponId.values) {
      game.build.weaponLevels[w] = 5;
      game.build.evolvedWeapons.add(w);
    }
    for (final p in PassiveId.values) {
      game.build.passiveLevels[p] = 3;
    }

    // Spawn 80 mixed enemies around player (including ranged mage & mini-boss)
    final kinds = [
      EnemyKind.slime,
      EnemyKind.bat,
      EnemyKind.skeleton,
      EnemyKind.goblin,
      EnemyKind.mage,
      EnemyKind.golem,
    ];
    for (int i = 0; i < 80; i++) {
      final enemy = EnemyComponent(
        position: Vector2((i % 10 - 5) * 28.0, (i ~/ 10 - 4) * 28.0),
        def: kEnemies[kinds[i % kinds.length]]!,
        hpScale: 1.0,
      );
      game.activeEnemies.add(enemy);
      game.world.add(enemy);
    }
    await tester.pump(const Duration(milliseconds: 50));

    // Step 60 ticks (3 full seconds of heavy combat)
    for (int i = 0; i < 60; i++) {
      if (game.overlays.isActive('levelUp')) {
        game.selectUpgrade(game.pendingChoices.first);
      }
      if (game.overlays.isActive('chest')) {
        game.closeChestOverlay();
      }
      game.update(0.05);
    }
    await tester.pump();

    expect(game.kills, greaterThan(0));
    expect(game.player.position.x.isFinite, isTrue);
    expect(game.player.position.y.isFinite, isTrue);
  });

  testWidgets('Multi-level-up XP overflow chains immediately without losing levels', (tester) async {
    final env = await mountGame(tester);
    final game = env.game;

    // Level 1 -> 2 costs 30 XP; Level 2 -> 3 costs 51 XP; total 95 XP = 2 levels immediately
    game.grantXp(95);
    await tester.pump();
    expect(game.level, 2);
    expect(game.overlays.isActive('levelUp'), isTrue);

    // Picking first upgrade immediately opens Level 3 choice overlay
    game.selectUpgrade(game.pendingChoices.first);
    await tester.pump();
    expect(game.level, 3);
    expect(game.overlays.isActive('levelUp'), isTrue);

    // Picking second upgrade resumes combat
    game.selectUpgrade(game.pendingChoices.first);
    await tester.pump();
    expect(game.overlays.isActive('levelUp'), isFalse);
    expect(game.paused, isFalse);
  });

  testWidgets('Second Wind revives once, and Endless mode never double-counts gold or victories', (tester) async {
    final env = await mountGame(
      tester,
      initialPrefs: {'meta_revival': 1, 'gold': 100},
    );
    final game = env.game;
    final save = env.save;

    expect(game.remainingRevives, 1);

    // Simulate lethal hit -> Second Wind revives at 60% HP
    game.damagePlayer(9999);
    await tester.pump();
    expect(game.runEnded, isFalse);
    expect(game.remainingRevives, 0);
    expect(game.hp, closeTo(game.build.maxHp * 0.6, 0.5));

    // Simulate defeating Final Boss at 5:00 -> Victory persists gold & 1 victory
    game.runGold = 80;
    game.kills = 150;
    final boss = EnemyComponent(
      position: Vector2(20, 0),
      def: kEnemies[EnemyKind.finalBoss]!,
      hpScale: 1.0,
    );
    game.activeEnemies.add(boss);
    game.world.add(boss);
    await tester.pump();
    game.onEnemyKilled(boss);
    await tester.pump();

    expect(game.victoryAchieved, isTrue);
    expect(save.victories, 1);
    // 100 initial + 80 run + 120 victory bonus = 300
    expect(save.gold, 300);

    // Enter Endless Mode, earn +50 more gold & +20 kills, then die
    game.continueEndlessMode();
    game.runGold += 50;
    game.kills += 20;
    game.player.invulnTimer = 0;
    game.damagePlayer(9999);
    await tester.pump();

    expect(game.runEnded, isTrue);
    // Must only add the +50 delta gold and +20 delta kills, NOT double-count!
    expect(save.gold, 350);
    expect(save.totalKills, 171); // 150 + 1 boss kill + 20 endless kills
    expect(save.victories, 1);
  });

  testWidgets('v1.3.0 Lite 60FPS Mode persists, caps VFX, and runs 100-enemy combat fast', (tester) async {
    final env = await mountGame(tester);
    final game = env.game;
    final save = env.save;

    expect(save.lowGraphicsMode, isFalse);
    expect(game.lowGraphicsMode, isFalse);

    await save.setLowGraphicsMode(true);
    expect(save.lowGraphicsMode, isTrue);
    expect(game.lowGraphicsMode, isTrue);

    // Reload SaveManager to verify SharedPreferences persistence
    final save2 = SaveManager();
    await save2.init();
    expect(save2.lowGraphicsMode, isTrue);

    // Equip all 6 evolved weapons & spawn 100 enemies
    for (final w in WeaponId.values) {
      game.build.weaponLevels[w] = 5;
      game.build.evolvedWeapons.add(w);
    }
    final kinds = [
      EnemyKind.slime,
      EnemyKind.bat,
      EnemyKind.skeleton,
      EnemyKind.goblin,
      EnemyKind.mage,
      EnemyKind.golem,
    ];
    for (int i = 0; i < 100; i++) {
      final enemy = EnemyComponent(
        position: Vector2((i % 10 - 5) * 26.0, (i ~/ 10 - 5) * 26.0),
        def: kEnemies[kinds[i % kinds.length]]!,
        hpScale: 1.5,
      );
      game.activeEnemies.add(enemy);
      game.world.add(enemy);
    }
    await tester.pump(const Duration(milliseconds: 50));

    final sw = Stopwatch()..start();
    for (int i = 0; i < 60; i++) {
      if (game.overlays.isActive('levelUp')) {
        game.selectUpgrade(game.pendingChoices.first);
      }
      if (game.overlays.isActive('chest')) {
        game.closeChestOverlay();
      }
      game.update(0.016);
    }
    sw.stop();
    await tester.pump();

    final avgFrameMs = sw.elapsedMicroseconds / 60000.0;
    expect(game.kills, greaterThan(0));
    expect(game.damageNumbers.totalSpawned, greaterThan(0));
    expect(game.damageNumbers.activeCount, lessThanOrEqualTo(20));
    expect(game.spatialGrid.findNearest(game.player.position, 500), isNotNull);
    // Even unoptimized Dart VM debug ticks should stay far under 16ms/frame
    expect(avgFrameMs, lessThan(16.0), reason: 'Average tick was ${avgFrameMs.toStringAsFixed(2)}ms');
  });

  testWidgets('v1.3.1 Damage numbers spawn on hits, work in Lite Mode, and respect toggle', (tester) async {
    final env = await mountGame(tester);
    final game = env.game;
    final save = env.save;

    expect(save.showDamageNumbers, isTrue);

    final slime = EnemyComponent(
      position: Vector2(24, 0),
      def: kEnemies[EnemyKind.golem]!,
      hpScale: 5.0,
    );
    game.activeEnemies.add(slime);
    game.world.add(slime);
    await tester.pump(const Duration(milliseconds: 50));

    // Normal hit spawns damage number
    final before = game.damageNumbers.totalSpawned;
    game.hitEnemy(slime, 25);
    expect(game.damageNumbers.totalSpawned, before + 1);
    expect(game.damageNumbers.activeCount, greaterThanOrEqualTo(1));

    // Lite 60FPS mode STILL displays damage numbers
    await save.setLowGraphicsMode(true);
    game.hitEnemy(slime, 30);
    expect(game.damageNumbers.totalSpawned, before + 2);

    // Turning DAMAGE NUMBERS off hides enemy hit numbers & persists
    await save.setShowDamageNumbers(false);
    final reloaded = SaveManager();
    await reloaded.init();
    expect(reloaded.showDamageNumbers, isFalse);

    game.hitEnemy(slime, 30);
    expect(game.damageNumbers.totalSpawned, before + 2);

    // Turning back on restores them immediately
    await save.setShowDamageNumbers(true);
    game.hitEnemy(slime, 30);
    expect(game.damageNumbers.totalSpawned, before + 3);
  });

  testWidgets('v1.6.0 Turbo 60FPS: PickupLayer pooling/magnet, frustum culling, animation cache & SHOW FPS', (tester) async {
    final env = await mountGame(tester);
    final game = env.game;
    final save = env.save;

    // 1. SHOW FPS toggle persists via SharedPreferences
    await save.setShowFps(true);
    expect(save.showFps, isTrue);
    final saveReload = SaveManager();
    await saveReload.init();
    expect(saveReload.showFps, isTrue);

    // 2. Enemy animation cache reuses SpriteAnimation instances per EnemyKind
    final slimeDef = kEnemies[EnemyKind.slime]!;
    expect(identical(game.enemyAnimationFor(slimeDef), game.enemyAnimationFor(slimeDef)), isTrue);

    // 3. Viewport frustum culling returns true near camera and false far off-screen
    game.update(0.016);
    expect(game.isOnScreen(0, 0, 24), isTrue);
    expect(game.isOnScreen(2500, 2500, 24), isFalse);

    // 4. Killing an enemy spawns batched pickups into PickupLayer & magnetizeAll pulls XP cleanly
    final xpBefore = game.xp;
    final enemy = EnemyComponent(
      position: Vector2(180, 0),
      def: slimeDef,
      hpScale: 1.0,
    );
    game.activeEnemies.add(enemy);
    game.world.add(enemy);
    await tester.pump(const Duration(milliseconds: 50));

    game.onEnemyKilled(enemy);
    expect(game.pickupLayer.activeCount, greaterThanOrEqualTo(1));

    game.pickupLayer.magnetizeAll();
    for (int i = 0; i < 40; i++) {
      game.update(0.02);
    }
    await tester.pump();
    expect(game.xp, greaterThan(xpBefore));
    expect(game.hudNotifier.value.fps, greaterThan(0));
  });
}
