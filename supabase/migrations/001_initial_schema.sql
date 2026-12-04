-- ORVIAN Supabase PostgreSQL Initial Schema & RLS Policies
-- Sesuai docs/prd.md (Hybrid Offline-First SQLite + Supabase)

create extension if not exists "pgcrypto";

-- Helper: auto-update updated_at
create or replace function public.set_updated_at()
returns trigger as $$
begin
  new.updated_at = now();
  return new;
end;
$$ language plpgsql;

-- 1. Users profile (linked to auth.users)
create table if not exists public.users (
  id uuid primary key references auth.users(id) on delete cascade,
  name text not null,
  nim text not null default '',
  email text not null unique,
  phone text default '',
  photo_url text default '',
  updated_at timestamptz not null default now(),
  is_deleted boolean not null default false
);

-- 2. Organizations
create table if not exists public.organizations (
  id text primary key,
  name text not null,
  period text not null,
  invite_code text not null unique,
  campus text default 'Kampus Utama',
  updated_at timestamptz not null default now(),
  is_deleted boolean not null default false
);

-- 3. Divisions
create table if not exists public.divisions (
  id text primary key,
  org_id text not null references public.organizations(id) on delete cascade,
  name text not null,
  code text not null,
  updated_at timestamptz not null default now(),
  is_deleted boolean not null default false
);

-- 4. Members (user <-> organization <-> division + role)
-- Role: 'Admin / Ketua UKM OLAHRAGA', 'Bendahara', 'Ketua Divisi', 'Anggota'
create table if not exists public.members (
  id text primary key,
  user_id uuid references public.users(id) on delete set null,
  org_id text not null references public.organizations(id) on delete cascade,
  division_id text references public.divisions(id) on delete set null,
  name text not null,
  nim text default '',
  email text default '',
  phone text default '',
  role text not null default 'Anggota',
  status text not null default 'Aktif',
  updated_at timestamptz not null default now(),
  is_deleted boolean not null default false
);

-- 5. Events
create table if not exists public.events (
  id text primary key,
  org_id text not null references public.organizations(id) on delete cascade,
  title text not null,
  description text default '',
  category text not null,
  date_text text not null,
  start_date timestamptz,
  end_date timestamptz,
  location text not null,
  capacity integer not null default 0,
  registered integer not null default 0,
  budget_target bigint not null default 0,
  budget_realized bigint not null default 0,
  is_priority boolean not null default false,
  status text not null default 'Mendatang',
  readiness_percent integer not null default 0,
  reminder_tag text,
  revision_tag text,
  satisfaction_score numeric(3,1) default 4.7,
  updated_at timestamptz not null default now(),
  is_deleted boolean not null default false
);

-- 6. Event Participants & Committee
create table if not exists public.event_participants (
  id text primary key,
  event_id text not null references public.events(id) on delete cascade,
  member_id text references public.members(id) on delete set null,
  member_name text not null,
  committee_role text not null default 'Peserta',
  registration_status text not null default 'Terdaftar',
  updated_at timestamptz not null default now(),
  is_deleted boolean not null default false
);

-- 7. Event Rundown
create table if not exists public.event_rundowns (
  id text primary key,
  event_id text not null references public.events(id) on delete cascade,
  time_slot text not null,
  activity text not null,
  pic text default '',
  updated_at timestamptz not null default now(),
  is_deleted boolean not null default false
);

-- 8. Proposals & LPJ
create table if not exists public.proposals (
  id text primary key,
  org_id text not null references public.organizations(id) on delete cascade,
  event_id text references public.events(id) on delete set null,
  doc_type text not null default 'Proposal', -- 'Proposal' | 'LPJ'
  title text not null,
  budget bigint not null default 0,
  stage integer not null default 1, -- 1..4
  status text not null default 'Draf Divisi',
  deadline text not null default '',
  pic_name text not null default '',
  file_url text,
  notes text default '',
  updated_at timestamptz not null default now(),
  is_deleted boolean not null default false
);

-- 9. Attendance Sessions
create table if not exists public.attendance_sessions (
  id text primary key,
  org_id text not null references public.organizations(id) on delete cascade,
  title text not null,
  schedule_text text not null,
  room text not null,
  qr_token text not null,
  status text not null default 'Sedang Berlangsung', -- 'Sedang Berlangsung' | 'Selesai'
  total_members integer not null default 50,
  updated_at timestamptz not null default now(),
  is_deleted boolean not null default false
);

-- 10. Attendance Records (Idempotent per session + member)
create table if not exists public.attendance_records (
  id text primary key, -- format: "<session_id>__<member_key>"
  session_id text not null references public.attendance_sessions(id) on delete cascade,
  member_id text references public.members(id) on delete set null,
  member_name text not null,
  division text not null,
  status text not null default 'Hadir', -- 'Hadir' | 'Izin' | 'Alpha'
  reason text default '',
  recorded_time text not null,
  updated_at timestamptz not null default now(),
  is_deleted boolean not null default false,
  unique (session_id, member_name)
);

-- 11. Cash Accounts
create table if not exists public.accounts (
  id text primary key,
  org_id text not null references public.organizations(id) on delete cascade,
  name text not null,
  account_number text default '',
  balance bigint not null default 0,
  updated_at timestamptz not null default now(),
  is_deleted boolean not null default false
);

-- 12. Cash Transactions (Append-only audit trail)
create table if not exists public.transactions (
  id text primary key,
  org_id text not null references public.organizations(id) on delete cascade,
  account_id text references public.accounts(id) on delete set null,
  account_name text not null,
  event_id text references public.events(id) on delete set null,
  event_name text,
  title text not null,
  type text not null, -- 'in' | 'out' | 'dues' | 'reimburse'
  amount bigint not null,
  category text not null,
  date_text text not null,
  receipt_url text,
  has_receipt boolean not null default false,
  is_locked boolean not null default true,
  reversal_of_id text references public.transactions(id),
  created_by uuid references auth.users(id),
  updated_at timestamptz not null default now(),
  is_deleted boolean not null default false
);

-- 13. Dues Periods & Member Payments
create table if not exists public.dues (
  id text primary key,
  org_id text not null references public.organizations(id) on delete cascade,
  period text not null,
  monthly_amount bigint not null default 25000,
  updated_at timestamptz not null default now(),
  is_deleted boolean not null default false
);

create table if not exists public.dues_payments (
  id text primary key,
  dues_id text references public.dues(id) on delete cascade,
  org_id text not null references public.organizations(id) on delete cascade,
  member_name text not null,
  division text not null,
  phone text default '',
  unpaid_months integer not null default 1,
  amount bigint not null default 25000,
  status text not null default 'Menunggak', -- 'Lunas' | 'Menunggak' | 'Verifikasi Struk'
  proof_filename text,
  proof_url text,
  updated_at timestamptz not null default now(),
  is_deleted boolean not null default false
);

-- 14. Reimbursements
create table if not exists public.reimbursements (
  id text primary key,
  org_id text not null references public.organizations(id) on delete cascade,
  event_id text references public.events(id) on delete set null,
  requester_name text not null,
  title text not null,
  amount bigint not null,
  account_name text not null default 'Bank Mandiri',
  receipt_url text,
  status text not null default 'Menunggu', -- 'Menunggu' | 'Disetujui' | 'Ditolak'
  approved_by text,
  updated_at timestamptz not null default now(),
  is_deleted boolean not null default false
);

-- 15. Inventory Items
create table if not exists public.items (
  code text primary key,
  org_id text not null references public.organizations(id) on delete cascade,
  name text not null,
  category text not null,
  total_units integer not null default 1,
  available_units integer not null default 1,
  borrowed_units integer not null default 0,
  condition text not null default 'Baik', -- 'Baik' | 'Rusak ringan' | 'Rusak berat' | 'Hilang'
  location text not null default 'Gudang UKM OLAHRAGA',
  photo_url text,
  is_locked boolean not null default false,
  updated_at timestamptz not null default now(),
  is_deleted boolean not null default false
);

-- 16. Loans
create table if not exists public.loans (
  id text primary key,
  org_id text not null references public.organizations(id) on delete cascade,
  item_code text not null references public.items(code) on delete cascade,
  item_name text not null,
  borrower_name text not null,
  division text not null,
  event_name text,
  units integer not null default 1,
  borrow_date text not null,
  deadline text not null,
  status text not null default 'Dipinjam', -- 'Dipinjam' | 'Dikembalikan' | 'Perlu ditinjau'
  return_condition text,
  verified_by text,
  notes text default '',
  updated_at timestamptz not null default now(),
  is_deleted boolean not null default false
);

-- 17. Broadcasts
create table if not exists public.broadcasts (
  id text primary key,
  org_id text not null references public.organizations(id) on delete cascade,
  title text not null,
  content text not null,
  target text not null,
  priority text not null default 'Umum',
  sender_name text not null,
  push_enabled boolean not null default true,
  sent_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  is_deleted boolean not null default false
);

-- 18. Activity Logs (UM-10)
create table if not exists public.activity_logs (
  id text primary key,
  org_id text not null references public.organizations(id) on delete cascade,
  actor_name text not null,
  actor_role text not null,
  action text not null,
  detail text not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  is_deleted boolean not null default false
);

-- Helper Functions for RBAC in RLS
create or replace function public.is_org_member(target_org_id text)
returns boolean as $$
  select exists (
    select 1 from public.members m
    where m.org_id = target_org_id
      and m.user_id = auth.uid()
      and m.is_deleted = false
  );
$$ language sql security definer stable set search_path = '';

create or replace function public.has_org_role(target_org_id text, allowed_roles text[])
returns boolean as $$
  select exists (
    select 1 from public.members m
    where m.org_id = target_org_id
      and m.user_id = auth.uid()
      and m.role = any(allowed_roles)
      and m.is_deleted = false
  );
$$ language sql security definer stable set search_path = '';

create or replace function public.is_event_org_member(target_event_id text)
returns boolean as $$
  select exists (
    select 1 from public.events e
    where e.id = target_event_id
      and public.is_org_member(e.org_id)
  );
$$ language sql security definer stable set search_path = '';

create or replace function public.is_session_org_member(target_session_id text)
returns boolean as $$
  select exists (
    select 1 from public.attendance_sessions s
    where s.id = target_session_id
      and public.is_org_member(s.org_id)
  );
$$ language sql security definer stable set search_path = '';

create or replace function public.handle_orvian_auth_user()
returns trigger as $$
declare
  target_org_id text;
  member_name text := coalesce(new.raw_user_meta_data ->> 'name', '');
  member_nim text := coalesce(new.raw_user_meta_data ->> 'nim', '');
begin
  select o.id into target_org_id
  from public.organizations o
  where upper(o.invite_code) = upper(trim(coalesce(new.raw_user_meta_data ->> 'invite_code', '')));

  if target_org_id is null then
    raise exception 'Invalid organization invite code';
  end if;

  insert into public.users (id, name, nim, email)
  values (new.id, member_name, member_nim, coalesce(new.email, ''));

  insert into public.members (id, user_id, org_id, name, nim, email, role, status)
  values ('mem-' || new.id::text, new.id, target_org_id, member_name, member_nim, coalesce(new.email, ''), 'Anggota', 'Aktif');

  return new;
end;
$$ language plpgsql security definer set search_path = '';

create trigger on_orvian_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_orvian_auth_user();

-- Enable RLS on all tables
alter table public.users enable row level security;
alter table public.organizations enable row level security;
alter table public.divisions enable row level security;
alter table public.members enable row level security;
alter table public.events enable row level security;
alter table public.event_participants enable row level security;
alter table public.event_rundowns enable row level security;
alter table public.proposals enable row level security;
alter table public.attendance_sessions enable row level security;
alter table public.attendance_records enable row level security;
alter table public.accounts enable row level security;
alter table public.transactions enable row level security;
alter table public.dues enable row level security;
alter table public.dues_payments enable row level security;
alter table public.reimbursements enable row level security;
alter table public.items enable row level security;
alter table public.loans enable row level security;
alter table public.broadcasts enable row level security;
alter table public.activity_logs enable row level security;

grant usage on schema public to authenticated;
grant select, insert, update, delete on table
  public.users,
  public.organizations,
  public.divisions,
  public.members,
  public.events,
  public.event_participants,
  public.event_rundowns,
  public.proposals,
  public.attendance_sessions,
  public.attendance_records,
  public.accounts,
  public.transactions,
  public.dues,
  public.dues_payments,
  public.reimbursements,
  public.items,
  public.loans,
  public.broadcasts,
  public.activity_logs
to authenticated;

-- Basic Authenticated + Role-Based Policies
create policy "Users read self" on public.users for select to authenticated using (auth.uid() = id);

create policy "Orgs read member" on public.organizations for select to authenticated using (public.is_org_member(id));
create policy "Orgs write admin" on public.organizations for all to authenticated
  using (public.has_org_role(id, array['Admin / Ketua UKM OLAHRAGA']))
  with check (public.has_org_role(id, array['Admin / Ketua UKM OLAHRAGA']));

create policy "Divisions read org" on public.divisions for select to authenticated using (public.is_org_member(org_id));
create policy "Divisions write admin" on public.divisions for all to authenticated
  using (public.has_org_role(org_id, array['Admin / Ketua UKM OLAHRAGA']))
  with check (public.has_org_role(org_id, array['Admin / Ketua UKM OLAHRAGA']));

create policy "Members read org" on public.members for select to authenticated
  using (user_id = auth.uid() or public.is_org_member(org_id));
create policy "Members insert admin" on public.members for insert to authenticated
  with check (public.has_org_role(org_id, array['Admin / Ketua UKM OLAHRAGA']));
create policy "Members update admin" on public.members for update to authenticated
  using (public.has_org_role(org_id, array['Admin / Ketua UKM OLAHRAGA']))
  with check (public.has_org_role(org_id, array['Admin / Ketua UKM OLAHRAGA']));

create policy "Events read org" on public.events for select to authenticated using (public.is_org_member(org_id));
create policy "Events write lead" on public.events for all to authenticated
  using (public.has_org_role(org_id, array['Admin / Ketua UKM OLAHRAGA', 'Ketua Divisi']))
  with check (public.has_org_role(org_id, array['Admin / Ketua UKM OLAHRAGA', 'Ketua Divisi']));

create policy "Event participants org" on public.event_participants for all to authenticated
  using (public.is_event_org_member(event_id))
  with check (public.is_event_org_member(event_id));
create policy "Event rundowns org" on public.event_rundowns for all to authenticated
  using (public.is_event_org_member(event_id))
  with check (public.is_event_org_member(event_id));
create policy "Proposals org" on public.proposals for all to authenticated using (public.is_org_member(org_id)) with check (public.is_org_member(org_id));

create policy "Sessions read org" on public.attendance_sessions for select to authenticated using (public.is_org_member(org_id));
create policy "Sessions write lead" on public.attendance_sessions for all to authenticated
  using (public.has_org_role(org_id, array['Admin / Ketua UKM OLAHRAGA', 'Ketua Divisi']))
  with check (public.has_org_role(org_id, array['Admin / Ketua UKM OLAHRAGA', 'Ketua Divisi']));

create policy "Attendance records org" on public.attendance_records for all to authenticated
  using (public.is_session_org_member(session_id))
  with check (public.is_session_org_member(session_id));

create policy "Accounts read org" on public.accounts for select to authenticated using (public.is_org_member(org_id));
create policy "Accounts write bendahara" on public.accounts for all to authenticated
  using (public.has_org_role(org_id, array['Bendahara', 'Admin / Ketua UKM OLAHRAGA']))
  with check (public.has_org_role(org_id, array['Bendahara', 'Admin / Ketua UKM OLAHRAGA']));

-- Transactions: Append-only! Only Bendahara can insert; UPDATE/DELETE forbidden to preserve audit trail.
create policy "Transactions read org" on public.transactions for select to authenticated using (public.is_org_member(org_id));
create policy "Transactions insert bendahara" on public.transactions for insert to authenticated
  with check (public.has_org_role(org_id, array['Bendahara']));

create policy "Dues read org" on public.dues for select to authenticated using (public.is_org_member(org_id));
create policy "Dues write bendahara" on public.dues for all to authenticated
  using (public.has_org_role(org_id, array['Bendahara']))
  with check (public.has_org_role(org_id, array['Bendahara']));

create policy "Dues payments org" on public.dues_payments for all to authenticated
  using (public.is_org_member(org_id))
  with check (public.is_org_member(org_id));

create policy "Reimbursements read org" on public.reimbursements for select to authenticated using (public.is_org_member(org_id));
create policy "Reimbursements insert org" on public.reimbursements for insert to authenticated with check (public.is_org_member(org_id));
create policy "Reimbursements approve admin_bendahara" on public.reimbursements for update to authenticated
  using (public.has_org_role(org_id, array['Admin / Ketua UKM OLAHRAGA', 'Bendahara']));

create policy "Items read org" on public.items for select to authenticated using (public.is_org_member(org_id));
create policy "Items write lead" on public.items for all to authenticated
  using (public.has_org_role(org_id, array['Admin / Ketua UKM OLAHRAGA', 'Ketua Divisi']))
  with check (public.has_org_role(org_id, array['Admin / Ketua UKM OLAHRAGA', 'Ketua Divisi']));

create policy "Loans org" on public.loans for all to authenticated
  using (public.is_org_member(org_id))
  with check (public.is_org_member(org_id));

create policy "Broadcasts read org" on public.broadcasts for select to authenticated using (public.is_org_member(org_id));
create policy "Broadcasts insert lead" on public.broadcasts for insert to authenticated
  with check (public.has_org_role(org_id, array['Admin / Ketua UKM OLAHRAGA', 'Ketua Divisi']));

create policy "Activity logs org" on public.activity_logs for all to authenticated
  using (public.is_org_member(org_id))
  with check (public.is_org_member(org_id));

-- Storage Buckets
insert into storage.buckets (id, name, public) values
  ('receipts', 'receipts', false),
  ('proposals', 'proposals', false),
  ('lpj', 'lpj', false),
  ('items', 'items', false),
  ('avatars', 'avatars', false)
on conflict (id) do update set public = false;

create policy "Users access own storage objects" on storage.objects for all to authenticated
  using (bucket_id in ('receipts', 'proposals', 'lpj', 'items', 'avatars')
    and (storage.foldername(name))[1] = auth.uid()::text)
  with check (bucket_id in ('receipts', 'proposals', 'lpj', 'items', 'avatars')
    and (storage.foldername(name))[1] = auth.uid()::text);
