import 'dart:math';
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flame/sprite.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'components/arena_background.dart';
import 'components/damage_number_layer.dart';
import 'components/effects.dart';
import 'components/enemy.dart';
import 'components/pickup.dart';
import 'components/pickup_layer.dart';
import 'components/player.dart';
import 'components/projectile.dart';
import 'data/arenas_data.dart';
import 'data/enemies_data.dart';
import 'data/heroes_data.dart';
import 'data/retention_data.dart';
import 'data/story_data.dart';
import 'data/weapons_data.dart';
import 'systems/audio_manager.dart';
import 'systems/save_manager.dart';
import 'systems/spatial_grid.dart';
import 'systems/upgrade_logic.dart';
import 'systems/wave_director.dart';

class HudSnapshot {
  final double hp;
  final double maxHp;
  final int level;
  final double xp;
  final double xpToNext;
  final int kills;
  final int gold;
  final double elapsedSeconds;
  final bool endlessMode;
  final String? bossName;
  final double bossHpPct;
  final String? bannerText;
  final DialogueCue? activeDialogue;
  final bool lowHp;
  final int killCombo;
  final double feverTimer;
  final String? mutatorName;
  final int fps;

  const HudSnapshot({
    required this.hp,
    required this.maxHp,
    required this.level,
    required this.xp,
    required this.xpToNext,
    required this.kills,
    required this.gold,
    required this.elapsedSeconds,
    required this.endlessMode,
    this.bossName,
    this.bossHpPct = 0,
    this.bannerText,
    this.activeDialogue,
    this.lowHp = false,
    this.killCombo = 0,
    this.feverTimer = 0,
    this.mutatorName,
    this.fps = 60,
  });
}

class EmberfallGame extends FlameGame with KeyboardEvents {
  final SaveManager saveManager;
  final HeroDef hero;
  final ArenaDef arena;
  final bool nightmareMode;
  final DailyMutatorDef? dailyMutator;
  final VoidCallback onExitToMenu;

  late PlayerBuild build;
  late WaveDirector waveDirector;
  late PlayerComponent player;
  late OrbitalRingComponent orbitalRing;
  late DamageNumberLayer damageNumbers;
  late PickupLayer pickupLayer;

  final Random _rng = Random();
  final List<EnemyComponent> activeEnemies = [];
  final EnemySpatialGrid spatialGrid = EnemySpatialGrid(cellSize: 72.0);
  final List<EnemyComponent> _aoeScratch = [];
  final List<EnemyComponent> _lightningScratch = [];
  final Map<EnemyKind, SpriteAnimation> _enemyAnimCache = {};
  final Map<String, Sprite> _spriteCache = {};

  // Cached camera frustum bounds updated once per frame for O(1) off-screen culling
  double _viewMinX = -400;
  double _viewMaxX = 400;
  double _viewMinY = -500;
  double _viewMaxY = 500;
  double _fpsEma = 60.0;

  final Vector2 _touchInput = Vector2.zero();
  final Set<LogicalKeyboardKey> _pressedKeys = {};

  double hp = 100;
  int level = 1;
  double xp = 0;
  double xpToNext = 30;
  int kills = 0;
  int runGold = 0;
  double elapsedSeconds = 0;
  int remainingRevives = 0;
  bool runEnded = false;
  bool victoryAchieved = false;

  // Kill Combo & Ember Fever Mode (v1.5.0)
  int killCombo = 0;
  int maxKillCombo = 0;
  double _comboTimer = 0;
  double feverTimer = 0;
  int _runEvolutions = 0;
  int lastEarnedPassXp = 0;
  bool dailyTrialBonusAwarded = false;

  // Track already-persisted deltas so Victory -> Endless -> GameOver never double-saves
  int _persistedGold = 0;
  int _persistedKills = 0;
  int _persistedSurviveSeconds = 0;
  int _persistedEvolutions = 0;
  bool _persistedVictory = false;
  final Set<String> _sessionDiscoveredEnemies = {};

  final Vector2 _camPos = Vector2.zero();
  final Vector2 _shakeOffset = Vector2.zero();
  double _spawnTimer = 0.15;
  double _shakeTimer = 0;
  double _shakeIntensity = 0;
  double _bannerTimer = 0;
  String? _bannerText;
  double _dialogueTimer = 0;
  DialogueCue? _activeDialogue;
  int _miniBossCount = 0;
  double _hudSyncTimer = 0;

  final Map<WeaponId, double> _weaponTimers = {};

  List<UpgradeOption> pendingChoices = [];
  List<UpgradeOption> chestRewards = [];

  final ValueNotifier<HudSnapshot> hudNotifier = ValueNotifier(
    const HudSnapshot(
      hp: 100,
      maxHp: 100,
      level: 1,
      xp: 0,
      xpToNext: 30,
      kills: 0,
      gold: 0,
      elapsedSeconds: 0,
      endlessMode: false,
    ),
  );

  WeaponId get orbitalWeaponId => WeaponId.orbitalRunes;
  double get _nightmareGoldMult => nightmareMode ? 2.0 : 1.0;
  bool get lowGraphicsMode => saveManager.lowGraphicsMode;
  bool get isFeverActive => feverTimer > 0;
  double get activeMoveSpeedMultiplier => isFeverActive ? 1.20 : 1.0;
  double get enemySpeedMultiplier => dailyMutator?.enemySpeedMult ?? 1.0;

  EmberfallGame({
    required this.saveManager,
    required this.hero,
    required this.arena,
    required this.onExitToMenu,
    this.nightmareMode = false,
    this.dailyMutator,
  });

  SpriteAnimation enemyAnimationFor(EnemyDef def) {
    return _enemyAnimCache.putIfAbsent(def.kind, () {
      final img = images.fromCache(def.spriteAsset);
      final sheet = SpriteSheet(
        image: img,
        srcSize: Vector2(def.frameWidth, def.frameHeight),
      );
      return sheet.createAnimation(
        row: 0,
        stepTime: def.isBoss ? 0.16 : 0.14,
        from: 0,
        to: 4,
      );
    });
  }

  Sprite cachedSprite(String assetName) {
    return _spriteCache.putIfAbsent(
      assetName,
      () => Sprite(images.fromCache(assetName)),
    );
  }

  bool isOnScreen(double x, double y, double pad) {
    return x >= _viewMinX - pad &&
        x <= _viewMaxX + pad &&
        y >= _viewMinY - pad &&
        y <= _viewMaxY + pad;
  }

  Vector2 get moveInput {
    final v = Vector2.copy(_touchInput);
    if (_pressedKeys.contains(LogicalKeyboardKey.keyW) ||
        _pressedKeys.contains(LogicalKeyboardKey.arrowUp)) {
      v.y -= 1;
    }
    if (_pressedKeys.contains(LogicalKeyboardKey.keyS) ||
        _pressedKeys.contains(LogicalKeyboardKey.arrowDown)) {
      v.y += 1;
    }
    if (_pressedKeys.contains(LogicalKeyboardKey.keyA) ||
        _pressedKeys.contains(LogicalKeyboardKey.arrowLeft)) {
      v.x -= 1;
    }
    if (_pressedKeys.contains(LogicalKeyboardKey.keyD) ||
        _pressedKeys.contains(LogicalKeyboardKey.arrowRight)) {
      v.x += 1;
    }
    return v;
  }

  void setTouchDirection(Offset normalizedDelta) {
    _touchInput.setValues(normalizedDelta.dx, normalizedDelta.dy);
  }

  Vector2 _safeDirection(Vector2 from, Vector2 to, Vector2 fallback) {
    final diff = to - from;
    if (diff.length2 > 0.0001) return diff.normalized();
    if (fallback.length2 > 0.0001) return fallback.normalized();
    return Vector2(1, 0);
  }

  @override
  Color backgroundColor() => arena.bgColor;

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    await images.loadAll([
      'hero_kael.png',
      'hero_lyra.png',
      'hero_vex.png',
      'enemy_slime.png',
      'enemy_bat.png',
      'enemy_skeleton.png',
      'enemy_goblin.png',
      'enemy_mage.png',
      'enemy_golem.png',
      'enemy_miniboss.png',
      'enemy_boss.png',
      'enemy_glacial_boss.png',
      'enemy_ascended_boss.png',
      'xp_gem_small.png',
      'xp_gem_medium.png',
      'xp_gem_large.png',
      'gold_coin.png',
      'heart_pickup.png',
      'magnet_pickup.png',
      'chest.png',
      'proj_ember.png',
      'proj_orbital.png',
      'proj_kunai.png',
      'proj_enemy_orb.png',
      'damage_font.png',
      arena.tileAsset,
      arena.altTileAsset,
    ]);

    final mut = dailyMutator;
    build = PlayerBuild(
      hero: hero,
      metaMaxHpBonus: saveManager.bonusMaxHp,
      metaDamageBonus: saveManager.bonusDamageMult + (mut?.playerDamageMultBonus ?? 0),
      metaSpeedBonus: saveManager.bonusSpeedMult + (mut?.playerMoveSpeedBonus ?? 0),
      metaHpRegenBonus: saveManager.bonusHpRegen,
      metaDamageReduction: saveManager.bonusDamageReduction,
      metaCooldownReduction:
          saveManager.bonusCooldownReduction + (mut?.playerCooldownReduction ?? 0),
      metaCritChanceBonus:
          saveManager.bonusCritChance + (mut?.playerCritChanceBonus ?? 0),
      metaCritDamageBonus:
          saveManager.bonusCritDamage + (mut?.playerCritDamageBonus ?? 0),
      metaPickupRadiusMult: saveManager.bonusPickupRadiusMult,
      maxHpMultiplier: mut?.playerMaxHpMult ?? 1.0,
    );
    waveDirector = WaveDirector(
      arenaDifficulty: arena.difficultyMultiplier * (mut?.enemyHpMult ?? 1.0),
      targetDurationSeconds: arena.durationSeconds,
      finalBossKind: arena.finalBossKind,
      nightmareMode: nightmareMode,
    );
    hp = build.maxHp;
    remainingRevives = saveManager.bonusRevives;

    world.add(ArenaBackground(arena: arena));
    pickupLayer = PickupLayer();
    player = PlayerComponent(spriteAsset: hero.spriteAsset);
    orbitalRing = OrbitalRingComponent();
    damageNumbers = DamageNumberLayer();
    world.add(pickupLayer);
    world.add(player);
    world.add(orbitalRing);
    world.add(damageNumbers);

    camera.viewfinder.anchor = Anchor.center;
    _camPos.setFrom(player.position);
    camera.viewfinder.position = _camPos.clone();

    // Immediate opening skirmish wave for snappy first-second action
    final initScale = arena.difficultyMultiplier *
        (nightmareMode ? 1.5 : 1.0) *
        (mut?.enemyHpMult ?? 1.0);
    for (int i = 0; i < (nightmareMode ? 6 : 4); i++) {
      _spawnEnemy(i.isEven ? EnemyKind.slime : EnemyKind.bat, initScale);
    }

    final mins = arena.durationMinutes.toString().padLeft(2, '0');
    final modePrefix = mut != null
        ? 'DAILY TRIAL (${mut.name.of(saveManager.storyLanguage)}) • '
        : (nightmareMode ? 'NIGHTMARE • ' : '');
    showBanner('${modePrefix}SURVIVE $mins:00 — ${arena.name.toUpperCase()}', duration: 2.8);
    showDialogue(
      buildRunStartCue(
        heroId: hero.id,
        heroName: hero.name,
        heroSprite: hero.spriteAsset,
        heroColor: hero.accentColor,
        arenaId: arena.id,
        lang: saveManager.storyLanguage,
        nightmare: nightmareMode,
      ),
      duration: 4.2,
    );
    AudioManager.instance.startBgm();
    if (saveManager.startsAtLevelTwo) {
      // VIP 5 Ember Sovereign exclusive perk: begin run with an instant Level-Up choice!
      grantXp(xpToNext);
    }
    _syncHud();
  }

  @override
  KeyEventResult onKeyEvent(
    KeyEvent event,
    Set<LogicalKeyboardKey> keysPressed,
  ) {
    _pressedKeys
      ..clear()
      ..addAll(keysPressed);
    if (event is KeyDownEvent && event.logicalKey == LogicalKeyboardKey.escape) {
      if (!overlays.isActive('levelUp') &&
          !overlays.isActive('chest') &&
          !overlays.isActive('result')) {
        togglePause();
      }
      return KeyEventResult.handled;
    }
    return KeyEventResult.handled;
  }

  void showBanner(String message, {double duration = 2.6}) {
    _bannerText = message;
    _bannerTimer = duration;
    _syncHud();
  }

  void showDialogue(DialogueCue cue, {double duration = 4.2}) {
    _activeDialogue = cue;
    _dialogueTimer = duration;
    _syncHud();
  }

  void triggerShake(double intensity, double duration) {
    if (lowGraphicsMode) return;
    _shakeIntensity = max(_shakeIntensity, intensity);
    _shakeTimer = max(_shakeTimer, duration);
  }

  /// Safely pauses gameplay & BGM when the Android app goes to background.
  void pauseForBackground() {
    AudioManager.instance.pauseBgm();
    _touchInput.setZero();
    _pressedKeys.clear();
    if (!runEnded &&
        !paused &&
        !overlays.isActive('levelUp') &&
        !overlays.isActive('chest') &&
        !overlays.isActive('result')) {
      pauseEngine();
      overlays.add('pause');
    }
  }

  void togglePause() {
    if (runEnded) return;
    if (paused) {
      overlays.remove('pause');
      resumeEngine();
      AudioManager.instance.resumeBgm();
    } else {
      pauseEngine();
      AudioManager.instance.pauseBgm();
      overlays.add('pause');
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (runEnded) return;
    if (dt > 0.0005 && dt < 0.5) {
      final instFps = 1.0 / dt;
      _fpsEma = _fpsEma * 0.90 + instFps * 0.10;
    }
    final clampedDt = dt.clamp(0.0, 0.05);

    elapsedSeconds += clampedDt;

    // Passive HP regeneration
    if (build.hpRegenPerSecond > 0 && hp < build.maxHp) {
      hp = min(build.maxHp, hp + build.hpRegenPerSecond * clampedDt);
    }

    // Smooth camera tracking + screen shake (must use setter in Flame 1.38+)
    _camPos.lerp(player.position, min(1.0, clampedDt * 10.0));
    _shakeOffset.setZero();
    if (_shakeTimer > 0) {
      _shakeTimer -= clampedDt;
      if (!lowGraphicsMode) {
        _shakeOffset.setValues(
          (_rng.nextDouble() - 0.5) * 2 * _shakeIntensity,
          (_rng.nextDouble() - 0.5) * 2 * _shakeIntensity,
        );
      }
      if (_shakeTimer <= 0) _shakeIntensity = 0;
    }
    final camX = _camPos.x + _shakeOffset.x;
    final camY = _camPos.y + _shakeOffset.y;
    camera.viewfinder.position = Vector2(camX, camY);

    // Update cached viewport frustum bounds once per frame for O(1) culling
    final viewSize = camera.viewport.virtualSize;
    final halfW = (viewSize.x > 10 ? viewSize.x : 450.0) * 0.56;
    final halfH = (viewSize.y > 10 ? viewSize.y : 800.0) * 0.56;
    _viewMinX = camX - halfW;
    _viewMaxX = camX + halfW;
    _viewMinY = camY - halfH;
    _viewMaxY = camY + halfH;

    if (_bannerTimer > 0) {
      _bannerTimer -= clampedDt;
      if (_bannerTimer <= 0) {
        _bannerText = null;
      }
    }
    if (_dialogueTimer > 0) {
      _dialogueTimer -= clampedDt;
      if (_dialogueTimer <= 0) {
        _activeDialogue = null;
      }
    }
    if (_comboTimer > 0) {
      _comboTimer -= clampedDt;
      if (_comboTimer <= 0) {
        killCombo = 0;
      }
    }
    if (feverTimer > 0) {
      feverTimer = max(0.0, feverTimer - clampedDt);
    }

    // Prune dead references cleanly and rebuild O(1) spatial hash grid once per frame
    activeEnemies.removeWhere((e) => !e.isMounted || e.isDead);
    spatialGrid.rebuild(activeEnemies);

    // Wave spawning & boss milestones
    _updateSpawning(clampedDt);

    // Active auto-attacking weapons
    _updateWeapons(clampedDt);

    // Throttled HUD sync (~6.5 Hz to minimize Flutter overlay rebuilds on mobile)
    _hudSyncTimer += clampedDt;
    if (_hudSyncTimer >= 0.15) {
      _hudSyncTimer = 0;
      _syncHud();
    }
  }

  void _updateSpawning(double dt) {
    final milestone = waveDirector.pollMilestoneSpawn(elapsedSeconds);
    final plan = waveDirector.planForTime(elapsedSeconds);
    final swarmMult = dailyMutator?.swarmCapMult ?? 1.0;
    final baseCap = (plan.maxActiveEnemies * swarmMult).round();
    final maxEnemies = lowGraphicsMode ? (baseCap * 0.8).round() : baseCap;

    if (milestone != null) {
      _spawnEnemy(milestone, plan.hpScale);
      AudioManager.instance.playSfx('boss_warn', volume: 0.6, throttleMs: 500);
      triggerShake(7.0, 0.45);
      final def = kEnemies[milestone]!;
      if (def.isBoss) {
        showBanner('${def.name.toUpperCase()} AWAKENS!', duration: 3.5);
        showDialogue(
          buildFinalBossCue(bossKind: milestone, lang: saveManager.storyLanguage),
          duration: 5.0,
        );
      } else {
        _miniBossCount += 1;
        showBanner('ELITE MINI-BOSS APPROACHES!', duration: 3.0);
        showDialogue(
          buildMiniBossCue(index: _miniBossCount, lang: saveManager.storyLanguage),
          duration: 4.5,
        );
      }
    }

    _spawnTimer -= dt;
    if (_spawnTimer <= 0 && activeEnemies.length < maxEnemies) {
      _spawnTimer = plan.spawnInterval / swarmMult;
      final batch = elapsedSeconds > 120 ? 2 : 1;
      for (int i = 0; i < batch; i++) {
        if (activeEnemies.length >= maxEnemies) break;
        final kind = waveDirector.pickEnemy(elapsedSeconds, _rng);
        _spawnEnemy(kind, plan.hpScale);
      }
    }
  }

  Vector2 _randomRingPosition(double minDist, double maxDist) {
    final angle = _rng.nextDouble() * pi * 2;
    final dist = minDist + _rng.nextDouble() * (maxDist - minDist);
    return Vector2(
      player.position.x + cos(angle) * dist,
      player.position.y + sin(angle) * dist,
    );
  }

  void _spawnEnemy(EnemyKind kind, double hpScale) {
    final def = kEnemies[kind]!;
    final pos = _randomRingPosition(280, 390);
    final enemy = EnemyComponent(position: pos, def: def, hpScale: hpScale);
    activeEnemies.add(enemy);
    world.add(enemy);
  }

  void repositionFarEnemy(EnemyComponent enemy) {
    enemy.position.setFrom(_randomRingPosition(290, 380));
  }

  EnemyComponent? _nearestEnemy({double maxRange = 460}) {
    return spatialGrid.findNearest(player.position, maxRange);
  }

  void _updateWeapons(double dt) {
    for (final entry in build.weaponLevels.entries) {
      final id = entry.key;
      final lvl = entry.value;
      if (id == WeaponId.orbitalRunes || lvl <= 0) continue;

      final evolved = build.isEvolved(id);
      final def = kWeapons[id]!;
      final remaining = (_weaponTimers[id] ?? 0.15) - dt;
      if (remaining > 0) {
        _weaponTimers[id] = remaining;
        continue;
      }

      double cd = def.baseCooldown * build.cooldownMultiplier;
      if (evolved) cd *= 0.72;
      if (isFeverActive) cd *= 0.75;
      _weaponTimers[id] = cd;

      switch (id) {
        case WeaponId.emberBolt:
          _fireEmberBolt(lvl, evolved);
        case WeaponId.arcLightning:
          _fireArcLightning(lvl, evolved);
        case WeaponId.frostNova:
          _fireFrostNova(lvl, evolved);
        case WeaponId.shadowKunai:
          _fireShadowKunai(lvl, evolved);
        case WeaponId.holyGround:
          _fireHolyGround(lvl, evolved);
        case WeaponId.orbitalRunes:
          break;
      }
    }
  }

  void _fireEmberBolt(int lvl, bool evolved) {
    final target = _nearestEnemy(maxRange: 440);
    final baseDir = target != null
        ? _safeDirection(player.position, target.position, player.facingDir)
        : _safeDirection(Vector2.zero(), player.facingDir, Vector2(1, 0));

    final count = evolved ? 5 : min(4, 1 + (lvl ~/ 2));
    final rawDamage = evolved ? 44.0 : (22.0 + (lvl - 1) * 6.5);
    final speed = evolved ? 370.0 : 300.0;

    for (int i = 0; i < count; i++) {
      final spread = (i - (count - 1) / 2.0) * 0.16;
      final dir = Vector2(
        baseDir.x * cos(spread) - baseDir.y * sin(spread),
        baseDir.x * sin(spread) + baseDir.y * cos(spread),
      );
      world.add(
        ProjectileComponent(
          position: player.position.clone(),
          velocity: dir * speed,
          damage: rawDamage,
          isPlayerProjectile: true,
          spriteAsset: 'proj_ember.png',
          hitRadius: evolved ? 14 : 11,
          remainingPierce: evolved ? 3 : 1,
          explosive: evolved,
          damageStyle: DamageStyle.fire,
        ),
      );
    }
    AudioManager.instance.playSfx('shoot', volume: 0.28, throttleMs: 130);
  }

  void _fireShadowKunai(int lvl, bool evolved) {
    final baseDir = _safeDirection(Vector2.zero(), player.facingDir, Vector2(1, 0));
    final count = evolved ? 5 : (1 + lvl);
    final rawDamage = evolved ? 42.0 : (24.0 + (lvl - 1) * 5.5);

    for (int i = 0; i < count; i++) {
      final spread = (i - (count - 1) / 2.0) * (evolved ? 0.14 : 0.11);
      final dir = Vector2(
        baseDir.x * cos(spread) - baseDir.y * sin(spread),
        baseDir.x * sin(spread) + baseDir.y * cos(spread),
      );
      world.add(
        ProjectileComponent(
          position: player.position.clone(),
          velocity: dir * 420,
          damage: rawDamage,
          isPlayerProjectile: true,
          spriteAsset: 'proj_kunai.png',
          hitRadius: 10,
          remainingPierce: evolved ? 5 : (2 + lvl ~/ 2),
          lifetime: 1.5,
          damageStyle: DamageStyle.arcane,
        ),
      );
    }
    AudioManager.instance.playSfx('shoot', volume: 0.25, throttleMs: 130);
  }

  void _fireArcLightning(int lvl, bool evolved) {
    _lightningScratch.clear();
    const rangeSq = 340.0 * 340.0;
    spatialGrid.queryRadius(player.position, 340.0, (e) {
      if (e.position.distanceToSquared(player.position) <= rangeSq) {
        _lightningScratch.add(e);
      }
    });
    if (_lightningScratch.isEmpty) return;

    _lightningScratch.shuffle(_rng);
    final strikes = evolved ? 6 : (1 + lvl);
    final rawDamage = evolved ? 68.0 : (32.0 + (lvl - 1) * 9.0);
    final count = min(strikes, _lightningScratch.length);

    for (int i = 0; i < count; i++) {
      final enemy = _lightningScratch[i];
      if (enemy.isDead || !enemy.isMounted) continue;
      world.add(LightningBoltEffect(targetPosition: enemy.position.clone(), evolved: evolved));
      hitEnemy(enemy, rawDamage, knockbackForce: 20, style: DamageStyle.lightning);
      enemy.applyStun(evolved ? 0.75 : 0.35);
      if (evolved) {
        damageEnemiesInRadius(
          enemy.position,
          55,
          rawDamage * 0.55,
          knockback: 35,
          style: DamageStyle.lightning,
        );
      }
    }
    _lightningScratch.clear();
    AudioManager.instance.playSfx('lightning', volume: 0.36, throttleMs: 180);
  }

  void _fireFrostNova(int lvl, bool evolved) {
    final radius = evolved ? 175.0 : (92.0 + (lvl - 1) * 16.0);
    final rSq = radius * radius;
    final rawDamage = evolved ? 52.0 : (22.0 + (lvl - 1) * 7.0);
    final chillDur = evolved ? 3.5 : (1.6 + lvl * 0.25);

    world.add(FrostNovaEffect(position: player.position.clone(), maxRadius: radius, evolved: evolved));
    _aoeScratch.clear();
    spatialGrid.queryRadius(player.position, radius, (e) {
      if (e.position.distanceToSquared(player.position) <= rSq) {
        _aoeScratch.add(e);
      }
    });
    for (int i = 0; i < _aoeScratch.length; i++) {
      final e = _aoeScratch[i];
      if (e.isDead || !e.isMounted) continue;
      final kb = _safeDirection(player.position, e.position, Vector2(1, 0));
      hitEnemy(
        e,
        rawDamage,
        knockbackDir: kb,
        knockbackForce: evolved ? 130 : 85,
        style: DamageStyle.frost,
      );
      e.applyChill(chillDur);
      if (evolved) e.applyStun(0.65);
    }
    _aoeScratch.clear();
    AudioManager.instance.playSfx('frost', volume: 0.38, throttleMs: 240);
  }

  void _fireHolyGround(int lvl, bool evolved) {
    final zones = evolved ? 2 : 1;
    final radius = evolved ? 90.0 : (54.0 + (lvl - 1) * 8.5);
    final tickDmg = evolved ? 28.0 : (13.0 + (lvl - 1) * 4.0);

    for (int i = 0; i < zones; i++) {
      final target = _nearestEnemy(maxRange: 250);
      final pos = (i == 0 && target != null)
          ? target.position.clone()
          : player.position +
              Vector2((_rng.nextDouble() - 0.5) * 150, (_rng.nextDouble() - 0.5) * 150);
      world.add(
        HolyGroundZone(
          position: pos,
          radius: radius,
          tickDamage: tickDmg,
          evolved: evolved,
        ),
      );
    }
  }

  void fireEnemySpread(Vector2 origin, Vector2 dir, int count, double damage) {
    final safeDir = _safeDirection(Vector2.zero(), dir, Vector2(1, 0));
    for (int i = 0; i < count; i++) {
      final spread = (i - (count - 1) / 2.0) * 0.26;
      final v = Vector2(
        safeDir.x * cos(spread) - safeDir.y * sin(spread),
        safeDir.x * sin(spread) + safeDir.y * cos(spread),
      );
      world.add(
        ProjectileComponent(
          position: origin.clone(),
          velocity: v * 175,
          damage: damage,
          isPlayerProjectile: false,
          spriteAsset: 'proj_enemy_orb.png',
          hitRadius: 8,
          lifetime: 3.0,
        ),
      );
    }
  }

  void fireBossRing(Vector2 origin, double damage) {
    const bullets = 10;
    final offset = _rng.nextDouble() * pi * 2;
    for (int i = 0; i < bullets; i++) {
      final a = offset + (pi * 2 / bullets) * i;
      world.add(
        ProjectileComponent(
          position: origin.clone(),
          velocity: Vector2(cos(a), sin(a)) * 165,
          damage: damage,
          isPlayerProjectile: false,
          spriteAsset: 'proj_enemy_orb.png',
          hitRadius: 9,
          lifetime: 3.4,
        ),
      );
    }
  }

  void hitEnemy(
    EnemyComponent enemy,
    double rawDamage, {
    Vector2? knockbackDir,
    double knockbackForce = 70,
    DamageStyle style = DamageStyle.normal,
  }) {
    if (enemy.isDead || !enemy.isMounted) return;
    final rolled = build.rollDamage(rawDamage, _rng);
    final hitPos = enemy.position;
    enemy.applyHit(
      damage: rolled.damage,
      knockbackDir: knockbackDir,
      knockbackForce: knockbackForce,
    );

    if (rolled.isCrit) {
      AudioManager.instance.playSfx('crit', volume: 0.34, throttleMs: 110);
    } else {
      AudioManager.instance.playSfx('hit', volume: 0.22, throttleMs: 95);
    }

    damageNumbers.spawn(
      position: hitPos,
      text: '${rolled.damage.round()}${rolled.isCrit ? "!" : ""}',
      style: rolled.isCrit ? DamageStyle.crit : style,
    );
  }

  void damageEnemiesInRadius(
    Vector2 center,
    double radius,
    double rawDamage, {
    double knockback = 60,
    DamageStyle style = DamageStyle.normal,
  }) {
    final rSq = radius * radius;
    _aoeScratch.clear();
    spatialGrid.queryRadius(center, radius, (e) {
      if (e.position.distanceToSquared(center) <= rSq) {
        _aoeScratch.add(e);
      }
    });
    for (int i = 0; i < _aoeScratch.length; i++) {
      final e = _aoeScratch[i];
      if (e.isDead || !e.isMounted) continue;
      final norm = _safeDirection(center, e.position, Vector2(1, 0));
      hitEnemy(
        e,
        rawDamage,
        knockbackDir: norm,
        knockbackForce: knockback,
        style: style,
      );
    }
    _aoeScratch.clear();
  }

  void spawnExplosion(Vector2 position) {
    if (lowGraphicsMode || PixelParticleBurst.activeCount >= 10) return;
    world.add(
      PixelParticleBurst(
        position: position.clone(),
        primaryColor: const Color(0xFFF67E24),
        secondaryColor: const Color(0xFFFFD444),
        count: 8,
        speed: 140,
      ),
    );
  }

  void onEnemyKilled(EnemyComponent enemy) {
    kills += 1;
    killCombo += 1;
    _comboTimer = 3.2;
    if (killCombo > maxKillCombo) {
      maxKillCombo = killCombo;
    }
    if (killCombo > 0 && killCombo % 40 == 0) {
      feverTimer = 8.0;
      AudioManager.instance.playSfx('level_up', volume: 0.52, throttleMs: 250);
      showBanner('EMBER FEVER! +ATK SPD & +50% GOLD/XP (8s)', duration: 2.5);
      triggerShake(4.5, 0.25);
    }

    final kindName = enemy.def.kind.name;
    _sessionDiscoveredEnemies.add(kindName);
    // Update in-memory only during combat; flush to SharedPreferences disk in persistRunProgress()
    saveManager.discoveredEnemies.add(kindName);
    if ((!lowGraphicsMode || enemy.def.isBoss || enemy.def.isMiniBoss) &&
        PixelParticleBurst.activeCount < 10) {
      world.add(
        PixelParticleBurst(
          position: enemy.position.clone(),
          primaryColor: enemy.def.isBoss
              ? const Color(0xFFFF3855)
              : const Color(0xFFF67E24),
          secondaryColor: const Color(0xFFFFD444),
          count: enemy.def.isBoss ? 10 : (enemy.def.isMiniBoss ? 8 : 5),
          speed: enemy.def.isBoss ? 185 : 105,
        ),
      );
    }

    if (enemy.def.isMiniBoss) {
      _spawnPickup(enemy.position.clone(), PickupKind.chest, value: 1);
      _spawnPickup(enemy.position + Vector2(16, 0), PickupKind.gold, value: 25);
      triggerShake(6.0, 0.3);
      return;
    }

    if (enemy.def.isBoss) {
      _spawnPickup(enemy.position.clone(), PickupKind.gold, value: 120);
      triggerShake(10.0, 0.6);
      if (!victoryAchieved) {
        victoryAchieved = true;
        _triggerVictory();
      } else {
        // Endless mode boss drops a chest!
        _spawnPickup(enemy.position + Vector2(-14, 0), PickupKind.chest, value: 1);
      }
      return;
    }

    // Standard drops
    final gemKind = enemy.def.xpValue >= 20
        ? PickupKind.xpLarge
        : (enemy.def.xpValue >= 10 ? PickupKind.xpMedium : PickupKind.xpSmall);
    _spawnPickup(enemy.position.clone(), gemKind, value: enemy.def.xpValue);

    if (_rng.nextDouble() < enemy.def.goldDropChance) {
      _spawnPickup(
        enemy.position + Vector2((_rng.nextDouble() - 0.5) * 18, 6),
        PickupKind.gold,
        value: 5 + _rng.nextInt(6),
      );
    } else if (_rng.nextDouble() < 0.015) {
      _spawnPickup(enemy.position.clone(), PickupKind.heart, value: 30);
    } else if (_rng.nextDouble() < 0.008) {
      _spawnPickup(enemy.position.clone(), PickupKind.magnet, value: 1);
    }
  }

  void _spawnPickup(Vector2 pos, PickupKind kind, {required int value}) {
    pickupLayer.spawn(pos.x, pos.y, kind, value: value);
  }

  void collectPickup(PickupComponent pickup) {
    collectPickupData(pickup.kind, pickup.value);
  }

  void collectPickupData(PickupKind kind, int value) {
    final feverMult = isFeverActive ? 1.50 : 1.0;
    switch (kind) {
      case PickupKind.xpSmall:
      case PickupKind.xpMedium:
      case PickupKind.xpLarge:
        AudioManager.instance.playSfx('xp', volume: 0.25, throttleMs: 100);
        final xpMult = (saveManager.bonusXpMult + (dailyMutator?.xpMultBonus ?? 0)) * feverMult;
        grantXp(value * xpMult);
      case PickupKind.gold:
        final goldMult = (saveManager.bonusGoldMult + (dailyMutator?.goldMultBonus ?? 0)) * feverMult;
        final amount = (value *
                goldMult *
                arena.goldMultiplier *
                _nightmareGoldMult)
            .round();
        runGold += max(1, amount);
        AudioManager.instance.playSfx('coin', volume: 0.30, throttleMs: 110);
        damageNumbers.spawn(
          position: player.position,
          text: '+${max(1, amount)}g',
          style: DamageStyle.gold,
        );
      case PickupKind.heart:
        hp = min(build.maxHp, hp + value);
        AudioManager.instance.playSfx('xp', volume: 0.35);
        damageNumbers.spawn(
          position: player.position,
          text: '+$value HP',
          style: DamageStyle.heal,
          ignoreSetting: true,
        );
      case PickupKind.magnet:
        AudioManager.instance.playSfx('level_up', volume: 0.35);
        showBanner('ARCANE MAGNET ACTIVATED!', duration: 1.8);
        pickupLayer.magnetizeAll();
      case PickupKind.chest:
        _openTreasureChest();
    }
    _syncHud();
  }

  void grantXp(double amount) {
    xp += amount;
    _checkLevelUp();
  }

  void _checkLevelUp() {
    if (runEnded ||
        overlays.isActive('levelUp') ||
        overlays.isActive('chest') ||
        overlays.isActive('result')) {
      return;
    }
    if (xp >= xpToNext) {
      xp -= xpToNext;
      level += 1;
      xpToNext = (xpToNext * 1.24 + 14).roundToDouble();
      AudioManager.instance.playSfx('level_up', volume: 0.45, throttleMs: 150);
      world.add(
        PixelParticleBurst(
          position: player.position.clone(),
          primaryColor: const Color(0xFF5CE1E6),
          secondaryColor: const Color(0xFFFFD444),
          count: 14,
          speed: 140,
        ),
      );
      pendingChoices = build.generateChoices(_rng, count: 3);
      pauseEngine();
      overlays.add('levelUp');
      _syncHud();
    }
  }

  void selectUpgrade(UpgradeOption option) {
    AudioManager.instance.playSfx('click', volume: 0.35);
    final heal = build.applyUpgrade(option);
    if (option.kind == UpgradeOptionKind.healGold) {
      runGold += 25;
    }
    if (heal > 0) {
      hp = min(build.maxHp, hp + heal);
    }
    if (option.kind == UpgradeOptionKind.evolution) {
      _runEvolutions += 1;
      if (option.weaponId != null) {
        saveManager.recordUnlockedEvolution(option.weaponId!.name);
      }
      showBanner('EVOLVED: ${option.title.toUpperCase()}!', duration: 2.6);
      showDialogue(
        buildEvolutionCue(
          heroName: hero.name,
          heroSprite: hero.spriteAsset,
          heroColor: hero.accentColor,
          evolvedWeaponName: option.title,
          lang: saveManager.storyLanguage,
        ),
        duration: 4.0,
      );
      triggerShake(5.0, 0.28);
    }
    overlays.remove('levelUp');

    // Immediately chain another level-up if accumulated XP overflows multiple levels
    if (xp >= xpToNext) {
      _checkLevelUp();
    } else {
      resumeEngine();
      _syncHud();
    }
  }

  void _openTreasureChest() {
    AudioManager.instance.playSfx('chest', volume: 0.5);
    final count = _rng.nextDouble() < 0.35 ? 3 : 2;
    chestRewards = [];
    for (int i = 0; i < count; i++) {
      final pick = build.generateChoices(_rng, count: 1).first;
      final heal = build.applyUpgrade(pick);
      if (pick.kind == UpgradeOptionKind.evolution && pick.weaponId != null) {
        _runEvolutions += 1;
        saveManager.recordUnlockedEvolution(pick.weaponId!.name);
      }
      if (pick.kind == UpgradeOptionKind.healGold) runGold += 25;
      if (heal > 0) hp = min(build.maxHp, hp + heal);
      chestRewards.add(pick);
    }
    runGold += (35 * _nightmareGoldMult).round();
    pauseEngine();
    overlays.add('chest');
    _syncHud();
  }

  void closeChestOverlay() {
    AudioManager.instance.playSfx('click', volume: 0.35);
    overlays.remove('chest');
    if (xp >= xpToNext) {
      _checkLevelUp();
    } else {
      resumeEngine();
      _syncHud();
    }
  }

  void damagePlayer(double amount) {
    if (runEnded || player.invulnTimer > 0) return;
    final mitigated = max(1.0, amount * (1.0 - build.damageReduction));
    hp -= mitigated;
    player.invulnTimer = 0.55;
    AudioManager.instance.playSfx('hurt', volume: 0.45, throttleMs: 120);
    triggerShake(5.5, 0.22);

    damageNumbers.spawn(
      position: player.position,
      text: '-${mitigated.round()}',
      style: DamageStyle.playerHurt,
      ignoreSetting: true,
    );

    if (hp <= 0) {
      if (remainingRevives > 0) {
        remainingRevives -= 1;
        hp = build.maxHp * 0.6;
        player.invulnTimer = 2.2;
        AudioManager.instance.playSfx('level_up', volume: 0.55);
        showBanner('SECOND WIND REVIVE!', duration: 2.5);
        triggerShake(8.0, 0.4);
        damageEnemiesInRadius(
          player.position,
          220,
          80,
          knockback: 220,
          style: DamageStyle.holy,
        );
      } else {
        hp = 0;
        _triggerGameOver();
      }
    }
    _syncHud();
  }

  void _triggerVictory() {
    AudioManager.instance.playSfx('victory', volume: 0.55);
    runGold += (120 * arena.goldMultiplier * _nightmareGoldMult).round();
    persistRunProgress(victory: true);
    pauseEngine();
    overlays.add('result');
    _syncHud();
  }

  void continueEndlessMode() {
    AudioManager.instance.playSfx('click', volume: 0.4);
    waveDirector.endlessMode = true;
    hp = build.maxHp;
    overlays.remove('result');
    showBanner('ENDLESS MODE — PUSH YOUR LIMIT!', duration: 2.8);
    resumeEngine();
    AudioManager.instance.resumeBgm();
    _syncHud();
  }

  void _triggerGameOver() {
    runEnded = true;
    AudioManager.instance.stopBgm();
    AudioManager.instance.playSfx('game_over', volume: 0.5);
    persistRunProgress(victory: victoryAchieved);
    pauseEngine();
    overlays.add('result');
    _syncHud();
  }

  /// Delta-based persistence: safe to call on Victory, Pause Exit, and Endless Game Over without double-counting!
  void persistRunProgress({required bool victory}) {
    final deltaGold = max(0, runGold - _persistedGold);
    final deltaKills = max(0, kills - _persistedKills);
    final totalSecs = elapsedSeconds.round();
    final deltaSecs = max(0, totalSecs - _persistedSurviveSeconds);
    final deltaEvos = max(0, _runEvolutions - _persistedEvolutions);
    final recordVictory = victory && !_persistedVictory;

    _persistedGold = runGold;
    _persistedKills = kills;
    _persistedSurviveSeconds = totalSecs;
    _persistedEvolutions = _runEvolutions;
    if (recordVictory) _persistedVictory = true;

    saveManager.recordRunResult(
      earnedGold: deltaGold,
      survivalSeconds: totalSecs,
      kills: deltaKills,
      levelReached: level,
      victory: recordVictory,
    );
    saveManager
        .recordRetentionRunProgress(
          deltaKills: deltaKills,
          deltaGold: deltaGold,
          deltaSurvivalSeconds: deltaSecs,
          levelReached: level,
          maxCombo: maxKillCombo,
          deltaEvolutions: deltaEvos,
          victory: recordVictory,
        )
        .then((earned) {
          lastEarnedPassXp += earned;
        });

    if (_sessionDiscoveredEnemies.isNotEmpty) {
      saveManager.recordDiscoveredEnemies(_sessionDiscoveredEnemies);
    }
    if (recordVictory) {
      saveManager.markActCompleted(arena.id);
      if (nightmareMode) {
        saveManager.markNightmareActCompleted(arena.id);
      }
      if (dailyMutator != null && !saveManager.isDailyTrialClearedToday()) {
        dailyTrialBonusAwarded = true;
        saveManager.recordDailyTrialVictory();
      }
    }
  }

  void _syncHud() {
    EnemyComponent? activeBoss;
    for (final e in activeEnemies) {
      if (!e.isDead && (e.def.isBoss || e.def.isMiniBoss)) {
        activeBoss = e;
        if (e.def.isBoss) break;
      }
    }

    hudNotifier.value = HudSnapshot(
      hp: hp.clamp(0, build.maxHp),
      maxHp: build.maxHp,
      level: level,
      xp: xp,
      xpToNext: xpToNext,
      kills: kills,
      gold: runGold,
      elapsedSeconds: elapsedSeconds,
      endlessMode: waveDirector.endlessMode,
      bossName: activeBoss?.def.name,
      bossHpPct: activeBoss != null ? (activeBoss.hp / activeBoss.maxHp).clamp(0.0, 1.0) : 0,
      bannerText: _bannerText,
      activeDialogue: _activeDialogue,
      lowHp: hp / build.maxHp <= 0.30,
      killCombo: killCombo,
      feverTimer: feverTimer,
      mutatorName: dailyMutator?.name.of(saveManager.storyLanguage),
      fps: _fpsEma.round().clamp(1, 120),
    );
  }

  @override
  void onRemove() {
    hudNotifier.dispose();
    super.onRemove();
  }
}
