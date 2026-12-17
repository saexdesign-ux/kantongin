# Panduan Supabase untuk Kantongin (versi terbaru)

## Yang berubah dibanding panduan lama
- **Kunci API:** `anon` dan `service_role` (kunci panjang berawalan `eyJ…`) kini versi lama dan dijadwalkan dihentikan akhir 2026. Gunakan **Publishable key** (`sb_publishable_…`) untuk aplikasi, dan **Secret key** (`sb_secret_…`) hanya untuk server.
- **Tabel baru tidak otomatis terbuka ke API.** Di proyek baru, tabel di schema `public` harus diberi `GRANT` eksplisit, kalau tidak akan muncul error `permission denied` (kode 42501). `supabase/schema.sql` sudah memuat GRANT ini.
- Pengaturan "Confirm email" kini ada di dalam bagian **Email** pada Sign In / Providers.
Nama menu bisa sedikit bergeser mengikuti pembaruan dashboard. Kalau berbeda, cari nama menunya di kolom pencarian dashboard.

## Langkah 1: Buat proyek
1. Masuk ke supabase.com/dashboard, lalu **New project**.
2. Isi nama proyek (misal `kantongin`), **Database password** (simpan baik-baik), dan Region terdekat (Singapore).
3. Jika muncul pilihan **Automatically expose new tables**, boleh dibiarkan sesuai bawaan. Skema kita mengatur GRANT sendiri sehingga aman untuk keduanya.
4. Klik **Create new project**, tunggu beberapa menit sampai siap.

## Langkah 2: Buat tabel dan aturan keamanan
1. Menu **SQL Editor** > **New query**.
2. Tempel seluruh isi `supabase/schema.sql`, klik **Run**. Hasil yang benar: "Success. No rows returned".
3. Cek di **Table Editor**: tabel `profiles` dan `app_data` muncul dengan label RLS aktif.

## Langkah 3: Ambil URL dan Publishable key
1. Klik tombol **Connect** di bagian atas dashboard proyek. **Project URL** (bentuk `https://xxxx.supabase.co`) ada di sana.
2. Untuk kunci: **Project Settings** > **API Keys** > tab **Publishable and secret API keys**.
   - Jika belum ada, klik **Create new API Keys**. Ini aman, kunci lama tetap berfungsi.
3. Salin **Publishable key** (`sb_publishable_…`).
4. **Jangan** pakai Secret key (`sb_secret_…`) atau `service_role` di aplikasi. Kunci itu melewati semua aturan keamanan.

## Langkah 4: Pasang di aplikasi
Buka `www/index.html`, cari baris berikut dan isi:

    var SB_URL="https://xxxx.supabase.co",SB_KEY="sb_publishable_xxxxxxxx";

Publishable key memang aman berada di dalam aplikasi, karena data dilindungi RLS.

## Langkah 5: Atur pendaftaran
1. **Authentication** > **Sign In / Providers** > buka bagian **Email**.
2. **Confirm email:**
   - *Aktif (disarankan):* pengguna harus klik tautan di email sebelum bisa masuk, jadi email pasti valid.
   - *Nonaktif:* pengguna langsung masuk setelah daftar. Pengaturan ini hanya berlaku untuk pendaftar baru.
3. Layanan email bawaan Supabase jumlah kirimnya sangat terbatas. Sebelum dirilis ke banyak orang, pasang **Custom SMTP** (menu Authentication, bagian Emails/SMTP) memakai layanan email Anda.
4. **Authentication** > **URL Configuration**: isi **Site URL** dengan alamat web Anda (jika ada).
5. Catatan: tombol "Lupa kata sandi" mengirim tautan reset ke email, tetapi aplikasi belum punya halaman untuk menyetel sandi baru. Sementara itu, admin bisa mengatur ulang lewat **Authentication** > **Users**. Fitur reset di dalam aplikasi bisa ditambahkan nanti.

## Langkah 6: Uji coba
1. Bangun dan pasang APK (lihat `README.md`).
2. Daftar dengan email asli, lalu masuk.
3. Catat satu transaksi, tunggu sekitar 1 detik.
4. Di dashboard: **Table Editor** > `app_data` harus ada 1 baris, dan `profiles` berisi nama, email, serta HP Anda.
5. Masuk dengan akun yang sama di HP lain, data harus muncul.

## Melihat data pengguna (admin)
- **Authentication** > **Users:** daftar semua akun, bisa reset atau hapus.
- **Table Editor** > `profiles`: nama, email, HP, waktu persetujuan.
- **SQL Editor:** query contoh ada di bagian bawah `schema.sql`.
Dashboard Supabase berjalan sebagai admin, jadi Anda bisa melihat semua baris, sedangkan pengguna biasa hanya melihat datanya sendiri.

## Masalah umum
| Gejala | Penyebab dan solusi |
|---|---|
| `permission denied for table …` (42501) | GRANT belum berjalan. Jalankan ulang bagian 3 di `schema.sql`. |
| `Invalid API key` | Kunci salah salin, atau memakai kunci proyek lain. Pakai Publishable key proyek ini. |
| `Failed to fetch` | Project URL salah ketik, atau HP tidak ada internet. |
| `Email not confirmed` | Pengguna belum klik tautan verifikasi, atau Confirm email diaktifkan setelah akun dibuat. |
| Pendaftaran berhasil tapi tidak ada email | Batas kirim email bawaan tercapai. Pasang Custom SMTP. |
| Data tidak tersinkron | Periksa `app_data` di Table Editor dan pastikan RLS policy dari `schema.sql` terpasang. |

## Keamanan
- Secret key hanya untuk server. Jika bocor, buat yang baru di **Project Settings** > **API Keys**, ganti, lalu hapus yang lama.
- Setelah semuanya berjalan, nonaktifkan kunci lama (`anon` dan `service_role`) di tab Legacy API Keys. Langkah ini bisa dibalik jika ada yang terlewat.
- Aplikasi ini menyimpan data pribadi dan keuangan, jadi siapkan Kebijakan Privasi (UU PDP) sebelum dirilis ke Play Store.
