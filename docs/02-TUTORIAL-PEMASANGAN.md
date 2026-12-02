# 02 — Tutorial Pemasangan Tahap 1 (Cloudflare + GitHub + Supabase, tanpa terminal)

Hasil akhir: situs di alamat `https://NAMA.pages.dev` yang menampilkan **tiga centang hijau** (Cloudflare, Database, Storage). Semuanya dikerjakan lewat browser.

> **Jujur soal pengujian:** kode ini belum bisa saya jalankan di akun Anda. SQL Postgres juga belum bisa saya jalankan di lingkungan saya (hanya saya tulis dan periksa manual). Karena itu **Bagian 6 (checklist)** adalah pembuktian sebenarnya. Jika ada error, salin pesannya ke saya. Tampilan dashboard dapat berbeda sedikit; cari tombol yang paling mirip.

Waktu: ±45–60 menit. Siapkan: email aktif, dan file `wedding-platform-tahap1.zip` yang sudah di-**ekstrak** (klik kanan → Extract All).

---

## Bagian 1 — Akun yang dibutuhkan
1. **GitHub** — github.com/signup
2. **Supabase** — supabase.com → *Start your project* (bisa masuk dengan akun GitHub)
3. **Cloudflare** — dash.cloudflare.com/sign-up

---

## Bagian 2 — Supabase: database dan storage

**2.1 Buat proyek**
1. Di dashboard Supabase klik **New project**.
2. *Name*: `wedding-platform`. *Database password*: klik **Generate**, lalu **simpan di pengelola kata sandi** (tidak bisa dilihat lagi). *Region*: pilih **Southeast Asia (Singapore)** (terdekat dengan Indonesia).
3. Klik **Create new project**, tunggu 1–2 menit sampai siap.

**2.2 Jalankan skema database**
1. Menu kiri → **SQL Editor** → **New query**.
2. Buka file `supabase/0001_init.sql` dari folder hasil ekstrak (pakai Notepad/VS Code), **Select All → Copy**.
3. Tempel (**Paste**) ke SQL Editor → klik **Run** (atau Ctrl+Enter).
4. Harus muncul **“Success. No rows returned”**. Jika ada error merah: salin teks error ke saya; jangan klik Run berulang-ulang.

> Bila sebagian tabel sudah terbuat lalu muncul “already exists”: jalankan `supabase/reset_dev.sql` (menghapus tabel aplikasi — aman karena belum ada data), lalu ulangi 2.2.

**2.3 (Opsional) Data contoh**
New query → tempel isi `supabase/seed_dev.sql` → Run. Isinya paket dan template contoh ber-label **[DEV]**.

**2.4 Pastikan hasilnya**
- Menu **Table Editor**: harus ada tabel `users`, `couples`, `invitations`, `plans`, dst. (21 tabel). Di dekat nama tabel harus terlihat label **RLS enabled**.
- Menu **Storage**: harus ada bucket **media** berlabel *Private*.

**2.5 Ambil dua nilai untuk frontend**
Menu **Project Settings** (ikon roda gigi) → **API** (atau *API Keys*):
- **Project URL** → bentuknya `https://abcdefgh.supabase.co`
- **Kunci publik**: salin **anon public** key (atau **publishable key** bila dashboard Anda memakai nama itu).

⚠️ **JANGAN** salin kunci **service_role / secret** ke mana pun pada tutorial ini. Kunci itu melewati semua proteksi.

---

## Bagian 3 — GitHub: simpan kode

1. github.com → **+** (kanan atas) → **New repository**. Nama: `wedding-platform`. Pilih **Private**. Jangan centang opsi README. Klik **Create repository**.
2. Di halaman repo kosong klik link **uploading an existing file**.
3. Buka folder hasil ekstrak, **pilih semua isinya** (`src`, `functions`, `supabase`, `docs`, `public`, `index.html`, `package.json`, `tsconfig.json`, `vite.config.ts`, `env.example`, `README.md`), lalu **seret ke jendela browser**. Seret *folder*-nya (bukan membuka isinya satu per satu) agar struktur folder terjaga.
4. Tunggu semua file selesai (daftar file muncul). Di kolom *Commit changes* klik **Commit changes**.
5. Periksa di halaman repo: harus terlihat folder `src`, `functions`, `supabase`, dan file `package.json` **di tingkat paling atas** (bukan di dalam folder lain bernama `wedding-platform`). Jika terlanjur ada folder pembungkus, hapus repo dan ulangi dengan menyeret *isi* folder, bukan folder pembungkusnya.

> Alternatif tanpa ekstrak manual: GitHub Codespaces (tombol **Code → Codespaces**) memberi editor di browser; tidak wajib.

---

## Bagian 4 — Cloudflare Pages: pasang situs

1. dash.cloudflare.com → **Workers & Pages** → **Create** → tab **Pages** → **Connect to Git**.
   - Jika dashboard Anda hanya menawarkan *Workers* dan tidak ada opsi Pages: Cloudflare sedang mengarahkan produknya ke Workers Static Assets. Hentikan di sini dan beri tahu saya; saya sesuaikan langkahnya.
2. Izinkan Cloudflare mengakses GitHub (**Only select repositories** → pilih `wedding-platform`) → pilih repo → **Begin setup**.
3. Isi pengaturan build:
   | Kolom | Isi |
   |---|---|
   | Project name | `wedding-platform` (jika sudah dipakai, tambah nama Anda) |
   | Production branch | `main` |
   | Framework preset | **Vite** (atau None) |
   | Build command | `npm run build` |
   | Build output directory | `dist` |
   | Root directory | *(kosong)* |
4. Buka **Environment variables (advanced)** → tambah tiga variabel:
   | Nama | Nilai |
   |---|---|
   | `VITE_SUPABASE_URL` | Project URL dari 2.5 |
   | `VITE_SUPABASE_ANON_KEY` | anon/publishable key dari 2.5 |
   | `NODE_VERSION` | `22` |
5. Klik **Save and Deploy**. Tunggu build (±1–3 menit) sampai **Success**. Klik link `https://….pages.dev`.

> Variabel berawalan `VITE_` ditanam ke situs **saat build**. Jika Anda mengubahnya nanti, lakukan **Deployments → Retry deployment** (atau push commit baru).

---

## Bagian 5 — Izinkan situs memanggil Supabase (tidak perlu pengaturan khusus)
Supabase API menerima panggilan dari browser dengan kunci publik, jadi tidak ada CORS yang perlu diatur. Pembatasan dilakukan oleh **RLS** di database.

---

## Bagian 6 — Checklist pengujian Tahap 1

Buka alamat `.pages.dev` Anda. Centang semua:

- [ ] Halaman tampil dengan judul “Fondasi Siap Diuji”
- [ ] Baris **Cloudflare (Pages Function)** → *Terhubung* (hijau)
- [ ] Baris **Database (Supabase Postgres)** → *Terhubung*, tertulis “Semua 21 tabel inti ditemukan”
- [ ] Baris **Penyimpanan** → *Terhubung*, “Bucket privat media tersedia”
- [ ] Buka `https://ALAMAT-ANDA.pages.dev/api/health` → muncul teks JSON berisi `"ok":true`
- [ ] Di Supabase **Table Editor**, semua tabel berlabel *RLS enabled*
- [ ] Bucket `media` berstatus *Private*
- [ ] Repo GitHub **Private** dan tidak ada kunci rahasia di dalam file apa pun
- [ ] Tidak ada kunci **service_role/secret** di Cloudflare Variables maupun di file GitHub (hanya URL dan anon/publishable key)

Isolasi data antar pasangan akan diuji otomatis di Tahap 2, setelah policy RLS dibuat.

---

## Bagian 7 — Pemecahan masalah

| Gejala | Penyebab | Solusi |
|---|---|---|
| Baris Database merah: “VITE_SUPABASE_URL … belum diisi” | Variabel belum diisi, atau belum build ulang | Cloudflare → proyek → **Settings → Variables and Secrets**; isi; lalu **Deployments → Retry deployment** |
| Merah: “Supabase menolak: Could not find the function public.health_check” | SQL 2.2 belum sukses | Ulangi 2.2; lihat pesan error SQL |
| Merah: “Tabel belum ada: …” | Skema sebagian | Jalankan `reset_dev.sql` lalu `0001_init.sql` |
| Merah: “Bucket media belum dibuat” | Bagian akhir SQL gagal | Ulangi 2.2 setelah reset |
| Merah: “Invalid API key” | Salah salin kunci (spasi/terpotong) atau memakai kunci tertukar | Salin ulang dari Project Settings → API; jangan pakai service_role |
| Baris Cloudflare merah di produksi | Folder `functions` tidak ter-upload | Cek repo GitHub: harus ada `functions/api/health.ts` |
| Build Cloudflare gagal | Versi Node/ file hilang | Pastikan `NODE_VERSION=22`; buka log build dan kirim ke saya |
| Halaman putih | `package.json` tidak di tingkat atas repo | Ulangi Bagian 3 langkah 5 |
| Proyek Supabase “Paused” | Paket gratis dijeda setelah 1 minggu tidak aktif | Buka dashboard Supabase → **Restore project** |

---

## Bagian 8 — Catatan penting
- **Biaya:** Cloudflare Pages dan Supabase memiliki paket gratis; batas Supabase Free: DB 500 MB, storage 1 GB, upload 50 MB/file, proyek dijeda setelah 1 minggu tanpa aktivitas, tanpa backup otomatis. Cek halaman harga resmi sebelum meluncurkan ke pelanggan.
- **Rahasia:** jangan bagikan Database password, kunci service_role, atau token apa pun. Kunci anon/publishable boleh.
- **Seed `[DEV]`:** hanya untuk percobaan.
- **Backup:** di paket gratis tidak ada backup otomatis. Untuk sementara, Supabase → **Database → Backups** (jika tersedia) atau ekspor tabel penting dari Table Editor (**Export to CSV**).

Setelah semua centang di Bagian 6 terpenuhi, katakan **“lanjut Tahap 2”** — kita pasang Supabase Auth, policy RLS multi-tenant, dan uji isolasi data antar pasangan.
