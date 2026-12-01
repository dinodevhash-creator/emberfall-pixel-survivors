# Emberfall: Pixel Survivors

Game **Action Roguelike / Bullet Heaven** bergaya *dark-fantasy pixel art* 16-bit untuk Android (mode Portrait 1 tangan), dibangun dengan **Flutter 3.50 + Flame Engine**, dan siap diunggah ke **Google Play Store**.

## Fitur Utama
- **Kontrol 1 Tangan Portrait**: Floating virtual joystick muncul di titik sentuh ibu jari, plus dukungan keyboard (`WASD` / panah) di Web.
- **6 Senjata Aktif + 6 Evolusi**: *Ember Bolt* → *Inferno Barrage*, *Orbital Runes* → *Solar Tempest*, *Arc Lightning* → *Storm Sovereign*, *Frost Nova* → *Absolute Zero*, *Shadow Kunai* → *Phantom Volley*, *Holy Ground* → *Sanctuary Blaze*.
- **6 Relic Pasif**: *Swift Boots*, *Vital Heart*, *Magnet Charm*, *Chrono Tome*, *Might Gauntlet*, *Crit Lens*.
- **3 Hero Unlockable**: *Kael the Pyromancer*, *Lyra the Frostblade*, *Vex the Stormcaller*.
- **3 Arena Bioma**: *Ashen Crypt*, *Cursed Forest*, *Obsidian Citadel*.
- **Mini-Boss, Treasure Chest, Final Boss & Endless Mode**: Kalahkan *Bone Warden* di menit `01:30` & `03:00` untuk Treasure Chest, dan *Crimson Dreadlord* di menit `05:00`, lalu lanjutkan ke **Endless Mode**.
- **Sanctuary Armory**: Upgrade permanen berbasis Gold (*Iron Vitality*, *Ember Might*, *Shadow Stride*, *Arcane Wisdom*, *Gilded Greed*, *Second Wind Revive*).
- **100% Offline & Bebas Pelacakan**: Zero izin sensitif, tanpa iklan/analytics pihak ketiga — ramah review *Data Safety* Google Play.

## Perintah Penting
```bash
# Regenerasi aset pixel art & audio chiptune 8-bit
python3 tools/generate_sprites.py
python3 tools/generate_audio.py

# Analisis statis & test otomatis
flutter analyze
flutter test

# Build rilis Google Play Store (.aab) & uji perangkat (.apk)
flutter build appbundle --release
flutter build apk --release
```

## Paket Kesiapan Google Play Store
Lihat folder [`play_store_assets/`](play_store_assets/):
- `icon_512x512.png` — Ikon Play Store 512×512 PNG
- `feature_graphic_1024x500.png` — Banner Feature Graphic 1024×500 PNG
- `screenshots/` — Screenshot gameplay portrait asli 1080×1920
- `store_listing_id_en.md` — Judul ASO, deskripsi singkat & lengkap (ID & EN), panduan *Data Safety*
- `privacy_policy.html` — Halaman Privacy Policy siap host
- `RELEASE_CHECKLIST.md` — Langkah unggah ke Google Play Console
