import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/achievements_data.dart';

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

  // Story, Chronicle, Nightmare & Achievements state
  String storyLanguage = 'id'; // 'id' or 'en'
  bool prologueSeen = false;
  Set<String> seenBriefings = {};
  Set<String> completedActs = {};
  Set<String> nightmareCompletedActs = {};
  Set<String> discoveredEnemies = {};
  Set<String> unlockedEvolutions = {};
  Set<String> claimedAchievements = {};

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

    storyLanguage = p.getString('storyLanguage') ?? 'id';
    prologueSeen = p.getBool('prologueSeen') ?? false;
    seenBriefings = (p.getStringList('seenBriefings') ?? []).toSet();
    completedActs = (p.getStringList('completedActs') ?? []).toSet();
    nightmareCompletedActs = (p.getStringList('nightmareCompletedActs') ?? []).toSet();
    discoveredEnemies = (p.getStringList('discoveredEnemies') ?? []).toSet();
    unlockedEvolutions = (p.getStringList('unlockedEvolutions') ?? []).toSet();
    claimedAchievements = (p.getStringList('claimedAchievements') ?? []).toSet();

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

    await p.setString('storyLanguage', storyLanguage);
    await p.setBool('prologueSeen', prologueSeen);
    await p.setStringList('seenBriefings', seenBriefings.toList());
    await p.setStringList('completedActs', completedActs.toList());
    await p.setStringList('nightmareCompletedActs', nightmareCompletedActs.toList());
    await p.setStringList('discoveredEnemies', discoveredEnemies.toList());
    await p.setStringList('unlockedEvolutions', unlockedEvolutions.toList());
    await p.setStringList('claimedAchievements', claimedAchievements.toList());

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

  int rankOf(MetaUpgradeId id) => metaRanks[id] ?? 0;

  double get bonusMaxHp => rankOf(MetaUpgradeId.maxHp) * 15.0;
  double get bonusDamageMult => rankOf(MetaUpgradeId.attackPower) * 0.08;
  double get bonusSpeedMult => rankOf(MetaUpgradeId.moveSpeed) * 0.05;
  double get bonusXpMult => 1.0 + rankOf(MetaUpgradeId.xpGain) * 0.10;
  double get bonusGoldMult => 1.0 + rankOf(MetaUpgradeId.goldGreed) * 0.15;
  int get bonusRevives => rankOf(MetaUpgradeId.revival);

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
