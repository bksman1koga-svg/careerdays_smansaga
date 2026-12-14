# Career Days: Kehadiran Alumni

Web statis (HTML + JS) dengan database **Supabase**, disimpan di **GitHub**, dan tayang di **Vercel**.

## 1. Siapkan Supabase
1. Buat project di https://supabase.com.
2. Buka **SQL Editor**, tempel seluruh isi `supabase.sql`, lalu **Run**.
3. Buka **Authentication > Users > Add user**, buat 1 akun admin (email + password, centang Auto Confirm).
4. Buka **Authentication > Sign In / Providers** (atau Settings), matikan **Allow new users to sign up**. Ini penting agar hanya akun yang Anda buat yang menjadi admin.
5. Buka **Project Settings > API**, salin **Project URL** dan **anon public key**.

## 2. Isi konfigurasi
Edit `config.js`, ganti `SUPABASE_URL` dan `SUPABASE_ANON_KEY` dengan nilai dari langkah 1.
(Anon key aman berada di kode publik; data dijaga oleh aturan RLS di `supabase.sql`. Jangan pernah memakai `service_role` key di sini.)

## 3. Unggah ke GitHub
```bash
cd career-days-app
git init
git add .
git commit -m "Career Days"
git branch -M main
git remote add origin https://github.com/USERNAME/career-days.git
git push -u origin main
```

## 4. Deploy di Vercel
1. Buka https://vercel.com/new dan impor repository GitHub tadi.
2. **Framework Preset:** Other. Kosongkan Build Command dan Output Directory.
3. Klik **Deploy**. Setiap `git push` ke `main` otomatis memperbarui situs.

## Hak akses
| Siapa | Bisa |
|---|---|
| Alumni (tanpa login) | Melihat dashboard, agenda, tata tertib; mengisi kehadiran |
| Admin (login di menu Pengaturan) | Melihat dan mengelola daftar peserta, tandai hadir, hapus, ubah identitas sekolah dan logo, unduh CSV/Excel/PDF |

Aturan wajib KTM untuk Pemateri Kelas dan Pemateri Beasiswa dicek di form dan juga di database.
