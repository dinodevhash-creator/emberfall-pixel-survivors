import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:emberfall_survivors/game/data/enemies_data.dart';
import 'package:emberfall_survivors/game/data/heroes_data.dart';
import 'package:emberfall_survivors/game/data/weapons_data.dart';
import 'package:emberfall_survivors/game/systems/save_manager.dart';
import 'package:emberfall_survivors/game/systems/upgrade_logic.dart';
import 'package:emberfall_survivors/game/systems/wave_director.dart';

void main() {
  group('PlayerBuild & Evolution Logic', () {
    test('starts with hero weapon and scales stats with passives', () {
      final build = PlayerBuild(
        hero: heroById('kael'),
        metaMaxHpBonus: 30,
        metaDamageBonus: 0.16,
      );

      expect(build.weaponLevel(WeaponId.emberBolt), 1);
      expect(build.maxHp, closeTo(140, 0.01)); // 110 + 30
      expect(build.damageMultiplier, closeTo(1.26, 0.01)); // 1 + 0.10 + 0.16

      build.passiveLevels[PassiveId.mightGauntlet] = 2;
      build.passiveLevels[PassiveId.chronoTome] = 3;
      expect(build.damageMultiplier, closeTo(1.54, 0.01));
      expect(build.cooldownMultiplier, closeTo(0.73, 0.01));
    });

    test('surfaces weapon evolution when Lv5 weapon + paired passive owned', () {
      final build = PlayerBuild(hero: heroById('kael'));
      build.weaponLevels[WeaponId.emberBolt] = 5;
      expect(build.canEvolve(WeaponId.emberBolt), isFalse);

      // Pair for Ember Bolt is Might Gauntlet
      build.passiveLevels[PassiveId.mightGauntlet] = 1;
      expect(build.canEvolve(WeaponId.emberBolt), isTrue);

      final choices = build.generateChoices(Random(42), count: 3);
      expect(choices.first.kind, UpgradeOptionKind.evolution);
      expect(choices.first.weaponId, WeaponId.emberBolt);
      expect(choices.first.title, 'Inferno Barrage');

      final heal = build.applyUpgrade(choices.first);
      expect(heal, greaterThan(0));
      expect(build.isEvolved(WeaponId.emberBolt), isTrue);
      expect(build.canEvolve(WeaponId.emberBolt), isFalse);
    });
  });

  group('WaveDirector Progression', () {
    test('triggers Mini-Bosses at 90s/180s, Final Boss at 300s, and Endless bosses', () {
      final director = WaveDirector(arenaDifficulty: 1.25);
      expect(director.pollMilestoneSpawn(30), isNull);
      expect(director.pollMilestoneSpawn(90), EnemyKind.miniBoss);
      expect(director.pollMilestoneSpawn(95), isNull);
      expect(director.pollMilestoneSpawn(180), EnemyKind.miniBoss);
      expect(director.pollMilestoneSpawn(300), EnemyKind.finalBoss);

      // Endless mode spawns recurring bosses past 6:00
      director.endlessMode = true;
      expect(director.pollMilestoneSpawn(360), EnemyKind.miniBoss);
      expect(director.pollMilestoneSpawn(450), EnemyKind.finalBoss);
    });

    test('scales enemy HP and swarm caps over time', () {
      final director = WaveDirector(arenaDifficulty: 1.0);
      final early = director.planForTime(15);
      final late = director.planForTime(260);
      expect(late.hpScale, greaterThan(early.hpScale));
      expect(late.maxActiveEnemies, greaterThan(early.maxActiveEnemies));
      expect(late.spawnInterval, lessThan(early.spawnInterval));
    });
  });

  group('SaveManager Persistence', () {
    test('persists gold, meta-upgrades, hero unlocks, and run records', () async {
      SharedPreferences.setMockInitialValues({});
      final save = SaveManager();
      await save.init();

      await save.recordRunResult(
        earnedGold: 500,
        survivalSeconds: 312,
        kills: 420,
        levelReached: 18,
        victory: true,
      );
      expect(save.gold, 500);
      expect(save.bestSurvivalSeconds, 312);
      expect(save.totalKills, 420);
      expect(save.victories, 1);

      final bought = await save.purchaseMetaUpgrade(kMetaUpgrades.first);
      expect(bought, isTrue);
      expect(save.rankOf(MetaUpgradeId.maxHp), 1);
      expect(save.gold, 440);

      final unlocked = await save.unlockHero('lyra', 300);
      expect(unlocked, isTrue);
      expect(save.unlockedHeroes.contains('lyra'), isTrue);
      expect(save.selectedHeroId, 'lyra');
      expect(save.gold, 140);

      // Reload from SharedPreferences to verify persistence
      final reloaded = SaveManager();
      await reloaded.init();
      expect(reloaded.gold, 140);
      expect(reloaded.rankOf(MetaUpgradeId.maxHp), 1);
      expect(reloaded.selectedHeroId, 'lyra');
      expect(reloaded.victories, 1);
    });
  });
}
