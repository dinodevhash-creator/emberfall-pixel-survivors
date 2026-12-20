import 'package:material_ui/material_ui.dart';

import '../game/data/arenas_data.dart';
import '../game/data/heroes_data.dart';
import '../game/data/retention_data.dart';
import '../game/systems/audio_manager.dart';
import '../game/systems/save_manager.dart';
import 'game_screen.dart';
import 'pixel_theme.dart';
import 'shop_vip_screen.dart';

class DailyPassScreen extends StatefulWidget {
  final SaveManager saveManager;
  final int initialTab;

  const DailyPassScreen({
    super.key,
    required this.saveManager,
    this.initialTab = 0,
  });

  @override
  State<DailyPassScreen> createState() => _DailyPassScreenState();
}

class _DailyPassScreenState extends State<DailyPassScreen> {
  late int _tabIndex;

  @override
  void initState() {
    super.initState();
    _tabIndex = widget.initialTab.clamp(0, 2);
  }

  void _toast(String msg, {Color color = PixelColors.gold}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: PixelColors.panelDark,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(side: BorderSide(color: color, width: 2)),
          content: Text(msg, style: pixelText(size: 11, color: color)),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.saveManager,
      builder: (context, _) {
        final save = widget.saveManager;
        final lang = save.storyLanguage;
        final en = lang == 'en';

        return Scaffold(
          backgroundColor: PixelColors.bgDeep,
          body: SafeArea(
            child: Column(
              children: [
                // Top Bar
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 10, 14, 6),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () {
                          AudioManager.instance.playSfx('click');
                          Navigator.of(context).pop();
                        },
                        child: const PixelPanel(
                          padding: EdgeInsets.all(8),
                          child: Icon(Icons.arrow_back, color: PixelColors.textPrimary, size: 20),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          en ? 'DAILY & PASS HUB' : 'HARIAN & PASS',
                          overflow: TextOverflow.ellipsis,
                          style: pixelText(size: 16, color: PixelColors.gold, letterSpacing: 1.4),
                        ),
                      ),
                      PixelPanel(
                        color: PixelColors.panelMid,
                        borderColor: PixelColors.gold,
                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.monetization_on, color: PixelColors.gold, size: 15),
                            const SizedBox(width: 4),
                            Text('${save.gold}G', style: pixelText(size: 11, color: PixelColors.gold)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // 3-Tab Switcher
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 4, 14, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: PixelButton(
                          label: en ? 'DAILY' : 'HARIAN',
                          height: 38,
                          fontSize: 10,
                          color: _tabIndex == 0 ? PixelColors.ember : PixelColors.panelDark,
                          borderColor: _tabIndex == 0 ? PixelColors.gold : PixelColors.borderLight,
                          onPressed: () {
                            AudioManager.instance.playSfx('click');
                            setState(() => _tabIndex = 0);
                          },
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: PixelButton(
                          label: 'TRIAL',
                          height: 38,
                          fontSize: 10,
                          color: _tabIndex == 1 ? PixelColors.crimson : PixelColors.panelDark,
                          borderColor: _tabIndex == 1 ? PixelColors.gold : PixelColors.borderLight,
                          onPressed: () {
                            AudioManager.instance.playSfx('click');
                            setState(() => _tabIndex = 1);
                          },
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: PixelButton(
                          label: 'PASS ${save.survivorPassTier}/15',
                          height: 38,
                          fontSize: 10,
                          color: _tabIndex == 2 ? PixelColors.violet : PixelColors.panelDark,
                          borderColor: _tabIndex == 2 ? PixelColors.gold : PixelColors.borderLight,
                          onPressed: () {
                            AudioManager.instance.playSfx('click');
                            setState(() => _tabIndex = 2);
                          },
                        ),
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: _tabIndex == 0
                      ? _buildDailyTab(save, lang)
                      : (_tabIndex == 1
                          ? _buildTrialTab(save, lang)
                          : _buildPassTab(save, lang)),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // -------------------------------------------------------------------------
  // TAB 1: 7-Day Login Streak + 3 Daily Bounties + Daily Chest
  // -------------------------------------------------------------------------
  Widget _buildDailyTab(SaveManager save, String lang) {
    final en = lang == 'en';
    final canLogin = save.canClaimDailyLogin();
    final nextDay = save.nextLoginRewardDay;
    final nextDef = kDailyLoginRewards[nextDay - 1];
    final nextGold = nextDef.goldForCycle(save.loginCycleIndex);
    final bounties = save.todaysBounties();
    final claimedBounties = save.claimedDailyBountyCount();
    final canChest = save.canClaimDailyChest();

    return ListView(
      key: const ValueKey('daily_tab'),
      padding: const EdgeInsets.fromLTRB(14, 2, 14, 24),
      children: [
        // 7-Day Login Calendar Card
        PixelPanel(
          color: PixelColors.panelDark,
          borderColor: canLogin ? PixelColors.gold : PixelColors.borderLight,
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      en ? '7-DAY LOGIN STREAK' : 'HADIAH LOGIN 7 HARI',
                      overflow: TextOverflow.ellipsis,
                      style: pixelText(size: 12, color: PixelColors.gold),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${en ? "CYCLE" : "SIKLUS"} ${save.loginCycleIndex + 1} • ${save.loginTotalDays}d',
                    style: pixelText(size: 9.5, color: PixelColors.cyan),
                  ),
                ],
              ),
              const SizedBox(height: 9),
              Row(
                children: kDailyLoginRewards.take(4).map((d) => _loginTile(d, save, lang)).toList(),
              ),
              const SizedBox(height: 6),
              Row(
                children: kDailyLoginRewards.skip(4).map((d) => _loginTile(d, save, lang)).toList(),
              ),
              const SizedBox(height: 10),
              PixelButton(
                label: canLogin
                    ? '${en ? "CLAIM" : "KLAIM"} ${nextDef.label.of(lang).toUpperCase()} (+${nextGold}G${nextDef.vipPoints > 0 ? " +${nextDef.vipPoints} VIP" : ""})'
                    : (en ? 'TODAY\'S LOGIN CLAIMED ✓' : 'HADIAH HARI INI SUDAH DIKLAIM ✓'),
                icon: Icons.calendar_today,
                height: 40,
                fontSize: 10,
                color: canLogin ? PixelColors.ember : PixelColors.panelMid,
                borderColor: canLogin ? PixelColors.gold : PixelColors.borderLight,
                onPressed: canLogin
                    ? () async {
                        final res = await save.claimDailyLogin();
                        if (res.gold > 0) {
                          AudioManager.instance.playSfx('chest', volume: 0.45);
                          _toast(
                            en
                                ? 'Day ${res.day} claimed: +${res.gold}G${res.vipPoints > 0 ? " +${res.vipPoints} VIP Pts" : ""}!'
                                : 'Hari ${res.day} diklaim: +${res.gold}G${res.vipPoints > 0 ? " +${res.vipPoints} VIP Pts" : ""}!',
                          );
                        }
                      }
                    : null,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Daily Bounties Header
        Row(
          children: [
            Expanded(
              child: Text(
                en ? 'DAILY BOUNTIES (3/DAY)' : 'MISI HARIAN (3/HARI)',
                style: pixelText(size: 12, color: PixelColors.cyan),
              ),
            ),
            Text(
              '$claimedBounties/3 ${en ? "DONE" : "SELESAI"}',
              style: pixelText(size: 10, color: PixelColors.gold),
            ),
          ],
        ),
        const SizedBox(height: 8),

        // 3 Daily Bounty Cards
        ...bounties.map((b) {
          final prog = save.dailyBountyProgress(b);
          final done = save.isDailyBountyComplete(b);
          final claimed = save.isDailyBountyClaimed(b.id);
          final pct = (prog / b.target).clamp(0.0, 1.0);

          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: PixelPanel(
              color: PixelColors.panelDark,
              borderColor: claimed
                  ? PixelColors.emerald
                  : (done ? PixelColors.gold : PixelColors.borderLight),
              padding: const EdgeInsets.all(11),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          b.title.of(lang).toUpperCase(),
                          style: pixelText(size: 11, color: PixelColors.textPrimary),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${prog.clamp(0, b.target)} / ${b.target}  •  +${b.goldReward}G  •  +${b.passXpReward} PASS XP',
                          style: pixelText(size: 9, color: PixelColors.cyan, weight: FontWeight.w600),
                        ),
                        const SizedBox(height: 5),
                        Container(
                          width: double.infinity,
                          height: 7,
                          color: PixelColors.bgDeep,
                          child: FractionallySizedBox(
                            alignment: Alignment.centerLeft,
                            widthFactor: pct,
                            child: Container(
                              color: done ? PixelColors.emerald : PixelColors.ember,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 88,
                    child: PixelButton(
                      label: claimed
                          ? 'DONE ✓'
                          : (done ? (en ? 'CLAIM' : 'KLAIM') : '${(pct * 100).round()}%'),
                      height: 36,
                      fontSize: 9.5,
                      color: claimed
                          ? PixelColors.emerald
                          : (done ? PixelColors.goldDark : PixelColors.panelMid),
                      borderColor: claimed
                          ? const Color(0xFFA8F46E)
                          : (done ? PixelColors.gold : PixelColors.borderLight),
                      onPressed: (done && !claimed)
                          ? () async {
                              final ok = await save.claimDailyBounty(b);
                              if (ok) {
                                AudioManager.instance.playSfx('level_up', volume: 0.4);
                                _toast('+${b.goldReward}G & +${b.passXpReward} Pass XP!');
                              }
                            }
                          : null,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),

        // Daily Bonus Chest
        PixelPanel(
          color: const Color(0xFF28163E),
          borderColor: canChest ? PixelColors.gold : PixelColors.violet,
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const PixelSpriteIcon(assetName: 'chest.png', size: 32),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          en ? 'DAILY BOUNTY CHEST (3/3)' : 'PETI HADIAH HARIAN (3/3)',
                          style: pixelText(size: 11.5, color: PixelColors.gold),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '+${kDailyChestGold}G  •  +$kDailyChestVipPoints VIP PTS  •  +$kDailyChestPassXp PASS XP',
                          style: pixelText(size: 9, color: PixelColors.cyan, weight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 9),
              PixelButton(
                label: save.dailyChestClaimed
                    ? (en ? 'DAILY CHEST OPENED ✓' : 'PETI HARIAN SUDAH DIBUKA ✓')
                    : (canChest
                        ? (en ? 'OPEN DAILY CHEST ★' : 'BUKA PETI HARIAN ★')
                        : '${en ? "COMPLETE 3 BOUNTIES" : "SELESAIKAN 3 MISI"} ($claimedBounties/3)'),
                height: 38,
                fontSize: 10,
                color: canChest ? PixelColors.ember : PixelColors.panelMid,
                borderColor: canChest ? PixelColors.gold : PixelColors.borderLight,
                onPressed: canChest
                    ? () async {
                        final ok = await save.claimDailyChest();
                        if (ok) {
                          AudioManager.instance.playSfx('chest', volume: 0.5);
                          _toast(
                            '+${kDailyChestGold}G, +$kDailyChestVipPoints VIP Pts, +$kDailyChestPassXp Pass XP!',
                            color: PixelColors.emerald,
                          );
                        }
                      }
                    : null,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _loginTile(DailyLoginRewardDef def, SaveManager save, String lang) {
    final claimedThisCycle = def.day <= save.loginStreakDay &&
        !(save.canClaimDailyLogin() && save.loginStreakDay == 7);
    final isTodayTarget = save.canClaimDailyLogin() && def.day == save.nextLoginRewardDay;
    final goldAmt = def.goldForCycle(save.loginCycleIndex);

    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 2),
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 3),
        decoration: BoxDecoration(
          color: isTodayTarget
              ? PixelColors.goldDark.withValues(alpha: 0.35)
              : (claimedThisCycle ? const Color(0xFF172D1F) : PixelColors.bgDeep),
          border: Border.all(
            color: isTodayTarget
                ? PixelColors.gold
                : (claimedThisCycle ? PixelColors.emerald : PixelColors.borderLight),
            width: isTodayTarget ? 2 : 1.2,
          ),
        ),
        child: Column(
          children: [
            Text(
              def.label.of(lang).toUpperCase(),
              style: pixelText(
                size: 8,
                color: isTodayTarget ? PixelColors.gold : PixelColors.textMuted,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              claimedThisCycle ? '✓' : '+${goldAmt}G',
              style: pixelText(
                size: 9.5,
                color: claimedThisCycle ? PixelColors.emerald : PixelColors.gold,
              ),
            ),
            if (def.vipPoints > 0 && !claimedThisCycle)
              Text(
                '+${def.vipPoints} VIP',
                style: pixelText(size: 7.5, color: PixelColors.violet),
              ),
          ],
        ),
      ),
    );
  }

  // -------------------------------------------------------------------------
  // TAB 2: Daily Trial (Rotating Daily Mutator Challenge)
  // -------------------------------------------------------------------------
  Widget _buildTrialTab(SaveManager save, String lang) {
    final en = lang == 'en';
    final mut = save.todaysMutator();
    final clearedToday = save.isDailyTrialClearedToday();
    final hero = heroById(save.selectedHeroId);
    final arena = arenaById(save.selectedArenaId);

    return ListView(
      key: const ValueKey('trial_tab'),
      padding: const EdgeInsets.fromLTRB(14, 2, 14, 24),
      children: [
        PixelPanel(
          color: const Color(0xFF23132B),
          borderColor: mut.accentColor,
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    color: mut.accentColor.withValues(alpha: 0.25),
                    child: Text(
                      en ? 'TODAY\'S MUTATOR' : 'MUTATOR HARI INI',
                      style: pixelText(size: 9, color: mut.accentColor),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    clearedToday ? (en ? 'CLEARED ✓' : 'SELESAI ✓') : '+800G +200 XP',
                    style: pixelText(
                      size: 10,
                      color: clearedToday ? PixelColors.emerald : PixelColors.gold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                mut.name.of(lang),
                style: pixelText(size: 20, color: mut.accentColor, letterSpacing: 2.0),
              ),
              const SizedBox(height: 6),
              Text(
                mut.description.of(lang),
                style: pixelText(size: 11, color: PixelColors.textPrimary, weight: FontWeight.w600),
              ),
              const SizedBox(height: 10),
              Text(
                '${en ? "ACTIVE LOADOUT" : "HERO & ARENA"}: ${hero.name.toUpperCase()} • ${arena.name.toUpperCase()}',
                style: pixelText(size: 9.5, color: PixelColors.cyan),
              ),
              const SizedBox(height: 12),
              PixelButton(
                label: clearedToday
                    ? (en ? 'REPLAY DAILY TRIAL' : 'MAIN ULANG DAILY TRIAL')
                    : (en ? 'START DAILY TRIAL (+800G)' : 'MULAI DAILY TRIAL (+800G)'),
                icon: Icons.flash_on,
                height: 46,
                fontSize: 12,
                color: PixelColors.ember,
                borderColor: mut.accentColor,
                onPressed: () {
                  AudioManager.instance.playSfx('click');
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => GameScreen(
                        saveManager: save,
                        hero: hero,
                        arena: arena,
                        dailyMutator: mut,
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Personal Arcade Records
        PixelPanel(
          color: PixelColors.panelDark,
          borderColor: PixelColors.borderLight,
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  children: [
                    Text(
                      '${save.bestKillCombo}x',
                      style: pixelText(size: 18, color: PixelColors.gold),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      en ? 'BEST KILL COMBO' : 'REKOR COMBO',
                      style: pixelText(size: 9, color: PixelColors.textMuted),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  children: [
                    Text(
                      '${save.dailyTrialClears}',
                      style: pixelText(size: 18, color: PixelColors.cyan),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      en ? 'TRIALS CLEARED' : 'TRIAL SELESAI',
                      style: pixelText(size: 9, color: PixelColors.textMuted),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        Text(
          en ? '5 ROTATING DAILY MUTATORS' : '5 MUTATOR ROTASI HARIAN',
          style: pixelText(size: 11, color: PixelColors.textMuted),
        ),
        const SizedBox(height: 7),
        ...kDailyMutators.map((m) {
          final active = m.id == mut.id;
          return Padding(
            padding: const EdgeInsets.only(bottom: 7),
            child: PixelPanel(
              color: active ? const Color(0xFF221633) : PixelColors.panelDark,
              borderColor: active ? m.accentColor : PixelColors.borderLight,
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${m.name.of(lang)}${active ? "  ★" : ""}',
                    style: pixelText(size: 11, color: m.accentColor),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    m.description.of(lang),
                    style: pixelText(size: 9.5, color: PixelColors.textMuted, weight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  // -------------------------------------------------------------------------
  // TAB 3: Survivor Pass (15 Tiers — Free Track + Royal Track for VIP 2+)
  // -------------------------------------------------------------------------
  Widget _buildPassTab(SaveManager save, String lang) {
    final en = lang == 'en';
    final tier = save.survivorPassTier;
    final pct = (save.survivorPassXpIntoTier / kPassXpPerTier).clamp(0.0, 1.0);
    final royalUnlocked = save.royalPassUnlocked;

    return ListView(
      key: const ValueKey('pass_tab'),
      padding: const EdgeInsets.fromLTRB(14, 2, 14, 24),
      children: [
        PixelPanel(
          color: const Color(0xFF211436),
          borderColor: PixelColors.gold,
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'SURVIVOR PASS — TIER $tier / $kMaxPassTier',
                      overflow: TextOverflow.ellipsis,
                      style: pixelText(size: 12.5, color: PixelColors.gold),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${save.survivorPassXpIntoTier}/$kPassXpPerTier XP',
                    style: pixelText(size: 10, color: PixelColors.cyan),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                height: 10,
                decoration: BoxDecoration(
                  color: PixelColors.bgDeep,
                  border: Border.all(color: PixelColors.borderLight, width: 1.5),
                ),
                child: FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: pct,
                  child: Container(color: PixelColors.violet),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      royalUnlocked
                          ? (en
                              ? 'ROYAL TRACK ACTIVE ✓ (VIP 2+ Unlocked!)'
                              : 'JALUR ROYAL AKTIF ✓ (Bonus VIP 2+!)')
                          : (en
                              ? 'Royal Track unlocks automatically at VIP 2+'
                              : 'Jalur Royal otomatis terbuka di VIP 2+'),
                      style: pixelText(
                        size: 9.5,
                        color: royalUnlocked ? PixelColors.emerald : PixelColors.textMuted,
                        weight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (!royalUnlocked) ...[
                    const SizedBox(width: 6),
                    GestureDetector(
                      onTap: () {
                        AudioManager.instance.playSfx('click');
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => ShopVipScreen(saveManager: save, initialTab: 1),
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: PixelColors.violet,
                          border: Border.all(color: PixelColors.gold, width: 1.5),
                        ),
                        child: Text(
                          'VIP 2+ →',
                          style: pixelText(size: 9, color: PixelColors.textPrimary),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),

        // Column headers
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
          child: Row(
            children: [
              SizedBox(
                width: 44,
                child: Text('TIER', style: pixelText(size: 9, color: PixelColors.textMuted)),
              ),
              Expanded(
                child: Text(
                  en ? 'FREE TRACK' : 'JALUR GRATIS',
                  textAlign: TextAlign.center,
                  style: pixelText(size: 9.5, color: PixelColors.cyan),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  en ? 'ROYAL TRACK (VIP 2+)' : 'JALUR ROYAL (VIP 2+)',
                  textAlign: TextAlign.center,
                  style: pixelText(size: 9.5, color: PixelColors.gold),
                ),
              ),
            ],
          ),
        ),

        ...kSurvivorPassTiers.map((t) {
          final reached = tier >= t.tier;
          final freeClaimed = save.claimedFreePassTiers.contains(t.tier);
          final freeReady = save.canClaimPassTier(t.tier, royal: false);
          final royalClaimed = save.claimedRoyalPassTiers.contains(t.tier);
          final royalReady = save.canClaimPassTier(t.tier, royal: true);

          return Padding(
            padding: const EdgeInsets.only(bottom: 7),
            child: PixelPanel(
              color: reached ? const Color(0xFF1D1630) : PixelColors.panelDark,
              borderColor: reached ? PixelColors.violet : PixelColors.borderLight,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              child: Row(
                children: [
                  SizedBox(
                    width: 40,
                    child: Text(
                      'T${t.tier}',
                      style: pixelText(
                        size: 12,
                        color: reached ? PixelColors.gold : PixelColors.textMuted,
                      ),
                    ),
                  ),
                  Expanded(
                    child: PixelButton(
                      label: freeClaimed
                          ? '✓'
                          : (freeReady ? '${en ? "CLAIM" : "KLAIM"} ${t.freeGold}G' : '+${t.freeGold}G'),
                      height: 34,
                      fontSize: 9,
                      color: freeClaimed
                          ? PixelColors.emerald
                          : (freeReady ? PixelColors.ember : PixelColors.panelMid),
                      borderColor: freeClaimed
                          ? const Color(0xFFA8F46E)
                          : (freeReady ? PixelColors.gold : PixelColors.borderLight),
                      onPressed: freeReady
                          ? () async {
                              if (await save.claimPassTier(t.tier, royal: false)) {
                                AudioManager.instance.playSfx('coin', volume: 0.4);
                                _toast('Pass Tier ${t.tier} Free: +${t.freeGold}G!');
                              }
                            }
                          : null,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: PixelButton(
                      label: royalClaimed
                          ? '✓'
                          : (royalReady
                              ? '+${t.royalGold}G'
                              : (royalUnlocked
                                  ? '+${t.royalGold}G'
                                  : '🔒 +${t.royalGold}G')),
                      height: 34,
                      fontSize: 9,
                      color: royalClaimed
                          ? PixelColors.emerald
                          : (royalReady ? PixelColors.goldDark : const Color(0xFF241736)),
                      borderColor: royalClaimed
                          ? const Color(0xFFA8F46E)
                          : (royalReady ? PixelColors.gold : PixelColors.violet),
                      onPressed: royalReady
                          ? () async {
                              if (await save.claimPassTier(t.tier, royal: true)) {
                                AudioManager.instance.playSfx('chest', volume: 0.45);
                                _toast(
                                  'Royal Tier ${t.tier}: +${t.royalGold}G +${t.royalVipPoints} VIP Pts!',
                                );
                              }
                            }
                          : null,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}
