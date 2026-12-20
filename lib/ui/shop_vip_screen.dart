import 'package:material_ui/material_ui.dart';

import '../game/data/rpg_shop_data.dart';
import '../game/systems/audio_manager.dart';
import '../game/systems/iap_service.dart';
import '../game/systems/save_manager.dart';
import 'pixel_theme.dart';

class ShopVipScreen extends StatefulWidget {
  final SaveManager saveManager;
  final int initialTab;

  const ShopVipScreen({
    super.key,
    required this.saveManager,
    this.initialTab = 0,
  });

  @override
  State<ShopVipScreen> createState() => _ShopVipScreenState();
}

class _ShopVipScreenState extends State<ShopVipScreen> {
  late int _tabIndex;

  @override
  void initState() {
    super.initState();
    _tabIndex = widget.initialTab.clamp(0, 1);
  }

  void _showNotice(String message, {Color color = PixelColors.gold}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: PixelColors.panelDark,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            side: BorderSide(color: color, width: 2),
          ),
          content: Text(
            message,
            style: pixelText(size: 11, color: color),
          ),
        ),
      );
  }

  Future<void> _handlePurchase(String productId, String label) async {
    AudioManager.instance.playSfx('click');
    final lang = widget.saveManager.storyLanguage;
    final en = lang == 'en';
    final outcome = await IapService.instance.buyProduct(productId);
    if (!mounted) return;

    switch (outcome) {
      case IapOutcome.purchasedSandbox:
        AudioManager.instance.playSfx('level_up', volume: 0.45);
        _showNotice(
          en
              ? '[SANDBOX] $label unlocked & equipped!'
              : '[SANDBOX] $label berhasil dibuka & dipasang!',
          color: PixelColors.emerald,
        );
      case IapOutcome.started:
        _showNotice(
          en
              ? 'Opening Google Play Billing...'
              : 'Membuka pembayaran Google Play...',
          color: PixelColors.cyan,
        );
      case IapOutcome.productNotPublished:
        _showNotice(
          en
              ? 'Product "$productId" is not yet active on Google Play Console.'
              : 'Produk "$productId" belum didaftarkan di Google Play Console.',
          color: PixelColors.ember,
        );
      case IapOutcome.storeUnavailable:
        _showNotice(
          en
              ? 'Google Play Store billing is unavailable on this device.'
              : 'Google Play Billing tidak tersedia di perangkat ini.',
          color: PixelColors.crimson,
        );
      case IapOutcome.failed:
        _showNotice(
          en ? 'Purchase could not be completed.' : 'Pembelian gagal diproses.',
          color: PixelColors.crimson,
        );
    }
  }

  Future<void> _handleRestore() async {
    AudioManager.instance.playSfx('click');
    final en = widget.saveManager.storyLanguage == 'en';
    final ok = await IapService.instance.restorePurchases();
    _showNotice(
      ok
          ? (en ? 'Purchase restoration requested.' : 'Pemulihan pembelian dijalankan.')
          : (en ? 'Store unavailable to restore.' : 'Toko tidak tersedia untuk pemulihan.'),
      color: ok ? PixelColors.cyan : PixelColors.crimson,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([widget.saveManager, IapService.instance]),
      builder: (context, _) {
        final save = widget.saveManager;
        final iap = IapService.instance;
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
                          en ? 'ROYAL SHOP & VIP' : 'TOKO RPG & VIP',
                          overflow: TextOverflow.ellipsis,
                          style: pixelText(size: 16, color: PixelColors.gold, letterSpacing: 1.4),
                        ),
                      ),
                      GestureDetector(
                        onTap: iap.isBusy ? null : _handleRestore,
                        child: PixelPanel(
                          color: PixelColors.panelMid,
                          borderColor: PixelColors.cyan,
                          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
                          child: Text(
                            en ? 'RESTORE' : 'PULIHKAN',
                            style: pixelText(size: 10, color: PixelColors.cyan),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                if (iap.isSandboxMode)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 2, 14, 6),
                    child: PixelPanel(
                      color: const Color(0xFF2D1E0B),
                      borderColor: PixelColors.gold,
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      child: Row(
                        children: [
                          const Icon(Icons.science, color: PixelColors.gold, size: 15),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              en
                                  ? 'TEST SANDBOX APK: Tap any item or VIP to simulate purchase instantly.'
                                  : 'APK SANDBOX UJI COBA: Ketuk item / VIP untuk simulasi beli langsung.',
                              style: pixelText(size: 9, color: PixelColors.gold, weight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                // Tab Bar
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 4, 14, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: PixelButton(
                          label: en ? 'RPG GEAR (6)' : 'ITEM RPG (6)',
                          icon: Icons.auto_awesome,
                          height: 40,
                          fontSize: 11,
                          color: _tabIndex == 0 ? PixelColors.ember : PixelColors.panelDark,
                          borderColor: _tabIndex == 0 ? PixelColors.gold : PixelColors.borderLight,
                          onPressed: () {
                            AudioManager.instance.playSfx('click');
                            setState(() => _tabIndex = 0);
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: PixelButton(
                          label: 'VIP HALL (${save.vipLevel}/5)',
                          icon: Icons.workspace_premium,
                          height: 40,
                          fontSize: 11,
                          color: _tabIndex == 1 ? PixelColors.violet : PixelColors.panelDark,
                          borderColor: _tabIndex == 1 ? PixelColors.gold : PixelColors.borderLight,
                          onPressed: () {
                            AudioManager.instance.playSfx('click');
                            setState(() => _tabIndex = 1);
                          },
                        ),
                      ),
                    ],
                  ),
                ),

                // Content
                Expanded(
                  child: _tabIndex == 0
                      ? _buildRpgGearTab(save, iap, lang)
                      : _buildVipTab(save, iap, lang),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildRpgGearTab(SaveManager save, IapService iap, String lang) {
    final en = lang == 'en';
    final total = save.totalPremiumBonus;
    final bundlePrice = iap.localizedPrice(
      kEmperorBundleProductId,
      en ? '\$5.99' : 'Rp 79.000',
    );

    return ListView(
      key: const ValueKey('rpg_gear_tab'),
      padding: const EdgeInsets.fromLTRB(14, 2, 14, 24),
      children: [
        // Equipped RPG Loadout & Combined Bonus Sheet
        PixelPanel(
          color: PixelColors.panelDark,
          borderColor: PixelColors.gold,
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      en ? 'RPG EQUIPMENT LOADOUT' : 'SLOT EQUIPMENT RPG',
                      overflow: TextOverflow.ellipsis,
                      style: pixelText(size: 10.5, color: PixelColors.gold),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${save.equippedRpgItems.length}/6 ${en ? "EQUIPPED" : "TERPASANG"}',
                    style: pixelText(size: 9.5, color: PixelColors.cyan),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: kRpgItems.map((item) {
                  final equipped = save.isRpgItemEquipped(item.id);
                  final owned = save.ownsRpgItem(item.id);
                  return Expanded(
                    child: GestureDetector(
                      onTap: owned
                          ? () {
                              AudioManager.instance.playSfx('click');
                              save.toggleEquipRpgItem(item.id);
                            }
                          : null,
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        padding: const EdgeInsets.symmetric(vertical: 5),
                        decoration: BoxDecoration(
                          color: equipped
                              ? item.accentColor.withValues(alpha: 0.22)
                              : PixelColors.bgDeep,
                          border: Border.all(
                            color: equipped
                                ? item.accentColor
                                : (owned ? PixelColors.borderLight : const Color(0xFF2B223C)),
                            width: equipped ? 2 : 1,
                          ),
                        ),
                        child: Column(
                          children: [
                            Opacity(
                              opacity: owned ? (equipped ? 1.0 : 0.45) : 0.22,
                              child: PixelSpriteIcon(assetName: item.iconAsset, size: 26),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              item.slot.name.substring(0, 3).toUpperCase(),
                              style: pixelText(
                                size: 7.5,
                                color: equipped ? item.accentColor : PixelColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 9),
              Wrap(
                spacing: 6,
                runSpacing: 5,
                children: [
                  _StatChip('ATK +${(total.damageMult * 100).round()}%', PixelColors.ember),
                  _StatChip('DEF +${(total.damageReduction * 100).round()}%', PixelColors.crimson),
                  _StatChip('HP +${total.maxHp.round()}', PixelColors.emerald),
                  _StatChip('CRIT +${(total.critChance * 100).round()}%', PixelColors.gold),
                  _StatChip('SPD +${(total.moveSpeedMult * 100).round()}%', PixelColors.cyan),
                  _StatChip('CDR -${(total.cooldownReduction * 100).round()}%', PixelColors.violet),
                  _StatChip('GOLD +${(total.goldMult * 100).round()}%', PixelColors.gold),
                  _StatChip('XP +${(total.xpMult * 100).round()}%', PixelColors.cyan),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),

        // Emperor's Relic Bundle (All 6 RPG Items)
        if (!save.ownsAllRpgItems) ...[
          PixelPanel(
            color: const Color(0xFF28163E),
            borderColor: PixelColors.gold,
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const PixelSpriteIcon(assetName: 'icon_vip_crown.png', size: 34),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            en
                                ? "EMPEROR'S RELIC PACK (ALL 6 GEAR)"
                                : 'PAKET KAISAR (SEMUA 6 ITEM RPG)',
                            style: pixelText(size: 12, color: PixelColors.gold),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            en
                                ? 'Unlock all 6 RPG Equipment + 1,500 Gold + 700 VIP Pts (Save 35%!)'
                                : 'Buka semua 6 Equipment RPG + 1.500 Gold + 700 VIP Pts (Hemat 35%!)',
                            style: pixelText(
                              size: 9.5,
                              color: PixelColors.textPrimary,
                              weight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                PixelButton(
                  label: '${en ? "BUY BUNDLE" : "BELI PAKET"} — $bundlePrice',
                  icon: Icons.shopping_bag,
                  height: 40,
                  fontSize: 11,
                  color: PixelColors.ember,
                  borderColor: PixelColors.gold,
                  onPressed: iap.isBusy
                      ? null
                      : () => _handlePurchase(
                            kEmperorBundleProductId,
                            en ? "Emperor's Relic Pack" : 'Paket Kaisar',
                          ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],

        // 6 Individual Paid RPG Items
        ...kRpgItems.map((item) {
          final owned = save.ownsRpgItem(item.id);
          final equipped = save.isRpgItemEquipped(item.id);
          final price = iap.localizedPrice(item.productId, item.fallbackPrice(lang));

          return Padding(
            padding: const EdgeInsets.only(bottom: 9),
            child: PixelPanel(
              color: PixelColors.panelDark,
              borderColor: equipped
                  ? item.accentColor
                  : (owned ? PixelColors.borderLight : const Color(0xFF3E3156)),
              padding: const EdgeInsets.all(11),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: PixelColors.bgDeep,
                      border: Border.all(color: item.accentColor, width: 2),
                    ),
                    child: PixelSpriteIcon(assetName: item.iconAsset, size: 36),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                              color: item.accentColor.withValues(alpha: 0.22),
                              child: Text(
                                item.slot.label(lang),
                                style: pixelText(size: 8.5, color: item.accentColor),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '+${item.vipPointsReward} VIP',
                              style: pixelText(size: 8.5, color: PixelColors.gold),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item.name.of(lang).toUpperCase(),
                          style: pixelText(size: 12, color: PixelColors.textPrimary),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          item.statSummary.of(lang),
                          style: pixelText(
                            size: 9.5,
                            color: PixelColors.cyan,
                            weight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 96,
                    child: owned
                        ? PixelButton(
                            label: equipped
                                ? (en ? 'EQUIPPED' : 'DIPAKAI')
                                : (en ? 'EQUIP' : 'PAKAI'),
                            height: 38,
                            fontSize: 10,
                            color: equipped ? PixelColors.emerald : PixelColors.panelMid,
                            borderColor: equipped ? const Color(0xFFA8F46E) : PixelColors.cyan,
                            onPressed: () {
                              AudioManager.instance.playSfx('click');
                              save.toggleEquipRpgItem(item.id);
                            },
                          )
                        : PixelButton(
                            label: price,
                            height: 38,
                            fontSize: 10,
                            color: PixelColors.ember,
                            borderColor: PixelColors.gold,
                            onPressed: iap.isBusy
                                ? null
                                : () => _handlePurchase(item.productId, item.name.of(lang)),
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

  Widget _buildVipTab(SaveManager save, IapService iap, String lang) {
    final en = lang == 'en';
    final vipLevel = save.vipLevel;
    final currentTier = save.currentVipTier;
    final nextTier = vipLevel < 5 ? vipTierForLevel(vipLevel + 1) : null;
    final pct = nextTier != null
        ? (save.vipPoints / nextTier.requiredVipPoints).clamp(0.0, 1.0)
        : 1.0;
    final canClaimDaily = save.canClaimDailyVipGold();

    return ListView(
      key: const ValueKey('vip_hall_tab'),
      padding: const EdgeInsets.fromLTRB(14, 2, 14, 24),
      children: [
        // VIP Status & Daily Claim Card
        PixelPanel(
          color: const Color(0xFF211436),
          borderColor: currentTier?.badgeColor ?? PixelColors.gold,
          padding: const EdgeInsets.all(13),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const PixelSpriteIcon(assetName: 'icon_vip_crown.png', size: 40),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          currentTier != null
                              ? '${currentTier.badgeLabel} — ${currentTier.title.of(lang).toUpperCase()}'
                              : (en ? 'VIP 0 — FREE SURVIVOR' : 'VIP 0 — PENYINTAS REGULER'),
                          style: pixelText(
                            size: 13,
                            color: currentTier?.badgeColor ?? PixelColors.gold,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          nextTier != null
                              ? '${save.vipPoints} / ${nextTier.requiredVipPoints} VIP PTS → ${nextTier.badgeLabel}'
                              : (en ? 'MAX VIP SOVEREIGN REACHED!' : 'LEVEL VIP TERTINGGI TERCAPAI!'),
                          style: pixelText(
                            size: 10,
                            color: PixelColors.textMuted,
                            weight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 9),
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
                  child: Container(color: currentTier?.badgeColor ?? PixelColors.gold),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                en
                    ? 'Upgrade VIP directly below OR earn VIP Points from every RPG Gear purchase!'
                    : 'Naikkan VIP langsung di bawah ATAU kumpulkan VIP Points dari setiap beli Item RPG!',
                style: pixelText(size: 9.5, color: PixelColors.textMuted, weight: FontWeight.w600),
              ),
              if (save.vipDailyGoldAmount > 0) ...[
                const SizedBox(height: 10),
                PixelButton(
                  label: canClaimDaily
                      ? '${en ? "CLAIM DAILY VIP GOLD" : "KLAIM GOLD HARIAN VIP"} (+${save.vipDailyGoldAmount}G)'
                      : (en ? 'DAILY VIP GOLD CLAIMED ✓' : 'GOLD HARIAN VIP SUDAH DIKLAIM ✓'),
                  icon: Icons.card_giftcard,
                  height: 38,
                  fontSize: 10.5,
                  color: canClaimDaily ? PixelColors.goldDark : PixelColors.panelMid,
                  borderColor: canClaimDaily ? PixelColors.gold : PixelColors.borderLight,
                  onPressed: canClaimDaily
                      ? () async {
                          final earned = await save.claimDailyVipGold();
                          if (earned > 0) {
                            AudioManager.instance.playSfx('chest', volume: 0.45);
                            _showNotice(
                              en
                                  ? 'Claimed +$earned Daily VIP Gold!'
                                  : 'Berhasil klaim +$earned Gold Harian VIP!',
                              color: PixelColors.gold,
                            );
                          }
                        }
                      : null,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 10),

        // VIP 1 - 5 Cards
        ...kVipTiers.map((tier) {
          final unlocked = vipLevel >= tier.level;
          final price = iap.localizedPrice(tier.productId, tier.fallbackPrice(lang));

          return Padding(
            padding: const EdgeInsets.only(bottom: 9),
            child: PixelPanel(
              color: unlocked ? const Color(0xFF1D1730) : PixelColors.panelDark,
              borderColor: unlocked ? tier.badgeColor : PixelColors.borderLight,
              padding: const EdgeInsets.all(11),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: tier.badgeColor.withValues(alpha: 0.2),
                          border: Border.all(color: tier.badgeColor, width: 1.5),
                        ),
                        child: Text(
                          tier.badgeLabel,
                          style: pixelText(size: 11, color: tier.badgeColor),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          tier.title.of(lang).toUpperCase(),
                          style: pixelText(size: 12, color: PixelColors.textPrimary),
                        ),
                      ),
                      Text(
                        '${tier.requiredVipPoints} PTS',
                        style: pixelText(size: 9.5, color: PixelColors.textMuted),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    tier.perksSummary.of(lang),
                    style: pixelText(
                      size: 9.5,
                      color: PixelColors.cyan,
                      weight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          en
                              ? 'Instant Bonus: +${tier.instantGoldReward} Gold'
                              : 'Bonus Instan: +${tier.instantGoldReward} Gold',
                          style: pixelText(size: 9.5, color: PixelColors.gold),
                        ),
                      ),
                      SizedBox(
                        width: 124,
                        child: unlocked
                            ? PixelButton(
                                label: en ? 'ACTIVE ✓' : 'AKTIF ✓',
                                height: 34,
                                fontSize: 10,
                                color: PixelColors.emerald,
                                borderColor: const Color(0xFFA8F46E),
                                onPressed: null,
                              )
                            : PixelButton(
                                label: price,
                                height: 34,
                                fontSize: 10,
                                color: PixelColors.violet,
                                borderColor: tier.badgeColor,
                                onPressed: iap.isBusy
                                    ? null
                                    : () => _handlePurchase(
                                          tier.productId,
                                          '${tier.badgeLabel} ${tier.title.of(lang)}',
                                        ),
                              ),
                      ),
                    ],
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

class _StatChip extends StatelessWidget {
  final String label;
  final Color color;

  const _StatChip(this.label, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: PixelColors.bgDeep,
        border: Border.all(color: color.withValues(alpha: 0.7), width: 1),
      ),
      child: Text(
        label,
        style: pixelText(size: 8.5, color: color),
      ),
    );
  }
}
