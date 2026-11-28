-- Migration 001: Skema awal KosFinder & kebijakan Row Level Security (RLS)
-- Sesuai dengan docs/PRD.md dan docs/ARCHITECTURE.md

-- 1. Tabel profil pemilik kos (terhubung 1:1 dengan Supabase Auth)
create table if not exists public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  email text not null,
  created_at timestamptz not null default now()
);

-- Trigger otomatis membuat profil saat pemilik mendaftar lewat Supabase Auth
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (id, email)
  values (new.id, coalesce(new.email, ''))
  on conflict (id) do nothing;
  return new;
end;
$$;

revoke all on function public.handle_new_user() from public;
revoke all on function public.handle_new_user() from anon, authenticated;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row
  execute function public.handle_new_user();

-- 2. Tabel utama kos
create table if not exists public.kos (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  nama text not null,
  alamat text not null,
  area text not null,
  harga_bulanan integer not null,
  fasilitas text[] not null default '{}',
  deskripsi text not null default '',
  jumlah_kamar_tersedia integer not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),

  constraint kos_nama_not_empty check (char_length(trim(nama)) > 0),
  constraint kos_alamat_not_empty check (char_length(trim(alamat)) > 0),
  constraint kos_area_not_empty check (char_length(trim(area)) > 0),
  constraint kos_harga_bulanan_valid check (harga_bulanan > 0),
  constraint kos_jumlah_kamar_valid check (jumlah_kamar_tersedia >= 0),
  constraint kos_fasilitas_valid check (
    array_position(fasilitas, null) is null
    and fasilitas <@ array[
      'Wi-Fi',
      'AC',
      'kamar mandi dalam',
      'parkir',
      'dapur'
    ]::text[]
  )
);

-- Trigger untuk memperbarui kolom updated_at secara otomatis
create or replace function public.set_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at = pg_catalog.now();
  return new;
end;
$$;

drop trigger if exists kos_set_updated_at on public.kos;
create trigger kos_set_updated_at
  before update on public.kos
  for each row
  execute function public.set_updated_at();

-- Indeks untuk pencarian dan penyaringan sesuai PRD
create index if not exists idx_kos_owner_id on public.kos (owner_id);
create index if not exists idx_kos_harga_bulanan on public.kos (harga_bulanan);
create index if not exists idx_kos_area on public.kos (area);
create index if not exists idx_kos_fasilitas_gin on public.kos using gin (fasilitas);

-- 3. Pengaturan hak akses dasar & Row Level Security (RLS)
alter table public.profiles enable row level security;
alter table public.kos enable row level security;

-- Hak akses eksplisit role Supabase
-- Pembuatan profil dilakukan oleh trigger; PRD v1 belum memiliki fitur edit profil,
-- sehingga pengguna authenticated hanya diberi hak SELECT atas profilnya sendiri.
revoke all on public.profiles from anon, authenticated;
grant select on public.profiles to authenticated;

revoke all on public.kos from anon, authenticated;
grant select on public.kos to anon, authenticated;
grant insert, update, delete on public.kos to authenticated;

-- Policy RLS untuk tabel profiles (hanya SELECT profil sendiri)
drop policy if exists "Pemilik dapat membuat profil sendiri" on public.profiles;
drop policy if exists "Pemilik dapat mengubah profil sendiri" on public.profiles;
drop policy if exists "Pemilik dapat melihat profil sendiri" on public.profiles;
create policy "Pemilik dapat melihat profil sendiri"
  on public.profiles
  for select
  to authenticated
  using (auth.uid() = id);

-- Policy RLS untuk tabel kos
-- Publik (pencari kos tanpa login maupun pengguna login) dapat membaca daftar dan detail kos
drop policy if exists "Publik dapat membaca data kos" on public.kos;
create policy "Publik dapat membaca data kos"
  on public.kos
  for select
  to anon, authenticated
  using (true);

-- Pemilik yang login hanya dapat menambah kos atas nama akunnya sendiri
drop policy if exists "Pemilik dapat menambah kos milik sendiri" on public.kos;
create policy "Pemilik dapat menambah kos milik sendiri"
  on public.kos
  for insert
  to authenticated
  with check (auth.uid() = owner_id);

-- Pemilik hanya dapat mengubah kos miliknya sendiri dan tidak bisa memindahkan kepemilikan
drop policy if exists "Pemilik dapat mengubah kos milik sendiri" on public.kos;
create policy "Pemilik dapat mengubah kos milik sendiri"
  on public.kos
  for update
  to authenticated
  using (auth.uid() = owner_id)
  with check (auth.uid() = owner_id);

-- Pemilik hanya dapat menghapus kos miliknya sendiri
drop policy if exists "Pemilik dapat menghapus kos milik sendiri" on public.kos;
create policy "Pemilik dapat menghapus kos milik sendiri"
  on public.kos
  for delete
  to authenticated
  using (auth.uid() = owner_id);
