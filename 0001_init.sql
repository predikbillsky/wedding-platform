-- ============================================================
-- 0001_init.sql — Skema awal (Supabase / PostgreSQL)
-- Jalankan sekali di: Supabase Dashboard > SQL Editor > New query > Paste > Run.
-- Jalankan SEKALI. Menjalankan ulang akan error "already exists"; bila perlu mengulang dari nol
-- saat development, jalankan dulu reset_dev.sql (menghapus semua tabel aplikasi!).
-- Keamanan: RLS DIAKTIFKAN di semua tabel. Tanpa policy = tidak ada yang boleh akses
-- lewat kunci publik. Policy per-tenant ditambahkan di Tahap 2.
-- ============================================================

-- ---------- Fungsi bantu ----------
create or replace function public.set_updated_at()
returns trigger language plpgsql as $$
begin
  new.updated_at = now();
  return new;
end $$;

-- ---------- Akun & tenant ----------
-- Autentikasi (password, verifikasi email, reset) ditangani Supabase Auth (schema auth).
-- Tabel ini adalah profil aplikasi yang terhubung 1:1 ke auth.users.
create table public.users (
  id                uuid primary key references auth.users(id) on delete cascade,
  email             text not null unique,
  full_name         text not null default '',
  role              text not null default 'couple'
                    check (role in ('couple','checkin_staff','admin','super_admin')),
  status            text not null default 'active'
                    check (status in ('pending_verification','active','suspended')),
  email_verified_at timestamptz,
  last_login_at     timestamptz,
  suspended_reason  text,
  created_at        timestamptz not null default now(),
  updated_at        timestamptz not null default now()
);

create table public.couples (
  id             uuid primary key default gen_random_uuid(),
  display_name   text not null,
  partner1_name  text,
  partner2_name  text,
  owner_user_id  uuid not null references public.users(id),
  status         text not null default 'active' check (status in ('active','suspended')),
  created_at     timestamptz not null default now(),
  updated_at     timestamptz not null default now()
);
create index idx_couples_owner on public.couples(owner_user_id);

create table public.couple_members (
  id           uuid primary key default gen_random_uuid(),
  couple_id    uuid not null references public.couples(id) on delete cascade,
  user_id      uuid not null references public.users(id) on delete cascade,
  member_role  text not null default 'editor' check (member_role in ('owner','editor','checkin_staff')),
  created_at   timestamptz not null default now(),
  unique (couple_id, user_id)
);
create index idx_couple_members_user on public.couple_members(user_id);

-- ---------- Paket ----------
create table public.plans (
  id                    uuid primary key default gen_random_uuid(),
  code                  text not null unique,
  name                  text not null,
  description           text,
  price_idr             bigint not null default 0 check (price_idr >= 0),
  active_days           integer not null default 30 check (active_days > 0),
  max_invitations       integer not null default 1,
  max_guests            integer not null default 50,
  max_storage_mb        integer not null default 50,
  allowed_template_tier text not null default 'free' check (allowed_template_tier in ('free','premium','exclusive')),
  allow_custom_domain   boolean not null default false,
  remove_branding       boolean not null default false,
  features_json         jsonb not null default '{}'::jsonb,
  is_active             boolean not null default true,
  sort_order            integer not null default 0,
  created_at            timestamptz not null default now(),
  updated_at            timestamptz not null default now()
);

-- ---------- Template ----------
create table public.templates (
  id             uuid primary key default gen_random_uuid(),
  slug           text not null unique,
  name           text not null,
  category       text not null check (category in ('luxury','minimalist','classic','floral','modern','royal')),
  tier           text not null default 'free' check (tier in ('free','premium','exclusive')),
  config_json    jsonb not null default '{}'::jsonb,
  thumbnail_path text,
  preview_url    text,
  status         text not null default 'draft' check (status in ('draft','active','archived')),
  sort_order     integer not null default 0,
  created_at     timestamptz not null default now(),
  updated_at     timestamptz not null default now()
);
create index idx_templates_status_cat on public.templates(status, category);

-- ---------- Undangan ----------
create table public.invitations (
  id               uuid primary key default gen_random_uuid(),
  couple_id        uuid not null references public.couples(id) on delete cascade,
  template_id      uuid references public.templates(id),
  title            text not null,
  slug             text not null unique check (slug ~ '^[a-z0-9]+(-[a-z0-9]+)*$'),
  status           text not null default 'draft' check (status in ('draft','published','expired','suspended')),
  event_date       date,
  theme_json       jsonb not null default '{}'::jsonb,
  seo_json         jsonb not null default '{}'::jsonb,
  noindex          boolean not null default false,
  published_at     timestamptz,
  expires_at       timestamptz,
  suspended_reason text,
  created_at       timestamptz not null default now(),
  updated_at       timestamptz not null default now()
);
create index idx_invitations_couple on public.invitations(couple_id);
create index idx_invitations_status_exp on public.invitations(status, expires_at);

create table public.invitation_sections (
  id             uuid primary key default gen_random_uuid(),
  invitation_id  uuid not null references public.invitations(id) on delete cascade,
  section_type   text not null check (section_type in (
                   'opening','hero','quote','love_story','gallery','events','maps',
                   'gift','music','live_streaming','dress_code','calendar','rsvp','wishes')),
  position       integer not null default 0,
  is_enabled     boolean not null default true,
  content_json   jsonb not null default '{}'::jsonb,
  style_json     jsonb not null default '{}'::jsonb,
  created_at     timestamptz not null default now(),
  updated_at     timestamptz not null default now()
);
create index idx_sections_invitation on public.invitation_sections(invitation_id, position);

create table public.event_schedules (
  id             uuid primary key default gen_random_uuid(),
  invitation_id  uuid not null references public.invitations(id) on delete cascade,
  name           text not null,
  event_type     text not null default 'other' check (event_type in ('akad','resepsi','other')),
  starts_at      timestamptz not null,
  ends_at        timestamptz,
  timezone       text not null default 'Asia/Jakarta',
  venue_name     text,
  address        text,
  maps_url       text,
  latitude       double precision check (latitude between -90 and 90),
  longitude      double precision check (longitude between -180 and 180),
  notes          text,
  position       integer not null default 0,
  created_at     timestamptz not null default now(),
  updated_at     timestamptz not null default now()
);
create index idx_events_invitation on public.event_schedules(invitation_id, position);

create table public.gift_accounts (
  id             uuid primary key default gen_random_uuid(),
  invitation_id  uuid not null references public.invitations(id) on delete cascade,
  gift_type      text not null check (gift_type in ('bank','ewallet','address')),
  provider_name  text,
  account_number text,
  account_holder text,
  address_text   text,
  position       integer not null default 0,
  is_enabled     boolean not null default true,
  created_at     timestamptz not null default now(),
  updated_at     timestamptz not null default now()
);
create index idx_gifts_invitation on public.gift_accounts(invitation_id, position);

-- ---------- Media (metadata; file di Supabase Storage bucket "media") ----------
create table public.media_assets (
  id             uuid primary key default gen_random_uuid(),
  couple_id      uuid not null references public.couples(id) on delete cascade,
  invitation_id  uuid references public.invitations(id) on delete set null,
  kind           text not null check (kind in ('image','video','audio')),
  storage_path   text not null unique,
  original_name  text,
  mime_type      text not null,
  size_bytes     bigint not null check (size_bytes >= 0),
  width          integer,
  height         integer,
  status         text not null default 'active' check (status in ('active','orphan','deleted')),
  uploaded_by    uuid references public.users(id),
  created_at     timestamptz not null default now(),
  updated_at     timestamptz not null default now()
);
create index idx_media_couple on public.media_assets(couple_id, status);
create index idx_media_invitation on public.media_assets(invitation_id);

-- ---------- Tamu, RSVP, ucapan, check-in ----------
create table public.guests (
  id              uuid primary key default gen_random_uuid(),
  couple_id       uuid not null references public.couples(id) on delete cascade,
  invitation_id   uuid not null references public.invitations(id) on delete cascade,
  name            text not null,
  phone           text,
  email           text,
  category        text,
  max_pax         integer not null default 1 check (max_pax >= 1),
  invite_status   text not null default 'not_sent' check (invite_status in ('not_sent','sent','opened','responded')),
  -- token tebak-sulit: 64 karakter hex dari generator acak kriptografis
  personal_token  text not null unique
                  default (replace(gen_random_uuid()::text,'-','') || replace(gen_random_uuid()::text,'-','')),
  notes           text,
  created_at      timestamptz not null default now(),
  updated_at      timestamptz not null default now()
);
create index idx_guests_invitation on public.guests(invitation_id, name);
create index idx_guests_couple on public.guests(couple_id);
create index idx_guests_category on public.guests(invitation_id, category);

create table public.rsvps (
  id               uuid primary key default gen_random_uuid(),
  invitation_id    uuid not null references public.invitations(id) on delete cascade,
  guest_id         uuid references public.guests(id) on delete set null,
  guest_name       text not null,
  response         text not null check (response in ('attending','not_attending','maybe')),
  pax              integer not null default 1 check (pax >= 0),
  note             text,
  edit_token_hash  text,
  idempotency_key  text,
  submitted_at     timestamptz not null default now(),
  updated_at       timestamptz not null default now()
);
create index idx_rsvps_invitation on public.rsvps(invitation_id, response);
create unique index uq_rsvps_guest on public.rsvps(invitation_id, guest_id) where guest_id is not null;
create unique index uq_rsvps_idem on public.rsvps(invitation_id, idempotency_key) where idempotency_key is not null;

create table public.wishes (
  id             uuid primary key default gen_random_uuid(),
  invitation_id  uuid not null references public.invitations(id) on delete cascade,
  guest_id       uuid references public.guests(id) on delete set null,
  guest_name     text not null,
  message        text not null,
  status         text not null default 'pending' check (status in ('pending','approved','rejected','hidden')),
  moderated_by   uuid references public.users(id),
  moderated_at   timestamptz,
  created_at     timestamptz not null default now(),
  updated_at     timestamptz not null default now()
);
create index idx_wishes_invitation on public.wishes(invitation_id, status, created_at);

create table public.qr_checkins (
  id             uuid primary key default gen_random_uuid(),
  invitation_id  uuid not null references public.invitations(id) on delete cascade,
  guest_id       uuid not null references public.guests(id) on delete cascade,
  token_hash     text not null unique,
  status         text not null default 'issued' check (status in ('issued','checked_in','revoked')),
  checked_in_at  timestamptz,
  checked_in_by  uuid references public.users(id),
  device_note    text,
  created_at     timestamptz not null default now(),
  updated_at     timestamptz not null default now(),
  unique (invitation_id, guest_id)
);
create index idx_qr_invitation_status on public.qr_checkins(invitation_id, status);

-- ---------- Bisnis: langganan & pembayaran ----------
create table public.subscriptions (
  id             uuid primary key default gen_random_uuid(),
  couple_id      uuid not null references public.couples(id) on delete cascade,
  invitation_id  uuid references public.invitations(id) on delete set null,
  plan_id        uuid not null references public.plans(id),
  status         text not null default 'pending' check (status in ('pending','active','expired','cancelled')),
  starts_at      timestamptz,
  ends_at        timestamptz,
  created_at     timestamptz not null default now(),
  updated_at     timestamptz not null default now()
);
create index idx_subs_couple on public.subscriptions(couple_id, status);
create index idx_subs_invitation on public.subscriptions(invitation_id);

create table public.payments (
  id                      uuid primary key default gen_random_uuid(),
  couple_id               uuid not null references public.couples(id),
  subscription_id         uuid references public.subscriptions(id),
  plan_id                 uuid not null references public.plans(id),
  provider                text not null,
  provider_order_id       text not null unique,
  provider_transaction_id text,
  amount_idr              bigint not null check (amount_idr >= 0),
  currency                text not null default 'IDR',
  status                  text not null default 'pending'
                          check (status in ('pending','paid','failed','expired','refunded')),
  is_simulated            boolean not null default false,
  paid_at                 timestamptz,
  created_at              timestamptz not null default now(),
  updated_at              timestamptz not null default now()
);
create index idx_payments_couple on public.payments(couple_id, status);

-- Tambahan: idempotensi webhook (satu event diproses satu kali)
create table public.payment_webhook_events (
  id            uuid primary key default gen_random_uuid(),
  provider      text not null,
  event_id      text not null,
  payment_id    uuid references public.payments(id),
  processed_at  timestamptz not null default now(),
  unique (provider, event_id)
);

-- ---------- Domain, analytics, audit, pengaturan ----------
create table public.custom_domains (
  id                  uuid primary key default gen_random_uuid(),
  couple_id           uuid not null references public.couples(id) on delete cascade,
  invitation_id       uuid not null references public.invitations(id) on delete cascade,
  hostname            text not null unique,
  status              text not null default 'not_configured'
                      check (status in ('not_configured','pending_verification','active','problem')),
  verification_token  text not null,
  verified_at         timestamptz,
  last_checked_at     timestamptz,
  error_message       text,
  created_at          timestamptz not null default now(),
  updated_at          timestamptz not null default now()
);
create index idx_domains_invitation on public.custom_domains(invitation_id);

create table public.invitation_analytics (
  id             uuid primary key default gen_random_uuid(),
  invitation_id  uuid not null references public.invitations(id) on delete cascade,
  event_type     text not null check (event_type in (
                   'page_view','rsvp_click','rsvp_submit','maps_click','whatsapp_click','live_click')),
  visitor_hash   text,
  day_bucket     date not null default (now() at time zone 'utc')::date,
  occurred_at    timestamptz not null default now()
);
create index idx_analytics_inv_day on public.invitation_analytics(invitation_id, day_bucket, event_type);

create table public.audit_logs (
  id             uuid primary key default gen_random_uuid(),
  actor_user_id  uuid references public.users(id) on delete set null,
  actor_role     text,
  couple_id      uuid,
  action         text not null,
  entity_type    text,
  entity_id      text,
  reason         text,
  metadata_json  jsonb,
  ip_hash        text,
  created_at     timestamptz not null default now()
);
create index idx_audit_created on public.audit_logs(created_at);
create index idx_audit_actor on public.audit_logs(actor_user_id, created_at);
create index idx_audit_entity on public.audit_logs(entity_type, entity_id);

create table public.admin_settings (
  key         text primary key,
  value_json  jsonb not null,
  updated_by  uuid references public.users(id),
  updated_at  timestamptz not null default now()
);

-- ---------- Trigger updated_at untuk semua tabel yang punya kolom itu ----------
do $$
declare t text;
begin
  for t in
    select table_name from information_schema.columns
    where table_schema = 'public' and column_name = 'updated_at'
      and table_name in (select table_name from information_schema.tables
                         where table_schema = 'public' and table_type = 'BASE TABLE')
  loop
    execute format('drop trigger if exists trg_%1$s_updated on public.%1$I', t);
    execute format('create trigger trg_%1$s_updated before update on public.%1$I
                    for each row execute function public.set_updated_at()', t);
  end loop;
end $$;

-- ---------- Profil otomatis saat akun baru dibuat di Supabase Auth ----------
-- Role SELALU 'couple'. Role admin hanya boleh diubah manual/server — bukan dari input pengguna.
create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = '' as $$
begin
  insert into public.users (id, email, full_name, role, status, email_verified_at)
  values (
    new.id,
    new.email,
    coalesce(new.raw_user_meta_data ->> 'full_name', ''),
    'couple',
    'active',
    new.email_confirmed_at
  );
  return new;
end $$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- ---------- Row Level Security: aktif di SEMUA tabel ----------
alter table public.users                 enable row level security;
alter table public.couples               enable row level security;
alter table public.couple_members        enable row level security;
alter table public.plans                 enable row level security;
alter table public.templates             enable row level security;
alter table public.invitations           enable row level security;
alter table public.invitation_sections   enable row level security;
alter table public.event_schedules       enable row level security;
alter table public.gift_accounts         enable row level security;
alter table public.media_assets          enable row level security;
alter table public.guests                enable row level security;
alter table public.rsvps                 enable row level security;
alter table public.wishes                enable row level security;
alter table public.qr_checkins           enable row level security;
alter table public.subscriptions         enable row level security;
alter table public.payments              enable row level security;
alter table public.payment_webhook_events enable row level security;
alter table public.custom_domains        enable row level security;
alter table public.invitation_analytics  enable row level security;
alter table public.audit_logs            enable row level security;
alter table public.admin_settings        enable row level security;

-- Satu-satunya akses publik di Tahap 1: katalog paket & template aktif (memang untuk ditampilkan).
create policy "plans_public_read" on public.plans
  for select to anon, authenticated using (is_active);
create policy "templates_public_read" on public.templates
  for select to anon, authenticated using (status = 'active');

-- ---------- Storage: bucket privat "media" ----------
-- Batas 50 MB mengikuti batas upload paket gratis Supabase (cek dokumentasi terbaru).
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'media', 'media', false, 52428800,
  array['image/jpeg','image/png','image/webp','video/mp4','audio/mpeg','audio/mp4']
)
on conflict (id) do nothing;
-- Policy akses file per-tenant ditambahkan di Tahap 4 (upload). Sekarang: tidak ada akses publik.

-- ---------- Health check untuk halaman uji ----------
create or replace function public.health_check()
returns jsonb language plpgsql security definer set search_path = '' as $$
declare
  expected text[] := array[
    'users','couples','couple_members','invitations','invitation_sections','templates',
    'guests','rsvps','wishes','media_assets','gift_accounts','event_schedules','qr_checkins',
    'subscriptions','plans','payments','custom_domains','invitation_analytics','audit_logs',
    'admin_settings','payment_webhook_events'];
  missing text[];
  bucket_ok boolean;
begin
  select coalesce(array_agg(t.name), '{}'::text[]) into missing
  from unnest(expected) as t(name)
  where not exists (
    select 1 from information_schema.tables i
    where i.table_schema = 'public' and i.table_name = t.name);

  select exists (select 1 from storage.buckets b where b.id = 'media') into bucket_ok;

  return jsonb_build_object(
    'ok', (cardinality(missing) = 0 and bucket_ok),
    'missing_tables', to_jsonb(missing),
    'media_bucket', bucket_ok
  );
end $$;

revoke all on function public.health_check() from public;
grant execute on function public.health_check() to anon, authenticated;
