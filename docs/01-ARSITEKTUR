# 01 — Arsitektur (Tahap 1, versi Cloudflare + GitHub + Supabase)

Batasan Anda: hanya **Cloudflare**, **GitHub**, dan **Supabase**. Perubahan dari rancangan awal (D1/R2/Worker terpisah):

| Kebutuhan | Rancangan awal | Sekarang |
|---|---|---|
| Frontend | Cloudflare Pages | Cloudflare Pages (deploy otomatis dari GitHub) |
| Backend ringan (webhook, meta OG, endpoint server) | Worker terpisah | **Pages Functions** (folder `functions/`, satu repo, satu deploy) |
| Database | D1 (SQLite) | **Supabase Postgres** |
| Auth, verifikasi email, reset password | dibangun sendiri | **Supabase Auth** (bawaan) |
| Foto/video/musik | R2 | **Supabase Storage** (bucket privat `media`) |
| Deploy | terminal + wrangler | **tanpa terminal**: GitHub → Cloudflare, SQL lewat dashboard Supabase |

```
Browser ──► Cloudflare Pages (React + Vite)
   │            └─ Pages Functions /api/*  (rahasia server: webhook bayar, OG meta, aksi admin)
   └──────► Supabase  (Postgres + Auth + Storage, dilindungi Row Level Security)
GitHub ──► (push) ──► Cloudflare membangun & merilis otomatis
```

## Prinsip keamanan multi-tenant
- **RLS aktif di semua tabel.** Tahap 1 tanpa policy (akses publik hanya untuk katalog `plans` & `templates` aktif). Tahap 2 menambah policy berbasis kepemilikan `couple_id` yang diturunkan dari sesi login — bukan dari input browser.
- Kunci **anon/publishable** boleh di frontend (publik by design, dibatasi RLS). Kunci **service_role/secret** hanya di *Cloudflare Secrets* untuk Pages Functions — **tidak pernah** di frontend atau GitHub.
- Role (`couple`, `admin`, …) di tabel `users` tidak dapat diisi dari input pengguna (trigger `handle_new_user` selalu memberi `couple`).
- Harga, status pembayaran, dan entitlement paket divalidasi server (Tahap 7), bukan frontend.

## Dampak ke tahap berikutnya
- **Tahap 2:** registrasi/login/reset memakai Supabase Auth → *tidak butuh penyedia email terpisah* untuk pengujian (Supabase menyediakan email bawaan dengan batas kirim ketat; untuk produksi nanti perlu SMTP sendiri). Fokus Tahap 2: tabel/policy RLS, pembuatan `couple` otomatis, uji isolasi data antar pasangan.
- **Tahap 4:** upload langsung ke Storage dengan policy per-tenant; batas 50 MB/file di paket gratis Supabase (video besar perlu paket berbayar atau kompres dulu).
- **Tahap 5:** halaman undangan publik + meta OG dirender di Pages Function agar WhatsApp membaca preview.
- **Tahap 7:** pembayaran (Midtrans/Xendit) memerlukan akun dan kunci Anda; webhook di Pages Function. Custom domain memakai fitur custom domain Cloudflare Pages.

## Batas paket gratis yang perlu Anda tahu (dicek Des 2026, verifikasi lagi sebelum launch)
Supabase Free: database 500 MB, storage 1 GB, upload maks 50 MB/file, **proyek dijeda otomatis setelah 1 minggu tanpa aktivitas**, tanpa backup otomatis. Untuk bisnis nyata, rencanakan paket Pro.

## Struktur repo
```
├─ index.html  package.json  vite.config.ts  tsconfig.json  env.example
├─ public/_headers
├─ src/        (React: App.tsx, components/, lib/supabase.ts, styles/)
├─ functions/api/health.ts      ← Cloudflare Pages Function
├─ supabase/   0001_init.sql  seed_dev.sql  reset_dev.sql
└─ docs/
```
Skema: 21 tabel (20 yang diminta + `payment_webhook_events`), lihat `supabase/0001_init.sql`.
