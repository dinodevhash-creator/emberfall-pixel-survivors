# Emberfall: Pixel Survivors (`v1.2.0`)

Game **Action Roguelike / Bullet Heaven** bergaya *dark-fantasy pixel art* 16-bit untuk Android (mode Portrait 1 tangan), dibangun dengan **Flutter 3.50 + Flame Engine**, lengkap dengan Campaign Cerita 5 Babak, Movie Ending & Credits, Nightmare Mode, 15 Misi/Achievement, dan siap diunggah ke **Google Play Store**.

## Fitur Utama
- **Kontrol 1 Tangan Portrait**: Floating virtual joystick muncul di titik sentuh ibu jari, plus dukungan keyboard (`WASD` / panah) di Web.
- **5-Act Story Campaign (*"The Shattered Ember"*)**: Prolog bergaya RPG pixel, Briefing & Epilog tiap babak, dialog Boss/Hero dinamis in-game, **Kronik Valen** (10 Bestiary & Biografi Hero), switch bahasa **ID / EN**, serta **Movie Ending & Rolling Film Credits + Adegan Pasca-Kredit** setelah menamatkan Act V!
- **5 Arena Bioma & 3 Final Boss**: *Ashen Crypt* (5m), *Cursed Forest* (5m), *Obsidian Citadel* (5m), *Frozen Sanctum* (7m — **Glacial Sovereign**), dan *Abyssal Rift* (8m — **Malakor Ascended**).
- **6 Senjata Aktif + 6 Evolusi**: *Ember Bolt* → *Inferno Barrage*, *Orbital Runes* → *Solar Tempest*, *Arc Lightning* → *Storm Sovereign*, *Frost Nova* → *Absolute Zero*, *Shadow Kunai* → *Phantom Volley*, *Holy Ground* → *Sanctuary Blaze*.
- **6 Relic Pasif & 3 Hero Unlockable**: *Kael the Pyromancer*, *Lyra the Frostblade*, *Vex the Stormcaller*.
- **Nightmare Mode (+100% Gold & Epilog Rahasia) + Endless Mode**.
- **15 Misi & Gelar Penyintas + Sanctuary Armory**: Upgrade permanen berbasis Gold termasuk *Second Wind Revive*.
- **100% Offline & Bebas Pelacakan**: Zero izin sensitif, tanpa iklan/analytics pihak ketiga.

## Perintah Penting
```bash
# Regenerasi aset pixel art (48 file) & audio chiptune 8-bit (15 file)
python3 tools/generate_sprites.py
python3 tools/generate_audio.py

# Analisis statis & 21 test otomatis
flutter analyze
flutter test

# Build rilis Google Play Store (.aab) & uji perangkat (.apk)
flutter build appbundle --release
flutter build apk --release
```

## Privacy Policy & Support
- **Privacy Policy**: `https://dinodevhash-creator.github.io/emberfall-pixel-survivors/privacy_policy.html`
- **Support Contact**: `dinodevhash@gmail.com`
