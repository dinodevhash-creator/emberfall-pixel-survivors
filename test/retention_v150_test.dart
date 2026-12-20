import 'package:flame/components.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:emberfall_survivors/game/components/enemy.dart';
import 'package:emberfall_survivors/game/data/arenas_data.dart';
import 'package:emberfall_survivors/game/data/enemies_data.dart';
import 'package:emberfall_survivors/game/data/heroes_data.dart';
import 'package:emberfall_survivors/game/data/retention_data.dart';
import 'package:emberfall_survivors/game/emberfall_game.dart';
import 'package:emberfall_survivors/game/systems/audio_manager.dart';
import 'package:emberfall_survivors/game/systems/save_manager.dart';
import 'package:emberfall_survivors/ui/daily_pass_screen.dart';
import 'package:emberfall_survivors/ui/game_screen.dart';

void main() {
  setUp(() {
    AudioManager.instance.bgmEnabled = false;
    AudioManager.instance.sfxEnabled = false;
  });

  test('7-Day Login Streak blocks same-day double claim, awards Day 7 Grand Prize, and scales Cycle 2', () async {
    SharedPreferences.setMockInitialValues({});
    final save = SaveManager();
    await save.init();

    final day1 = DateTime(2026, 12, 20, 9, 0);
    expect(save.canClaimDailyLogin(day1), isTrue);

    final r1 = await save.claimDailyLogin(day1);
    expect(r1.day, 1);
    expect(r1.gold, 150);
    expect(save.canClaimDailyLogin(DateTime(2026, 12, 20, 22, 0)), isFalse);

    // Advance through Days 2..7
    for (int offset = 1; offset <= 6; offset++) {
      final dt = day1.add(Duration(days: offset));
      final res = await save.claimDailyLogin(dt);
      expect(res.day, offset + 1);
      if (res.day == 7) {
        expect(res.gold, 2500);
        expect(res.vipPoints, 50);
      }
    }

    expect(save.loginTotalDays, 7);
    expect(save.loginCycleIndex, 1);

    // Day 8 starts Cycle 2 Day 1 with +20% cycle bonus (150 * 1.2 = 180)
    final r8 = await save.claimDailyLogin(day1.add(const Duration(days: 7)));
    expect(r8.day, 1);
    expect(r8.gold, 180);
  });

  test('3 Daily Bounties track run stats, unlock Daily Bonus Chest, and reset next day', () async {
    SharedPreferences.setMockInitialValues({});
    final save = SaveManager();
    await save.init();

    final today = DateTime(2026, 12, 20, 14, 0);
    final bounties = save.todaysBounties(today);
    expect(bounties.length, 3);

    // Record a strong run that satisfies all bounty types
    final earnedXp = await save.recordRetentionRunProgress(
      deltaKills: 150,
      deltaGold: 220,
      deltaSurvivalSeconds: 210,
      levelReached: 10,
      maxCombo: 45,
      deltaEvolutions: 1,
      victory: true,
      now: today,
    );
    expect(earnedXp, greaterThan(50));
    expect(save.bestKillCombo, 45);

    for (final b in bounties) {
      expect(save.isDailyBountyComplete(b, today), isTrue);
      expect(await save.claimDailyBounty(b, today), isTrue);
    }

    expect(save.canClaimDailyChest(today), isTrue);
    final goldBeforeChest = save.gold;
    expect(await save.claimDailyChest(today), isTrue);
    expect(save.gold, goldBeforeChest + kDailyChestGold);
    expect(save.vipPoints, kDailyChestVipPoints);
    expect(save.canClaimDailyChest(today), isFalse);

    // Next calendar day resets progress cleanly
    final tomorrow = DateTime(2026, 12, 21, 9, 0);
    for (final b in save.todaysBounties(tomorrow)) {
      expect(save.dailyBountyProgress(b, tomorrow), 0);
      expect(save.isDailyBountyClaimed(b.id, tomorrow), isFalse);
    }
  });

  test('Survivor Pass 15 Tiers unlocks Free Track & grants Royal Track automatically at VIP 2+', () async {
    SharedPreferences.setMockInitialValues({});
    final save = SaveManager();
    await save.init();

    save.survivorPassXp = 320; // Tier 3 + 20 XP
    expect(save.survivorPassTier, 3);
    expect(save.survivorPassXpIntoTier, 20);
    expect(save.canClaimPassTier(1, royal: false), isTrue);
    expect(save.canClaimPassTier(1, royal: true), isFalse); // Needs VIP 2+

    expect(await save.claimPassTier(1, royal: false), isTrue);
    expect(save.gold, kSurvivorPassTiers[0].freeGold);
    expect(await save.claimPassTier(1, royal: false), isFalse); // Anti double-claim

    // Upgrade to VIP 2 -> Royal Track unlocks immediately
    await save.grantIapProduct('vip_tier_2');
    expect(save.royalPassUnlocked, isTrue);
    expect(save.canClaimPassTier(1, royal: true), isTrue);

    final gBefore = save.gold;
    final vpBefore = save.vipPoints;
    expect(await save.claimPassTier(1, royal: true), isTrue);
    expect(save.gold, gBefore + kSurvivorPassTiers[0].royalGold);
    expect(save.vipPoints, vpBefore + kSurvivorPassTiers[0].royalVipPoints);
  });

  testWidgets('Daily Trial Glass Cannon mutator & 40-kill Ember Fever Mode trigger cleanly in combat', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final save = SaveManager();
    await save.init();

    final glassCannon = kDailyMutators.firstWhere((m) => m.id == 'glass_cannon');

    await tester.pumpWidget(
      MaterialApp(
        home: GameScreen(
          saveManager: save,
          hero: heroById('kael'),
          arena: arenaById('crypt'),
          dailyMutator: glassCannon,
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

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

    // Glass Cannon: +100% Damage & 0.65x Max HP
    expect(game.build.damageMultiplier, greaterThanOrEqualTo(2.0));
    expect(game.build.maxHp, closeTo(heroById('kael').baseMaxHp * 0.65, 0.5));

    // Trigger 40 consecutive kills -> activates 8s EMBER FEVER!
    final slimeDef = kEnemies[EnemyKind.slime]!;
    for (int i = 0; i < 40; i++) {
      final e = EnemyComponent(position: Vector2(50, 0), def: slimeDef, hpScale: 1.0);
      game.onEnemyKilled(e);
    }
    expect(game.killCombo, 40);
    expect(game.maxKillCombo, 40);
    expect(game.isFeverActive, isTrue);
    expect(game.feverTimer, closeTo(8.0, 0.01));
    expect(game.activeMoveSpeedMultiplier, closeTo(1.20, 0.001));

    // Let combo timer expire (3.3s > 3.2s) -> combo resets, maxKillCombo stays 40
    for (int i = 0; i < 70; i++) {
      game.update(0.05);
    }
    expect(game.killCombo, 0);
    expect(game.maxKillCombo, 40);
  });

  testWidgets('DailyPassScreen renders all 3 tabs with zero overflow on portrait phone', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    SharedPreferences.setMockInitialValues({'storyLanguage': 'en'});
    final save = SaveManager();
    await save.init();

    await tester.pumpWidget(MaterialApp(home: DailyPassScreen(saveManager: save)));
    await tester.pumpAndSettle();

    expect(find.text('7-DAY LOGIN STREAK'), findsOneWidget);
    expect(find.text('DAILY BOUNTIES (3/DAY)'), findsOneWidget);

    // Tap Claim Day 1 login reward
    await tester.tap(find.textContaining('CLAIM DAY 1'));
    await tester.pumpAndSettle();
    expect(save.gold, 150);

    // Switch to TRIAL tab
    await tester.tap(find.text('TRIAL'));
    await tester.pumpAndSettle();
    expect(find.text('5 ROTATING DAILY MUTATORS'), findsOneWidget);

    // Switch to PASS tab
    await tester.tap(find.text('PASS 0/15'));
    await tester.pumpAndSettle();
    expect(find.text('SURVIVOR PASS — TIER 0 / 15'), findsOneWidget);
    expect(find.text('FREE TRACK'), findsOneWidget);
  });
}
