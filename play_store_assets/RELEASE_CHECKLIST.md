# Checklist Unggah ke Google Play Console — **Emberfall: Pixel Survivors**

Ikuti langkah berikut untuk mempublikasikan game Anda ke Google Play Store tanpa hambatan:

## 1. Amankan Keystore & Ganti Identitas (Jika Perlu)
- [ ] **Cadangkan Upload Keystore**: Simpan file `android/app/upload-keystore.jks` dan `android/key.properties` di tempat aman (Google Drive terenkripsi / Password Manager). *Catatan: Jangan pernah commit file `.jks` atau `key.properties` ke repo publik!*
- [ ] *(Opsional)* Jika ingin memakai Application ID milik studio Anda sendiri:
  1. Ubah `applicationId` di `android/app/build.gradle.kts` (mis. `com.namastudio.emberfall`).
  2. Jalankan ulang `flutter build appbundle --release`.

## 2. File Build Rilis yang Sudah Siap
- **Google Play Console (Wajib `.aab`)**:
  `build/app/outputs/bundle/release/app-release.aab`
- **Uji Langsung di HP Android (`.apk`)**:
  `build/app/outputs/flutter-apk/app-release.apk`

## 3. Siapkan Halaman Privacy Policy
- [ ] Edit email kontak pada `play_store_assets/privacy_policy.html`.
- [ ] Unggah file tersebut ke GitHub Pages / Netlify / website pribadi agar mendapatkan tautan HTTPS publik.

## 4. Isi Google Play Console
1. **Create App**: Pilih *Game*, *Free*, bahasa default Indonesia atau Inggris.
2. **App Content**:
   - **Privacy Policy**: Masukkan URL HTTPS dari langkah #3.
   - **App Access**: All functionality is available without special access.
   - **Ads**: No, my app does not contain ads.
   - **Content Rating (IARC)**: Isi kuesioner (Fantasy pixel violence ringan, tanpa pembelian/chat).
   - **Target Audience**: Sesuaikan target usia (mis. 9+ atau 13+).
   - **Data Safety**: Pilih *No* (tidak mengumpulkan/membagikan data pengguna).
3. **Main Store Listing**:
   - Salin judul, deskripsi singkat, dan deskripsi lengkap dari `play_store_assets/store_listing_id_en.md`.
   - Unggah **App Icon**: `play_store_assets/icon_512x512.png`.
   - Unggah **Feature Graphic**: `play_store_assets/feature_graphic_1024x500.png`.
   - Unggah **Phone Screenshots** (portrait): seluruh file PNG di `play_store_assets/screenshots/`.
4. **Testing & Production**:
   - Buka **Internal Testing** → Create New Release → aktifkan **Play App Signing** → unggah `app-release.aab`.
   - Uji di perangkat Android Anda, lalu lanjutkan ke **Closed Testing** (akun personal baru membutuhkan 12 tester selama 14 hari) sebelum **Production Release**.
