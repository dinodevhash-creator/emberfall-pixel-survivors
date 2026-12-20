# Google Play Console — In-App Products Setup Guide (v1.4.0)

Aplikasi **Emberfall: Pixel Survivors** (`com.emberfall.pixelsurvivors`) menggunakan **Google Play Billing** (`in_app_purchase`) untuk 6 Item RPG Equipment, 1 Emperor's Relic Bundle, dan 5 Tier VIP Level.

## Cara Mengaktifkan Pembayaran Uang Asli di Play Store
1. Unggah **`Emberfall-Pixel-Survivors-v1.4.0.aab`** (100% Google Play Billing asli, **tanpa sandbox**) ke Google Play Console (track *Internal Testing* terlebih dahulu agar menu *Monetize → Products* terbuka).
2. Buka **Google Play Console → Monetize → Products → In-app products → Create product**.
3. Daftarkan **12 Product ID** berikut (semua bertipe **One-time product / Non-consumable** — aktifkan status **Active**):

| Product ID *(Wajib persis sama)* | Nama Produk | Rekomendasi Harga (IDR / USD) | Isi / Efek di Game |
|---|---|---|---|
| `rpg_sunfire_blade` | Sunfire Greatsword (RPG Weapon) | Rp 19.000 / $1.49 | +25% ATK, +8% Crit, +150 VIP Pts |
| `rpg_dragonscale_armor` | Dragonscale Plate (RPG Armor) | Rp 19.000 / $1.49 | +60 HP, +1.2 HP/s Regen, +12% DEF, +150 VIP Pts |
| `rpg_archmage_crown` | Crown of the Archmage (RPG Helm) | Rp 15.000 / $0.99 | -12% CDR, +20% XP, +100 VIP Pts |
| `rpg_shadow_greaves` | Hermes Shadow Greaves (RPG Boots) | Rp 15.000 / $0.99 | +18% Speed, +35% Magnet, +100 VIP Pts |
| `rpg_ring_greed` | Ring of Eternal Greed (RPG Ring) | Rp 25.000 / $1.99 | +35% Gold, +10% Crit, +25% Crit DMG, +200 VIP Pts |
| `rpg_phoenix_amulet` | Phoenix Soul Amulet (RPG Amulet) | Rp 29.000 / $2.49 | +1 Extra Revive, +40 HP, +15% ATK, +250 VIP Pts |
| `rpg_emperor_bundle` | Emperor's Relic Pack (All 6 Gear) | Rp 79.000 / $5.99 | Semua 6 Item RPG + 1.500 Gold + 700 VIP Pts |
| `vip_tier_1` | VIP 1 — Iron Patron | Rp 15.000 / $0.99 | VIP 1 Perks + 300 Gold |
| `vip_tier_2` | VIP 2 — Silver Vanguard | Rp 29.000 / $1.99 | VIP 2 Perks + 600 Gold |
| `vip_tier_3` | VIP 3 — Golden Champion | Rp 49.000 / $3.49 | VIP 3 Perks + 1.000 Gold + Harian 250G |
| `vip_tier_4` | VIP 4 — Crimson Warlord | Rp 79.000 / $5.99 | VIP 4 Perks + 1.800 Gold + Harian 500G |
| `vip_tier_5` | VIP 5 — Ember Sovereign | Rp 129.000 / $9.99 | VIP 5 Perks + 3.500 Gold + Start Lv.2 + Harian 1.000G |

4. Di **Play Console → Setup → License testing**, masukkan Gmail Anda (`dinodevhash@gmail.com`) agar Anda bisa mengetes transaksi Play Billing asli di track Internal Testing tanpa dikenai tagihan kartu.
5. Pastikan **App Content → Data safety** mencantumkan *Purchase history* dikelola oleh Google Play Billing (sudah tercantum di Privacy Policy HTTPS Anda).
