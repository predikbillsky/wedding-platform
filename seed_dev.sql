-- ============================================================
-- SEED DEVELOPMENT — OPSIONAL. Berisi data contoh ber-label [DEV].
-- Jalankan hanya jika ingin melihat paket/template contoh. Hapus sebelum go-live.
-- ============================================================
insert into public.plans (code, name, description, price_idr, active_days, max_invitations, max_guests, max_storage_mb, allowed_template_tier, allow_custom_domain, remove_branding, features_json, sort_order) values
('free',      'Free [DEV]',      'Fitur dasar, template terbatas.',               0,      30,  1,   50,   50, 'free',      false, false, '{"qr_checkin":false,"analytics":false}', 1),
('premium',   'Premium [DEV]',   'Template premium, kapasitas lebih besar.',      149000, 180, 1,  500, 1000, 'premium',   false, true,  '{"qr_checkin":true,"analytics":true}', 2),
('exclusive', 'Exclusive [DEV]', 'Custom domain, QR lanjutan, analytics penuh.',  399000, 365, 3, 2000, 5000, 'exclusive', true,  true,  '{"qr_checkin":true,"analytics":true,"advanced_qr":true}', 3)
on conflict (code) do nothing;

insert into public.templates (slug, name, category, tier, config_json, status, sort_order) values
('royal-ivory',    'Royal Ivory [DEV]',    'luxury',     'free',    '{"palette":{"bg":"#FAF6EE","accent":"#C9A96E","ink":"#121212"},"fonts":{"heading":"Cormorant Garamond","body":"Inter"}}', 'active', 1),
('champagne-arch', 'Champagne Arch [DEV]', 'royal',      'premium', '{"palette":{"bg":"#F3EBDD","accent":"#B8935A","ink":"#1A1A1A"},"fonts":{"heading":"Playfair Display","body":"Inter"}}', 'active', 2),
('minimal-noir',   'Minimal Noir [DEV]',   'minimalist', 'free',    '{"palette":{"bg":"#FFFFFF","accent":"#111111","ink":"#111111"},"fonts":{"heading":"Cormorant Garamond","body":"Inter"}}', 'active', 3)
on conflict (slug) do nothing;

insert into public.admin_settings (key, value_json) values
('platform', '{"name":"Wedding Platform [DEV]","registration_open":true}'),
('invitation_defaults', '{"expiry_warning_days":7,"expired_page_message":"Undangan ini sudah tidak aktif."}')
on conflict (key) do nothing;
