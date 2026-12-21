-- Taskly · Digital Tagging · skema Supabase
-- Jalankan sekali di Supabase: SQL Editor -> New query -> tempel semua -> Run.
-- Aman dijalankan ulang.

-- 1. Tabel
create table if not exists public.assets (
  id         text primary key,
  code       text unique not null,
  data       jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);

create table if not exists public.inspections (
  id         text primary key,
  asset_id   text not null references public.assets(id) on delete cascade,
  data       jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);
create index if not exists inspections_asset_id_idx on public.inspections(asset_id);

-- Data app lain (Tugas, PM Regular, Note, PM Report Tools, pengaturan) — khusus admin
create table if not exists public.kv (
  k          text primary key,
  v          text not null,
  updated_at timestamptz not null default now()
);

-- Daftar email admin (yang boleh membuat / mengedit / menghapus)
create table if not exists public.admins (
  email text primary key
);

-- 2. Fungsi cek admin
create or replace function public.is_admin() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.admins a
                 where lower(a.email) = lower(coalesce(auth.jwt() ->> 'email', '')));
$$;
grant execute on function public.is_admin() to anon, authenticated;

-- 3. Hak akses dasar (dibatasi lagi oleh RLS di bawah)
grant usage on schema public to anon, authenticated;
grant select, insert, update, delete on public.assets, public.inspections, public.kv to anon, authenticated;
revoke all on public.admins from anon, authenticated;

-- 4. Row Level Security
alter table public.assets      enable row level security;
alter table public.inspections enable row level security;
alter table public.kv          enable row level security;
alter table public.admins      enable row level security;   -- tanpa policy = tidak bisa dibaca dari app

drop policy if exists "assets: semua bisa lihat"   on public.assets;
drop policy if exists "assets: admin kelola"       on public.assets;
drop policy if exists "insp: semua bisa lihat"     on public.inspections;
drop policy if exists "insp: publik lapor"         on public.inspections;
drop policy if exists "insp: admin kelola"         on public.inspections;
drop policy if exists "kv: admin saja"             on public.kv;

-- Siapa pun (yang scan QR) boleh melihat
create policy "assets: semua bisa lihat" on public.assets
  for select using (true);
create policy "insp: semua bisa lihat" on public.inspections
  for select using (true);

-- Siapa pun boleh MENAMBAH record Lapor kerusakan (rep) dan Update Area (move), tidak boleh edit/hapus
create policy "insp: publik lapor" on public.inspections
  for insert with check (data ->> 'cat' in ('rep', 'move'));

-- Admin boleh semuanya
create policy "assets: admin kelola" on public.assets
  for all using (public.is_admin()) with check (public.is_admin());
create policy "insp: admin kelola" on public.inspections
  for all using (public.is_admin()) with check (public.is_admin());

-- Data app lain hanya bisa dibaca dan diubah admin
create policy "kv: admin saja" on public.kv
  for all using (public.is_admin()) with check (public.is_admin());

-- 5. Isi email admin Anda (ganti dengan email login admin yang Anda buat di Authentication -> Users)
-- insert into public.admins (email) values ('email-admin@contoh.com') on conflict do nothing;
