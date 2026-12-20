import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/achievements_data.dart';
import '../data/retention_data.dart';
import '../data/rpg_shop_data.dart';
import 'iap_service.dart';

enum MetaUpgradeId {
  maxHp,
  attackPower,
  moveSpeed,
  xpGain,
  goldGreed,
  revival,
}

class MetaUpgradeDef {
  final MetaUpgradeId id;
  final String name;
  final String description;
  final int maxRank;
  final int baseCost;
  final int costStep;

  const MetaUpgradeDef({
    required this.id,
    required this.name,
    required this.description,
    required this.maxRank,
    required this.baseCost,
    required this.costStep,
  });

  int costForRank(int currentRank) => baseCost + currentRank * costStep;
}

const List<MetaUpgradeDef> kMetaUpgrades = [
  MetaUpgradeDef(
    id: MetaUpgradeId.maxHp,
    name: 'Iron Vitality',
    description: '+15 Base Max HP per rank',
    maxRank: 5,
    baseCost: 60,
    costStep: 50,
  ),
  MetaUpgradeDef(
    id: MetaUpgradeId.attackPower,
    name: 'Ember Might',
    description: '+8% Base Damage per rank',
    maxRank: 5,
    baseCost: 80,
    costStep: 70,
  ),
  MetaUpgradeDef(
    id: MetaUpgradeId.moveSpeed,
    name: 'Shadow Stride',
    description: '+5% Move Speed per rank',
    maxRank: 5,
    baseCost: 65,
    costStep: 55,
  ),
  MetaUpgradeDef(
    id: MetaUpgradeId.xpGain,
    name: 'Arcane Wisdom',
    description: '+10% XP Gain per rank',
    maxRank: 5,
    baseCost: 75,
    costStep: 65,
  ),
  MetaUpgradeDef(
    id: MetaUpgradeId.goldGreed,
    name: 'Gilded Greed',
    description: '+15% Gold Earned per rank',
    maxRank: 5,
    baseCost: 70,
    costStep: 60,
  ),
  MetaUpgradeDef(
    id: MetaUpgradeId.revival,
    name: 'Second Wind',
    description: 'Revive once per run with 60% HP & shockwave',
    maxRank: 1,
    baseCost: 350,
    costStep: 0,
  ),
];

class SaveManager extends ChangeNotifier {
  SharedPreferences? _prefs;

  int gold = 0;
  String selectedHeroId = 'kael';
  String selectedArenaId = 'crypt';
  bool selectedNightmare = false;
  Set<String> unlockedHeroes = {'kael'};
  Set<String> unlockedArenas = {'crypt'};
  Map<MetaUpgradeId, int> metaRanks = {
    for (final id in MetaUpgradeId.values) id: 0,
  };

  bool bgmEnabled = true;
  bool sfxEnabled = true;
  bool lowGraphicsMode = false;
  bool showDamageNumbers = true;
  bool showFps = kEnableIapSandbox;

  // Story, Chronicle, Nightmare & Achievements state
  String storyLanguage = 'id'; // 'id' or 'en'
  bool prologueSeen = false;
  Set<String> seenBriefings = {};
  Set<String> completedActs = {};
  Set<String> nightmareCompletedActs = {};
  Set<String> discoveredEnemies = {};
  Set<String> unlockedEvolutions = {};
  Set<String> claimedAchievements = {};

  // Premium RPG Equipment & VIP Level state (v1.4.0)
  Set<String> ownedRpgItems = {};
  Set<String> equippedRpgItems = {};
  int vipPoints = 0;
  int purchasedVipTier = 0;
  String lastVipDailyClaimDate = '';
  Set<String> grantedProductIds = {};

  // Retention: 7-Day Login Streak, Daily Bounties, Daily Trial, Combo & Survivor Pass (v1.5.0)
  int loginStreakDay = 0;
  int loginTotalDays = 0;
  String lastLoginClaimDate = '';

  String dailyBountyDate = '';
  int dailyKills = 0;
  int dailyBestCombo = 0;
  int dailyGold = 0;
  int dailySurviveSeconds = 0;
  int dailyEvolutions = 0;
  int dailyMaxLevel = 0;
  Set<String> claimedDailyBounties = {};
  bool dailyChestClaimed = false;

  String lastDailyTrialClearDate = '';
  int dailyTrialClears = 0;

  int bestKillCombo = 0;
  int survivorPassXp = 0;
  Set<int> claimedFreePassTiers = {};
  Set<int> claimedRoyalPassTiers = {};

  // Lifetime stats
  int bestSurvivalSeconds = 0;
  int totalKills = 0;
  int highestLevel = 1;
  int victories = 0;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    _load();
  }

  void _load() {
    final p = _prefs;
    if (p == null) return;
    gold = p.getInt('gold') ?? 0;
    selectedHeroId = p.getString('selectedHeroId') ?? 'kael';
    selectedArenaId = p.getString('selectedArenaId') ?? 'crypt';
    selectedNightmare = p.getBool('selectedNightmare') ?? false;
    unlockedHeroes = (p.getStringList('unlockedHeroes') ?? ['kael']).toSet();
    unlockedArenas = (p.getStringList('unlockedArenas') ?? ['crypt']).toSet();
    for (final id in MetaUpgradeId.values) {
      metaRanks[id] = p.getInt('meta_${id.name}') ?? 0;
    }
    bgmEnabled = p.getBool('bgmEnabled') ?? true;
    sfxEnabled = p.getBool('sfxEnabled') ?? true;
    lowGraphicsMode = p.getBool('lowGraphicsMode') ?? false;
    showDamageNumbers = p.getBool('showDamageNumbers') ?? true;
    showFps = p.getBool('showFps') ?? kEnableIapSandbox;

    storyLanguage = p.getString('storyLanguage') ?? 'id';
    prologueSeen = p.getBool('prologueSeen') ?? false;
    seenBriefings = (p.getStringList('seenBriefings') ?? []).toSet();
    completedActs = (p.getStringList('completedActs') ?? []).toSet();
    nightmareCompletedActs = (p.getStringList('nightmareCompletedActs') ?? []).toSet();
    discoveredEnemies = (p.getStringList('discoveredEnemies') ?? []).toSet();
    unlockedEvolutions = (p.getStringList('unlockedEvolutions') ?? []).toSet();
    claimedAchievements = (p.getStringList('claimedAchievements') ?? []).toSet();

    ownedRpgItems = (p.getStringList('ownedRpgItems') ?? []).toSet();
    equippedRpgItems = (p.getStringList('equippedRpgItems') ?? []).toSet();
    vipPoints = p.getInt('vipPoints') ?? 0;
    purchasedVipTier = p.getInt('purchasedVipTier') ?? 0;
    lastVipDailyClaimDate = p.getString('lastVipDailyClaimDate') ?? '';
    grantedProductIds = (p.getStringList('grantedProductIds') ?? []).toSet();

    loginStreakDay = p.getInt('loginStreakDay') ?? 0;
    loginTotalDays = p.getInt('loginTotalDays') ?? 0;
    lastLoginClaimDate = p.getString('lastLoginClaimDate') ?? '';

    dailyBountyDate = p.getString('dailyBountyDate') ?? '';
    dailyKills = p.getInt('dailyKills') ?? 0;
    dailyBestCombo = p.getInt('dailyBestCombo') ?? 0;
    dailyGold = p.getInt('dailyGold') ?? 0;
    dailySurviveSeconds = p.getInt('dailySurviveSeconds') ?? 0;
    dailyEvolutions = p.getInt('dailyEvolutions') ?? 0;
    dailyMaxLevel = p.getInt('dailyMaxLevel') ?? 0;
    claimedDailyBounties = (p.getStringList('claimedDailyBounties') ?? []).toSet();
    dailyChestClaimed = p.getBool('dailyChestClaimed') ?? false;

    lastDailyTrialClearDate = p.getString('lastDailyTrialClearDate') ?? '';
    dailyTrialClears = p.getInt('dailyTrialClears') ?? 0;

    bestKillCombo = p.getInt('bestKillCombo') ?? 0;
    survivorPassXp = p.getInt('survivorPassXp') ?? 0;
    claimedFreePassTiers = (p.getStringList('claimedFreePassTiers') ?? [])
        .map(int.tryParse)
        .whereType<int>()
        .toSet();
    claimedRoyalPassTiers = (p.getStringList('claimedRoyalPassTiers') ?? [])
        .map(int.tryParse)
        .whereType<int>()
        .toSet();

    bestSurvivalSeconds = p.getInt('bestSurvivalSeconds') ?? 0;
    totalKills = p.getInt('totalKills') ?? 0;
    highestLevel = p.getInt('highestLevel') ?? 1;
    victories = p.getInt('victories') ?? 0;
    notifyListeners();
  }

  Future<void> _persist() async {
    final p = _prefs;
    if (p == null) return;
    await p.setInt('gold', gold);
    await p.setString('selectedHeroId', selectedHeroId);
    await p.setString('selectedArenaId', selectedArenaId);
    await p.setBool('selectedNightmare', selectedNightmare);
    await p.setStringList('unlockedHeroes', unlockedHeroes.toList());
    await p.setStringList('unlockedArenas', unlockedArenas.toList());
    for (final entry in metaRanks.entries) {
      await p.setInt('meta_${entry.key.name}', entry.value);
    }
    await p.setBool('bgmEnabled', bgmEnabled);
    await p.setBool('sfxEnabled', sfxEnabled);
    await p.setBool('lowGraphicsMode', lowGraphicsMode);
    await p.setBool('showDamageNumbers', showDamageNumbers);
    await p.setBool('showFps', showFps);

    await p.setString('storyLanguage', storyLanguage);
    await p.setBool('prologueSeen', prologueSeen);
    await p.setStringList('seenBriefings', seenBriefings.toList());
    await p.setStringList('completedActs', completedActs.toList());
    await p.setStringList('nightmareCompletedActs', nightmareCompletedActs.toList());
    await p.setStringList('discoveredEnemies', discoveredEnemies.toList());
    await p.setStringList('unlockedEvolutions', unlockedEvolutions.toList());
    await p.setStringList('claimedAchievements', claimedAchievements.toList());

    await p.setStringList('ownedRpgItems', ownedRpgItems.toList());
    await p.setStringList('equippedRpgItems', equippedRpgItems.toList());
    await p.setInt('vipPoints', vipPoints);
    await p.setInt('purchasedVipTier', purchasedVipTier);
    await p.setString('lastVipDailyClaimDate', lastVipDailyClaimDate);
    await p.setStringList('grantedProductIds', grantedProductIds.toList());

    await p.setInt('loginStreakDay', loginStreakDay);
    await p.setInt('loginTotalDays', loginTotalDays);
    await p.setString('lastLoginClaimDate', lastLoginClaimDate);

    await p.setString('dailyBountyDate', dailyBountyDate);
    await p.setInt('dailyKills', dailyKills);
    await p.setInt('dailyBestCombo', dailyBestCombo);
    await p.setInt('dailyGold', dailyGold);
    await p.setInt('dailySurviveSeconds', dailySurviveSeconds);
    await p.setInt('dailyEvolutions', dailyEvolutions);
    await p.setInt('dailyMaxLevel', dailyMaxLevel);
    await p.setStringList('claimedDailyBounties', claimedDailyBounties.toList());
    await p.setBool('dailyChestClaimed', dailyChestClaimed);

    await p.setString('lastDailyTrialClearDate', lastDailyTrialClearDate);
    await p.setInt('dailyTrialClears', dailyTrialClears);

    await p.setInt('bestKillCombo', bestKillCombo);
    await p.setInt('survivorPassXp', survivorPassXp);
    await p.setStringList(
      'claimedFreePassTiers',
      claimedFreePassTiers.map((e) => '$e').toList(),
    );
    await p.setStringList(
      'claimedRoyalPassTiers',
      claimedRoyalPassTiers.map((e) => '$e').toList(),
    );

    await p.setInt('bestSurvivalSeconds', bestSurvivalSeconds);
    await p.setInt('totalKills', totalKills);
    await p.setInt('highestLevel', highestLevel);
    await p.setInt('victories', victories);
  }

  Future<void> setLowGraphicsMode(bool value) async {
    lowGraphicsMode = value;
    notifyListeners();
    await _persist();
  }

  Future<void> setShowDamageNumbers(bool value) async {
    showDamageNumbers = value;
    notifyListeners();
    await _persist();
  }

  Future<void> setShowFps(bool value) async {
    showFps = value;
    notifyListeners();
    await _persist();
  }

  // --- Retention: 7-Day Login, Daily Bounties, Daily Trial & Survivor Pass ---

  int get loginCycleIndex => loginTotalDays ~/ 7;

  int get nextLoginRewardDay => (loginStreakDay % 7) + 1;

  bool canClaimDailyLogin([DateTime? now]) {
    final key = _dateKey(now ?? DateTime.now());
    return lastLoginClaimDate != key;
  }

  Future<({int gold, int vipPoints, int day})> claimDailyLogin([DateTime? now]) async {
    final dt = now ?? DateTime.now();
    final key = _dateKey(dt);
    if (lastLoginClaimDate == key) {
      return (gold: 0, vipPoints: 0, day: loginStreakDay);
    }
    final day = (loginStreakDay % 7) + 1;
    final def = kDailyLoginRewards[day - 1];
    final earnedGold = def.goldForCycle(loginCycleIndex);
    final earnedVip = def.vipPoints;

    gold += earnedGold;
    vipPoints += earnedVip;
    loginStreakDay = day;
    loginTotalDays += 1;
    lastLoginClaimDate = key;
    notifyListeners();
    await _persist();
    return (gold: earnedGold, vipPoints: earnedVip, day: day);
  }

  void _ensureDailyBountiesFresh([DateTime? now]) {
    final key = _dateKey(now ?? DateTime.now());
    if (dailyBountyDate != key) {
      dailyBountyDate = key;
      dailyKills = 0;
      dailyBestCombo = 0;
      dailyGold = 0;
      dailySurviveSeconds = 0;
      dailyEvolutions = 0;
      dailyMaxLevel = 0;
      claimedDailyBounties = {};
      dailyChestClaimed = false;
    }
  }

  List<DailyBountyDef> todaysBounties([DateTime? now]) {
    final key = _dateKey(now ?? DateTime.now());
    return dailyBountiesForDate(key);
  }

  int dailyBountyProgress(DailyBountyDef def, [DateTime? now]) {
    final key = _dateKey(now ?? DateTime.now());
    if (dailyBountyDate != key) return 0;
    switch (def.type) {
      case DailyBountyType.slayEnemies:
        return dailyKills;
      case DailyBountyType.reachCombo:
        return dailyBestCombo;
      case DailyBountyType.collectGold:
        return dailyGold;
      case DailyBountyType.surviveSeconds:
        return dailySurviveSeconds;
      case DailyBountyType.evolveWeapon:
        return dailyEvolutions;
      case DailyBountyType.reachLevel:
        return dailyMaxLevel;
    }
  }

  bool isDailyBountyComplete(DailyBountyDef def, [DateTime? now]) =>
      dailyBountyProgress(def, now) >= def.target;

  bool isDailyBountyClaimed(String bountyId, [DateTime? now]) {
    final key = _dateKey(now ?? DateTime.now());
    if (dailyBountyDate != key) return false;
    return claimedDailyBounties.contains(bountyId);
  }

  Future<bool> claimDailyBounty(DailyBountyDef def, [DateTime? now]) async {
    _ensureDailyBountiesFresh(now);
    if (claimedDailyBounties.contains(def.id) || !isDailyBountyComplete(def, now)) {
      return false;
    }
    claimedDailyBounties.add(def.id);
    gold += def.goldReward;
    survivorPassXp += def.passXpReward;
    notifyListeners();
    await _persist();
    return true;
  }

  int claimedDailyBountyCount([DateTime? now]) {
    final bounties = todaysBounties(now);
    return bounties.where((b) => isDailyBountyClaimed(b.id, now)).length;
  }

  bool canClaimDailyChest([DateTime? now]) {
    final key = _dateKey(now ?? DateTime.now());
    if (dailyBountyDate != key || dailyChestClaimed) return false;
    return claimedDailyBountyCount(now) >= 3;
  }

  Future<bool> claimDailyChest([DateTime? now]) async {
    if (!canClaimDailyChest(now)) return false;
    dailyChestClaimed = true;
    gold += kDailyChestGold;
    vipPoints += kDailyChestVipPoints;
    survivorPassXp += kDailyChestPassXp;
    notifyListeners();
    await _persist();
    return true;
  }

  DailyMutatorDef todaysMutator([DateTime? now]) =>
      dailyMutatorForDate(_dateKey(now ?? DateTime.now()));

  bool isDailyTrialClearedToday([DateTime? now]) =>
      lastDailyTrialClearDate == _dateKey(now ?? DateTime.now());

  Future<bool> recordDailyTrialVictory([DateTime? now]) async {
    final key = _dateKey(now ?? DateTime.now());
    if (lastDailyTrialClearDate == key) return false;
    lastDailyTrialClearDate = key;
    dailyTrialClears += 1;
    gold += kDailyTrialClearGold;
    survivorPassXp += kDailyTrialClearPassXp;
    notifyListeners();
    await _persist();
    return true;
  }

  int get survivorPassTier => (survivorPassXp ~/ kPassXpPerTier).clamp(0, kMaxPassTier);

  int get survivorPassXpIntoTier =>
      survivorPassTier >= kMaxPassTier ? kPassXpPerTier : (survivorPassXp % kPassXpPerTier);

  bool get royalPassUnlocked => vipLevel >= 2;

  bool canClaimPassTier(int tier, {required bool royal}) {
    if (tier < 1 || tier > kMaxPassTier || survivorPassTier < tier) return false;
    if (royal) {
      return royalPassUnlocked && !claimedRoyalPassTiers.contains(tier);
    }
    return !claimedFreePassTiers.contains(tier);
  }

  Future<bool> claimPassTier(int tier, {required bool royal}) async {
    if (!canClaimPassTier(tier, royal: royal)) return false;
    final def = kSurvivorPassTiers[tier - 1];
    if (royal) {
      claimedRoyalPassTiers.add(tier);
      gold += def.royalGold;
      vipPoints += def.royalVipPoints;
    } else {
      claimedFreePassTiers.add(tier);
      gold += def.freeGold;
    }
    notifyListeners();
    await _persist();
    return true;
  }

  int pendingDailyAndPassRewardsCount([DateTime? now]) {
    int count = 0;
    if (canClaimDailyLogin(now)) count += 1;
    for (final b in todaysBounties(now)) {
      if (isDailyBountyComplete(b, now) && !isDailyBountyClaimed(b.id, now)) {
        count += 1;
      }
    }
    if (canClaimDailyChest(now)) count += 1;
    for (int t = 1; t <= kMaxPassTier; t++) {
      if (canClaimPassTier(t, royal: false)) count += 1;
      if (canClaimPassTier(t, royal: true)) count += 1;
    }
    return count;
  }

  /// Records daily bounty stats, Best Kill Combo, and awards Survivor Pass XP after a run.
  Future<int> recordRetentionRunProgress({
    required int deltaKills,
    required int deltaGold,
    required int deltaSurvivalSeconds,
    required int levelReached,
    required int maxCombo,
    required int deltaEvolutions,
    required bool victory,
    DateTime? now,
  }) async {
    _ensureDailyBountiesFresh(now);
    dailyKills += deltaKills;
    dailyGold += deltaGold;
    dailySurviveSeconds += deltaSurvivalSeconds;
    dailyEvolutions += deltaEvolutions;
    if (levelReached > dailyMaxLevel) dailyMaxLevel = levelReached;
    if (maxCombo > dailyBestCombo) dailyBestCombo = maxCombo;
    if (maxCombo > bestKillCombo) bestKillCombo = maxCombo;

    final earnedPassXp = (deltaKills ~/ 4) +
        (deltaSurvivalSeconds ~/ 15) +
        (deltaEvolutions * 20) +
        (victory ? 50 : 12);
    if (earnedPassXp > 0) {
      survivorPassXp += earnedPassXp;
    }
    notifyListeners();
    await _persist();
    return earnedPassXp;
  }

  // --- VIP & Paid RPG Equipment Helpers ---

  int get vipLevel => computeEffectiveVipLevel(vipPoints, purchasedVipTier);

  VipTierDef? get currentVipTier => vipTierForLevel(vipLevel);

  bool ownsRpgItem(String itemId) => ownedRpgItems.contains(itemId);

  bool isRpgItemEquipped(String itemId) =>
      ownedRpgItems.contains(itemId) && equippedRpgItems.contains(itemId);

  bool get ownsAllRpgItems => kRpgItems.every((i) => ownedRpgItems.contains(i.id));

  RpgStatBonus get equippedGearBonus {
    var total = RpgStatBonus.zero;
    for (final item in kRpgItems) {
      if (isRpgItemEquipped(item.id)) {
        total = total + item.bonus;
      }
    }
    return total;
  }

  RpgStatBonus get vipBonus => currentVipTier?.bonus ?? RpgStatBonus.zero;

  RpgStatBonus get totalPremiumBonus => equippedGearBonus + vipBonus;

  int get vipDailyGoldAmount => currentVipTier?.dailyGoldReward ?? 0;

  String _dateKey(DateTime dt) =>
      '${dt.year.toString().padLeft(4, '0')}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';

  bool canClaimDailyVipGold([DateTime? now]) {
    if (vipDailyGoldAmount <= 0) return false;
    final key = _dateKey(now ?? DateTime.now());
    return lastVipDailyClaimDate != key;
  }

  Future<int> claimDailyVipGold([DateTime? now]) async {
    if (!canClaimDailyVipGold(now)) return 0;
    final reward = vipDailyGoldAmount;
    gold += reward;
    lastVipDailyClaimDate = _dateKey(now ?? DateTime.now());
    notifyListeners();
    await _persist();
    return reward;
  }

  Future<bool> toggleEquipRpgItem(String itemId) async {
    if (!ownedRpgItems.contains(itemId)) return false;
    if (equippedRpgItems.contains(itemId)) {
      equippedRpgItems.remove(itemId);
    } else {
      equippedRpgItems.add(itemId);
    }
    notifyListeners();
    await _persist();
    return true;
  }

  /// Idempotently grants an IAP product (RPG item, Emperor Bundle, or VIP tier).
  /// Restoring a previously granted product guarantees entitlements without double-granting Gold/VIP pts.
  Future<bool> grantIapProduct(String productId, {bool isRestore = false}) async {
    final firstTimeGrant = !grantedProductIds.contains(productId);
    bool changed = false;

    if (productId == kEmperorBundleProductId) {
      for (final item in kRpgItems) {
        if (ownedRpgItems.add(item.id)) {
          equippedRpgItems.add(item.id);
          changed = true;
        }
      }
      if (firstTimeGrant && !isRestore) {
        gold += kEmperorBundleGoldBonus;
        vipPoints += kEmperorBundleVipPoints;
        changed = true;
      }
      grantedProductIds.add(productId);
    } else {
      final item = rpgItemByProductId(productId);
      if (item != null) {
        if (ownedRpgItems.add(item.id)) {
          equippedRpgItems.add(item.id);
          changed = true;
        }
        if (firstTimeGrant && !isRestore) {
          vipPoints += item.vipPointsReward;
          changed = true;
        }
        grantedProductIds.add(productId);
      } else {
        final vip = vipTierByProductId(productId);
        if (vip != null) {
          if (vip.level > purchasedVipTier) {
            purchasedVipTier = vip.level;
            changed = true;
          }
          if (vipPoints < vip.requiredVipPoints) {
            vipPoints = vip.requiredVipPoints;
            changed = true;
          }
          if (firstTimeGrant && !isRestore) {
            gold += vip.instantGoldReward;
            changed = true;
          }
          grantedProductIds.add(productId);
        }
      }
    }

    if (changed || firstTimeGrant) {
      notifyListeners();
      await _persist();
    }
    return changed;
  }

  int rankOf(MetaUpgradeId id) => metaRanks[id] ?? 0;

  double get bonusMaxHp => rankOf(MetaUpgradeId.maxHp) * 15.0 + totalPremiumBonus.maxHp;
  double get bonusDamageMult => rankOf(MetaUpgradeId.attackPower) * 0.08 + totalPremiumBonus.damageMult;
  double get bonusSpeedMult => rankOf(MetaUpgradeId.moveSpeed) * 0.05 + totalPremiumBonus.moveSpeedMult;
  double get bonusXpMult => 1.0 + rankOf(MetaUpgradeId.xpGain) * 0.10 + totalPremiumBonus.xpMult;
  double get bonusGoldMult => 1.0 + rankOf(MetaUpgradeId.goldGreed) * 0.15 + totalPremiumBonus.goldMult;
  int get bonusRevives => rankOf(MetaUpgradeId.revival) + totalPremiumBonus.extraRevives;
  double get bonusHpRegen => totalPremiumBonus.hpRegen;
  double get bonusDamageReduction => totalPremiumBonus.damageReduction;
  double get bonusCooldownReduction => totalPremiumBonus.cooldownReduction;
  double get bonusCritChance => totalPremiumBonus.critChance;
  double get bonusCritDamage => totalPremiumBonus.critDamage;
  double get bonusPickupRadiusMult => totalPremiumBonus.pickupRadiusMult;
  bool get startsAtLevelTwo => totalPremiumBonus.startAtLevelTwo;

  bool get trueEndingUnlocked => completedActs.contains('rift');

  bool isNightmareUnlocked(String arenaId) => completedActs.contains(arenaId);

  bool get effectiveNightmareSelected =>
      selectedNightmare && isNightmareUnlocked(selectedArenaId);

  int get unclaimedAchievementCount {
    int count = 0;
    for (final a in kAchievements) {
      if (a.isCompleted(this) && !claimedAchievements.contains(a.id)) {
        count += 1;
      }
    }
    return count;
  }

  String currentPlayerTitle(String lang) {
    for (final a in kAchievements.reversed) {
      if (claimedAchievements.contains(a.id)) {
        return a.rewardTitle.of(lang);
      }
    }
    return lang == 'en' ? 'Novice Survivor' : 'Penyintas Baru';
  }

  Future<bool> claimAchievement(AchievementDef def) async {
    if (claimedAchievements.contains(def.id) || !def.isCompleted(this)) {
      return false;
    }
    claimedAchievements.add(def.id);
    gold += def.goldReward;
    notifyListeners();
    await _persist();
    return true;
  }

  Future<void> setSelectedNightmare(bool value) async {
    if (value && !isNightmareUnlocked(selectedArenaId)) return;
    selectedNightmare = value;
    notifyListeners();
    await _persist();
  }

  Future<void> setStoryLanguage(String lang) async {
    if (lang != 'id' && lang != 'en') return;
    storyLanguage = lang;
    notifyListeners();
    await _persist();
  }

  Future<void> markPrologueSeen() async {
    if (prologueSeen) return;
    prologueSeen = true;
    notifyListeners();
    await _persist();
  }

  Future<void> markBriefingSeen(String arenaId) async {
    if (seenBriefings.contains(arenaId)) return;
    seenBriefings.add(arenaId);
    notifyListeners();
    await _persist();
  }

  Future<void> markActCompleted(String arenaId) async {
    if (completedActs.contains(arenaId)) return;
    completedActs.add(arenaId);
    notifyListeners();
    await _persist();
  }

  Future<void> markNightmareActCompleted(String arenaId) async {
    if (nightmareCompletedActs.contains(arenaId)) return;
    nightmareCompletedActs.add(arenaId);
    notifyListeners();
    await _persist();
  }

  Future<void> recordUnlockedEvolution(String weaponIdName) async {
    if (unlockedEvolutions.contains(weaponIdName)) return;
    unlockedEvolutions.add(weaponIdName);
    notifyListeners();
    await _persist();
  }

  Future<void> recordDiscoveredEnemies(Iterable<String> enemyKindNames) async {
    final before = discoveredEnemies.length;
    discoveredEnemies.addAll(enemyKindNames);
    if (discoveredEnemies.length != before) {
      notifyListeners();
      await _persist();
    }
  }

  Future<bool> purchaseMetaUpgrade(MetaUpgradeDef def) async {
    final rank = rankOf(def.id);
    if (rank >= def.maxRank) return false;
    final cost = def.costForRank(rank);
    if (gold < cost) return false;
    gold -= cost;
    metaRanks[def.id] = rank + 1;
    notifyListeners();
    await _persist();
    return true;
  }

  Future<bool> unlockHero(String heroId, int cost) async {
    if (unlockedHeroes.contains(heroId)) return true;
    if (gold < cost) return false;
    gold -= cost;
    unlockedHeroes.add(heroId);
    selectedHeroId = heroId;
    notifyListeners();
    await _persist();
    return true;
  }

  Future<void> selectHero(String heroId) async {
    if (!unlockedHeroes.contains(heroId)) return;
    selectedHeroId = heroId;
    notifyListeners();
    await _persist();
  }

  Future<bool> unlockArena(String arenaId, int cost) async {
    if (unlockedArenas.contains(arenaId)) return true;
    if (gold < cost) return false;
    gold -= cost;
    unlockedArenas.add(arenaId);
    selectedArenaId = arenaId;
    if (!isNightmareUnlocked(arenaId)) selectedNightmare = false;
    notifyListeners();
    await _persist();
    return true;
  }

  Future<void> selectArena(String arenaId) async {
    if (!unlockedArenas.contains(arenaId)) return;
    selectedArenaId = arenaId;
    if (!isNightmareUnlocked(arenaId)) selectedNightmare = false;
    notifyListeners();
    await _persist();
  }

  Future<void> setBgmEnabled(bool value) async {
    bgmEnabled = value;
    notifyListeners();
    await _persist();
  }

  Future<void> setSfxEnabled(bool value) async {
    sfxEnabled = value;
    notifyListeners();
    await _persist();
  }

  Future<void> recordRunResult({
    required int earnedGold,
    required int survivalSeconds,
    required int kills,
    required int levelReached,
    required bool victory,
  }) async {
    gold += earnedGold;
    totalKills += kills;
    if (survivalSeconds > bestSurvivalSeconds) {
      bestSurvivalSeconds = survivalSeconds;
    }
    if (levelReached > highestLevel) {
      highestLevel = levelReached;
    }
    if (victory) {
      victories += 1;
    }
    notifyListeners();
    await _persist();
  }
}
