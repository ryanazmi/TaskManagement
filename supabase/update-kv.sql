-- Tambahan untuk sinkron semua data app (jalankan sekali di SQL Editor jika schema.sql sudah pernah dijalankan)
create table if not exists public.kv (
  k          text primary key,
  v          text not null,
  updated_at timestamptz not null default now()
);
grant select, insert, update, delete on public.kv to anon, authenticated;
alter table public.kv enable row level security;
drop policy if exists "kv: admin saja" on public.kv;
create policy "kv: admin saja" on public.kv
  for all using (public.is_admin()) with check (public.is_admin());
