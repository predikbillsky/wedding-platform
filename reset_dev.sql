-- ============================================================
-- !!! BERBAHAYA — HANYA UNTUK DEVELOPMENT !!!
-- Menghapus SEMUA tabel aplikasi beserta datanya. Jangan jalankan jika sudah ada data nyata.
-- Setelah ini, jalankan ulang 0001_init.sql. (Akun di Supabase Auth tidak dihapus.)
-- ============================================================
drop trigger if exists on_auth_user_created on auth.users;
drop function if exists public.handle_new_user() cascade;
drop function if exists public.health_check() cascade;

drop table if exists
  public.payment_webhook_events, public.payments, public.subscriptions,
  public.qr_checkins, public.wishes, public.rsvps, public.guests,
  public.media_assets, public.gift_accounts, public.event_schedules,
  public.invitation_sections, public.invitation_analytics, public.custom_domains,
  public.invitations, public.templates, public.plans,
  public.couple_members, public.couples, public.audit_logs,
  public.admin_settings, public.users
cascade;

drop function if exists public.set_updated_at() cascade;
