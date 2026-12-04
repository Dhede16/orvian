-- ORVIAN Initial Seed Data (UKM OLAHRAGA)
-- Jalankan setelah 001_initial_schema.sql di SQL Editor Supabase

insert into public.organizations (id, name, period, invite_code, campus)
values ('org-bemft-2025', 'UKM OLAHRAGA', '2025/2026', 'UKMOLAHRAGA25', 'Kampus Utama')
on conflict (id) do nothing;

insert into public.divisions (id, org_id, name, code) values
  ('div-prestasi', 'org-bemft-2025', 'Divisi Olahraga & Prestasi', 'prestasi'),
  ('div-kominfo', 'org-bemft-2025', 'Divisi Kominfo', 'kominfo'),
  ('div-sarpras', 'org-bemft-2025', 'Divisi Sarana & Prasarana', 'sarpras'),
  ('div-minat', 'org-bemft-2025', 'Divisi Minat Bakat', 'minat'),
  ('div-keuangan', 'org-bemft-2025', 'Biro Keuangan UKM OLAHRAGA', 'keuangan')
on conflict (id) do nothing;

insert into public.accounts (id, org_id, name, account_number, balance) values
  ('acc-mandiri', 'org-bemft-2025', 'Bank Mandiri', '137-00-xxxx', 12300000),
  ('acc-tunai', 'org-bemft-2025', 'Kas Tunai', 'Tunai Bendahara', 2550000)
on conflict (id) do nothing;

insert into public.events (
  id, org_id, title, description, category, date_text, location,
  capacity, registered, budget_target, budget_realized, is_priority,
  status, readiness_percent, reminder_tag, revision_tag
) values
  ('EV-TURNAMEN', 'org-bemft-2025', 'Turnamen Futsal & Basket Antar Fakultas 2025',
   'Kompetisi olahraga tahunan mahasiswa UKM OLAHRAGA.', 'Divisi Olahraga & Prestasi',
   '22 – 24 Nov 2025', 'GOR Kampus Utama',
   100, 84, 18500000, 12000000, true, 'Mendatang', 78,
   'Tenggat Proposal Dekanat H-3', 'Revisi LPJ Dekanat'),
  ('EV-LATIHAN', 'org-bemft-2025', 'Latihan Gabungan & Pembinaan Atlet',
   'Pembinaan rutin fisik dan teknik cabang olahraga UKM OLAHRAGA.', 'Divisi Minat Bakat',
   '28 Nov 2025', 'Lapangan Olahraga Kampus',
   120, 120, 3500000, 3500000, false, 'Mendatang', 90, null, null),
  ('EV-FUNRUN', 'org-bemft-2025', 'Campus Fun Run & Senam Sehat',
   'Kegiatan olahraga bersama sivitas akademika.', 'Divisi Kominfo',
   '05 Des 2025', 'Stadion Kampus Utama',
   80, 65, 8000000, 4500000, false, 'Mendatang', 60, 'Tenggat Proposal H-3', 'Revisi LPJ Dekanat')
on conflict (id) do nothing;

insert into public.items (
  code, org_id, name, category, total_units, available_units, borrowed_units, condition, location, is_locked
) values
  ('IN-01', 'org-bemft-2025', 'Proyektor Epson EB-X400', 'Elektronik', 3, 1, 2, 'Baik', 'Gudang UKM OLAHRAGA Rak A-1', false),
  ('IN-02', 'org-bemft-2025', 'Mic Wireless Shure SVX288 (2 Unit)', 'Sound System', 4, 2, 2, 'Baik', 'Gudang UKM OLAHRAGA Rak S-2', false),
  ('IN-03', 'org-bemft-2025', 'Walkie Talkie HT Baofeng (4 Unit)', 'Komunikasi', 8, 4, 4, 'Baik', 'Gudang UKM OLAHRAGA Rak K-1', false),
  ('IN-04', 'org-bemft-2025', 'Speaker Portable Baretone 15"', 'Sound System', 2, 2, 0, 'Baik', 'Gudang UKM OLAHRAGA Rak B-2', false),
  ('IN-05', 'org-bemft-2025', 'Kabel Roll 25 Meter Heavy Duty', 'Kelistrikan', 5, 5, 0, 'Baik', 'Gudang UKM OLAHRAGA Rak L-3', false),
  ('IN-06', 'org-bemft-2025', 'Kamera Mirrorless Sony A6400', 'Dokumentasi', 2, 0, 0, 'Rusak berat', 'Perbaikan Teknisi', true)
on conflict (code) do nothing;
