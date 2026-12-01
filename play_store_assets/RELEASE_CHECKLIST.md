# Checklist Unggah ke Google Play Console — **Emberfall: Pixel Survivors v1.2.0**

## 1. File Build Rilis Siap Unggah (`v1.2.0+3`, API 36, R8, 16 KB Aligned)
- **Google Play Console (Wajib `.aab`)**: `Emberfall-Pixel-Survivors-v1.0.0.aab` di folder Google Drive Anda *(berisi build terbaru `v1.2.0`, `versionCode=3`)* atau `build/app/outputs/bundle/release/app-release.aab`
- **Uji Langsung di HP Android (`.apk`)**: `Emberfall-Pixel-Survivors-v1.0.0.apk` di folder Google Drive Anda *(berisi build terbaru `v1.2.0`)*
- **Cadangan Keystore**: Folder privat `Keystore-RAHASIA` di Google Drive (`upload-keystore.jks` & `key.properties`) — **jangan pernah dibagikan ke publik!**

## 2. Aktifkan URL Privacy Policy (GitHub Pages — Gratis)
- Halaman `docs/privacy_policy.html` & `docs/index.html` sudah berisi email aktif **`dinodevhash@gmail.com`**.
- Pastikan **GitHub Pages** aktif di repositori `dinodevhash-creator/emberfall-pixel-survivors` (*Settings → Pages → Branch: `main`, Folder: `/docs`*).
- Gunakan URL HTTPS ini di Google Play Console:
  - **Privacy Policy URL**: `https://dinodevhash-creator.github.io/emberfall-pixel-survivors/privacy_policy.html`
  - **Developer Website**: `https://dinodevhash-creator.github.io/emberfall-pixel-survivors/`

## 3. Isi Google Play Console
1. **Create App**: Pilih *Game*, *Free*, bahasa default Indonesia atau Inggris.
2. **App Content**:
   - **Privacy Policy**: Masukkan URL HTTPS di atas.
   - **App Access**: All functionality is available without special access.
   - **Ads**: No, my app does not contain ads.
   - **Content Rating (IARC)**: Isi kuesioner (Fantasy pixel violence ringan, tanpa pembelian/chat).
   - **Target Audience**: Sesuaikan target usia (mis. 9+ atau 13+).
   - **Data Safety**: Pilih *No* (tidak mengumpulkan/membagikan data pengguna).
3. **Main Store Listing**:
   - Salin judul, deskripsi singkat, dan deskripsi lengkap **v1.2.0** dari `play_store_assets/store_listing_id_en.md`.
   - Unggah **App Icon**: `play_store_assets/icon_512x512.png`.
   - Unggah **Feature Graphic**: `play_store_assets/feature_graphic_1024x500.png`.
   - Unggah **Phone Screenshots** (portrait 1080×1920): 8 file PNG di `play_store_assets/screenshots/`.
4. **Testing & Production**:
   - Buka **Internal Testing** → Create New Release → aktifkan **Play App Signing** → unggah `.aab`.
   - Uji langsung 10–15 menit di HP Android Anda (cek kontrol 1 tangan & volume BGM/SFX).
   - Lanjutkan ke **Closed Testing** (akun personal baru wajib 12 tester opt-in selama 14 hari) → **Production Release**!
