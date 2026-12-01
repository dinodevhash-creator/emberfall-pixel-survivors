# Google Play Store Listing — **Emberfall: Pixel Survivors**

Dokumen ini berisi seluruh teks ASO (App Store Optimization), metadata, dan panduan kepatuhan yang siap disalin langsung ke **Google Play Console**.

---

## 1. Metadata Dasar
- **App Name (maks. 30 karakter)**: `Emberfall: Pixel Survivors` *(26 karakter)*
- **Application ID**: `com.emberfall.pixelsurvivors`
- **Category**: `Games` → `Action` (sub-genre: Roguelike / Bullet Heaven)
- **Tags**: Pixel art, Roguelike, Action, Offline, Single player, Retro, Arcade
- **Pricing**: Free (0 iklan, 0 pembelian dalam aplikasi / 100% gratis & offline)
- **Content Rating (IARC)**: Fantasy Violence ringan (pixel art), tanpa darah realistis, tanpa judi, tanpa interaksi pengguna/chat → estimasi **PEGI 7 / ESRB E / Everyone / 7+**

---

## 2. Store Listing — Bahasa Indonesia (`id`)

### Short Description (maks. 80 karakter)
> Bertahan dari gelombang monster pixel, evolusi senjata & taklukkan boss 1 tangan! *(80 karakter)*

### Full Description
```text
🔥 BERTAHAN HIDUP DI TENGAH GELOMBANG MONSTER PIXEL! 🔥

Emberfall: Pixel Survivors adalah game Action Roguelike / Bullet Heaven bergaya pixel art 16-bit yang dirancang khusus untuk kontrol SATU TANGAN dalam mode portrait. Gerakkan pahlawanmu, serang secara otomatis, kumpulkan kristal XP, dan bangun kombinasi senjata tak terhentikan!

⚔️ FITUR UTAMA
• Kontrol 1 Tangan Super Responsif: Geser di mana saja pada layar dengan floating joystick halus — nyaman dimainkan kapan saja.
• 6 Senjata Aktif + 6 Evolusi Maksimal: Gabungkan Ember Bolt, Orbital Runes, Arc Lightning, Frost Nova, Shadow Kunai, dan Holy Ground dengan Relic pasif pasangannya untuk membuka evolusi dahsyat (Inferno Barrage, Solar Tempest, Storm Sovereign, Absolute Zero, Phantom Volley, Sanctuary Blaze).
• 3 Pahlawan Pixel Unik: Mainkan Kael the Pyromancer, Lyra the Frostblade, dan Vex the Stormcaller — masing-masing dengan senjata awal & bonus statistik berbeda.
• 3 Arena Bioma Gelap: Taklukkan Ashen Crypt, Cursed Forest, dan Obsidian Citadel dengan bonus Gold lebih besar.
• Mini-Boss, Peti Harta & Final Boss: Kalahkan Bone Warden untuk membuka Treasure Chest berisi 2–3 upgrade sekaligus, lalu hadapi Crimson Dreadlord di menit ke-5!
• Endless Mode & Sanctuary Armory: Setelah menang, lanjutkan ke Endless Mode untuk memecahkan rekor, dan belanjakan Gold untuk upgrade permanen (Max HP, Attack, Speed, XP, Gold, hingga Second Wind Revive).
• Grafis Pixel Art Tajam & Musik 8-Bit Chiptune Asli: Tanpa blur, 60fps mulus, lengkap dengan tombol mute BGM/SFX.
• 100% Offline & Ramah Privasi: Tidak butuh internet, tanpa iklan mengganggu, tanpa pelacakan data pribadi.

Siapkah kamu bertahan hidup hingga detik terakhir? Unduh Emberfall: Pixel Survivors sekarang!
```

---

## 3. Store Listing — English (`en-US`)

### Short Description (max 80 chars)
> 1-hand pixel roguelike! Evolve 6 weapons, crush hordes & defeat the Dreadlord. *(78 chars)*

### Full Description
```text
🔥 SURVIVE THE ENDLESS PIXEL HORDE! 🔥

Emberfall: Pixel Survivors is a crisp 16-bit dark-fantasy Action Roguelike / Bullet Heaven crafted for effortless ONE-HAND portrait play. Dodge relentless monster swarms, unleash automatic arcane weapons, collect XP gems, and forge unstoppable weapon evolutions!

⚔️ KEY FEATURES
• Smooth 1-Hand Portrait Controls: Floating virtual joystick appears wherever your thumb touches.
• 6 Weapons + 6 Ultimate Evolutions: Pair Ember Bolt, Orbital Runes, Arc Lightning, Frost Nova, Shadow Kunai, and Holy Ground with matching Passive Relics to awaken game-changing evolutions.
• 3 Unlockable Pixel Heroes: Master Kael the Pyromancer, Lyra the Frostblade, and Vex the Stormcaller.
• 3 Atmospheric Arenas: Battle across Ashen Crypt, Cursed Forest, and Obsidian Citadel.
• Mini-Bosses, Treasure Chests & Final Boss: Slay elite Bone Wardens for multi-upgrade chests and confront the Crimson Dreadlord at 05:00 — then push your limits in Endless Mode!
• Permanent Sanctuary Armory: Spend earned Gold on lasting upgrades including Vitality, Might, Stride, Wisdom, Greed, and Second Wind Revival.
• Crisp Pixel Art & Authentic 8-Bit Chiptune Soundtrack: Silky 60fps performance with independent music and SFX toggles.
• 100% Offline & Zero Tracking: Play anywhere with no internet connection, no forced ads, and no personal data collection.
```

---

## 4. Panduan Pengisian Form **Data Safety** Google Play Console

Karena aplikasi ini **100% offline** tanpa SDK iklan, tanpa analytics pihak ketiga, dan tanpa login server:
1. **Does your app collect or share any of the required user data types?** → Pilih **No**.
2. **Data stored locally**: Progres game (Gold, upgrade Armory, skor terbaik, pengaturan suara) disimpan 100% lokal di perangkat pemain menggunakan `SharedPreferences` dan tidak pernah dikirim ke luar perangkat.
3. **Privacy Policy URL**: Host file `play_store_assets/privacy_policy.html` (misalnya melalui GitHub Pages gratis) dan masukkan URL-nya pada menu *App content → Privacy policy*.
