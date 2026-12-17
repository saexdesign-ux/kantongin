# Kantongin by Insan Creative

## 1. Siapkan Supabase (login & database)
Ikuti **PANDUAN-SUPABASE.md** (versi terbaru: Publishable key, GRANT eksplisit, pengaturan email).
Ringkasnya: buat proyek, jalankan `supabase/schema.sql`, salin Project URL dan Publishable key ke `www/index.html`.

## 2. Bangun APK tanpa Android Studio (GitHub Actions)
1. Buat repositori GitHub baru, unggah seluruh isi folder ini (branch `main`).
2. Tab **Actions** > "Build APK" > Run workflow (otomatis juga berjalan tiap push).
3. Setelah selesai, unduh **kantongin-apk** dari bagian Artifacts, lalu pasang `app-debug.apk` di HP.

## 3. Bangun APK di komputer (opsional)
Butuh Node.js 18+, JDK 17, Android Studio.
    npm install && npm run copy
    npx cap add android && npx cap sync android
    npx cap open android   # Build > Build APK(s)

## 4. Rilis ke Play Store
APK debug hanya untuk uji coba. Untuk Play Store buat keystore, tanda tangani **AAB** (Build > Generate Signed Bundle), siapkan ikon, screenshot, dan **Kebijakan Privasi** (wajib karena aplikasi mengumpulkan data pribadi; sesuaikan dengan UU PDP).
