import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:emberfall_survivors/game/data/arenas_data.dart';
import 'package:emberfall_survivors/game/data/heroes_data.dart';
import 'package:emberfall_survivors/game/data/rpg_shop_data.dart';
import 'package:emberfall_survivors/game/emberfall_game.dart';
import 'package:emberfall_survivors/game/systems/audio_manager.dart';
import 'package:emberfall_survivors/game/systems/save_manager.dart';
import 'package:emberfall_survivors/ui/game_screen.dart';
import 'package:emberfall_survivors/ui/main_menu_screen.dart';
import 'package:emberfall_survivors/ui/shop_vip_screen.dart';

void main() {
  setUp(() {
    AudioManager.instance.bgmEnabled = false;
    AudioManager.instance.sfxEnabled = false;
  });

  test('Catalog contains 6 RPG items, 1 bundle, and 5 VIP tiers (12 unique Play Store product IDs)', () {
    expect(kRpgItems.length, 6);
    expect(kVipTiers.length, 5);
    expect(allStoreProductIds.length, 12);
    expect(allStoreProductIds.contains(kEmperorBundleProductId), isTrue);
  });

  test('Purchasing RPG items auto-equips, awards VIP points, toggles equip, and persists cleanly', () async {
    SharedPreferences.setMockInitialValues({});
    final save = SaveManager();
    await save.init();

    expect(save.vipLevel, 0);
    expect(save.bonusDamageMult, 0.0);

    // Purchase Sunfire Greatsword (+25% ATK, +8% Crit, +150 VIP Pts -> VIP 1!)
    await save.grantIapProduct('rpg_sunfire_blade');
    expect(save.ownsRpgItem('sunfire_blade'), isTrue);
    expect(save.isRpgItemEquipped('sunfire_blade'), isTrue);
    expect(save.vipPoints, 150);
    expect(save.vipLevel, 1);
    expect(save.bonusDamageMult, closeTo(0.25, 0.001));
    expect(save.bonusCritChance, closeTo(0.08, 0.001));
    expect(save.bonusMaxHp, closeTo(15.0, 0.01)); // From VIP 1

    // Unequipping sword removes weapon stat bonus while keeping VIP 1 bonus
    await save.toggleEquipRpgItem('sunfire_blade');
    expect(save.isRpgItemEquipped('sunfire_blade'), isFalse);
    expect(save.bonusDamageMult, closeTo(0.0, 0.001));
    expect(save.bonusMaxHp, closeTo(15.0, 0.01));

    // Re-equip and verify persistence on reload
    await save.toggleEquipRpgItem('sunfire_blade');
    final reloaded = SaveManager();
    await reloaded.init();
    expect(reloaded.ownsRpgItem('sunfire_blade'), isTrue);
    expect(reloaded.isRpgItemEquipped('sunfire_blade'), isTrue);
    expect(reloaded.vipLevel, 1);
  });

  test('Emperor Bundle unlocks all 6 RPG items, grants Gold & VIP 3, and restore never double-grants', () async {
    SharedPreferences.setMockInitialValues({});
    final save = SaveManager();
    await save.init();

    await save.grantIapProduct(kEmperorBundleProductId);
    expect(save.ownsAllRpgItems, isTrue);
    expect(save.equippedRpgItems.length, 6);
    expect(save.gold, kEmperorBundleGoldBonus);
    expect(save.vipPoints, kEmperorBundleVipPoints);
    expect(save.vipLevel, 3); // 700 >= 600 -> VIP 3 Golden Champion!

    // Restoring the same product must NOT double-grant Gold or VIP points
    await save.grantIapProduct(kEmperorBundleProductId, isRestore: true);
    expect(save.gold, kEmperorBundleGoldBonus);
    expect(save.vipPoints, kEmperorBundleVipPoints);
  });

  test('VIP 3-5 Daily Gold Claim prevents double-claiming same day and unlocks next day', () async {
    SharedPreferences.setMockInitialValues({});
    final save = SaveManager();
    await save.init();

    // VIP 0 cannot claim daily gold
    expect(save.canClaimDailyVipGold(DateTime(2026, 12, 20)), isFalse);

    // Buy VIP 5 directly -> +3500 instant gold, VIP 5 active, daily reward = 1000G
    await save.grantIapProduct('vip_tier_5');
    expect(save.vipLevel, 5);
    expect(save.gold, 3500);
    expect(save.vipDailyGoldAmount, 1000);
    expect(save.startsAtLevelTwo, isTrue);

    final day1 = DateTime(2026, 12, 20, 10, 0);
    expect(save.canClaimDailyVipGold(day1), isTrue);
    final claimed1 = await save.claimDailyVipGold(day1);
    expect(claimed1, 1000);
    expect(save.gold, 4500);

    // Second attempt same day returns 0
    expect(save.canClaimDailyVipGold(DateTime(2026, 12, 20, 23, 59)), isFalse);
    expect(await save.claimDailyVipGold(DateTime(2026, 12, 20, 23, 59)), 0);

    // Next calendar day allows claiming again
    final day2 = DateTime(2026, 12, 21, 8, 0);
    expect(save.canClaimDailyVipGold(day2), isTrue);
    expect(await save.claimDailyVipGold(day2), 1000);
    expect(save.gold, 5500);
  });

  testWidgets('Gameplay applies Dragonscale DEF damage reduction and VIP 5 Start Lv.2 perk', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final save = SaveManager();
    await save.init();

    await save.grantIapProduct('rpg_dragonscale_armor'); // +60 HP, +12% DEF
    await save.grantIapProduct('vip_tier_5'); // +120 HP, +15% DEF, +1 Revive, Start Lv.2

    await tester.pumpWidget(
      MaterialApp(
        home: GameScreen(
          saveManager: save,
          hero: heroById('kael'),
          arena: arenaById('crypt'),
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

    // VIP 5 immediately triggers Level 2 choice overlay at run start!
    expect(game.level, 2);
    expect(game.overlays.isActive('levelUp'), isTrue);
    expect(game.remainingRevives, greaterThanOrEqualTo(1));
    // Combined DEF = 12% + 15% = 27%
    expect(game.build.damageReduction, closeTo(0.27, 0.001));

    // Close level-up overlay and verify incoming 100 damage is reduced to ~73
    game.selectUpgrade(game.pendingChoices.first);
    await tester.pump();
    final hpBefore = game.hp;
    game.damagePlayer(100);
    expect(hpBefore - game.hp, closeTo(73.0, 0.5));
  });

  testWidgets('MainMenu opens ShopVipScreen and switches cleanly between RPG Gear and VIP Hall tabs', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    SharedPreferences.setMockInitialValues({'storyLanguage': 'en'});
    final save = SaveManager();
    await save.init();

    await tester.pumpWidget(MaterialApp(home: MainMenuScreen(saveManager: save)));
    await tester.pumpAndSettle();

    expect(find.text('VIP 0'), findsOneWidget);
    expect(find.text('SHOP & VIP'), findsOneWidget);

    await tester.tap(find.text('SHOP & VIP'));
    await tester.pumpAndSettle();

    expect(find.text('ROYAL SHOP & VIP'), findsOneWidget);
    expect(find.text('RPG EQUIPMENT LOADOUT'), findsOneWidget);
    expect(find.text('SUNFIRE GREATSWORD'), findsOneWidget);

    await tester.tap(find.text('VIP HALL (0/5)'));
    await tester.pumpAndSettle();

    expect(find.text('VIP 0 — FREE SURVIVOR'), findsOneWidget);
    expect(find.text('IRON PATRON'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('EMBER SOVEREIGN'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('EMBER SOVEREIGN'), findsOneWidget);

    // Verify ShopVipScreen directly with VIP 4 active
    await save.grantIapProduct('vip_tier_4');
    await tester.pumpWidget(
      MaterialApp(
        key: UniqueKey(),
        home: ShopVipScreen(saveManager: save, initialTab: 1),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('VIP 4 — CRIMSON WARLORD'), findsOneWidget);
    expect(find.textContaining('CLAIM DAILY VIP GOLD'), findsOneWidget);
  });
}
