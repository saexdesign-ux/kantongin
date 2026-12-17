-- Kantongin - skema database (Supabase terbaru)
-- Cara pakai: Dashboard > SQL Editor > New query > tempel semua > Run

-- 1. Tabel
create table public.profiles (
  id uuid primary key references auth.users on delete cascade,
  email text, nama text, hp text,
  consent_at timestamptz,
  created_at timestamptz default now()
);
create table public.app_data (
  user_id uuid primary key references auth.users on delete cascade,
  data jsonb not null,
  updated_at timestamptz default now()
);

-- 2. Row Level Security: pengguna hanya melihat datanya sendiri
alter table public.profiles enable row level security;
alter table public.app_data enable row level security;

create policy "profil: baca milik sendiri" on public.profiles
  for select to authenticated using ((select auth.uid()) = id);
create policy "profil: ubah milik sendiri" on public.profiles
  for update to authenticated
  using ((select auth.uid()) = id) with check ((select auth.uid()) = id);
create policy "data: akses milik sendiri" on public.app_data
  for all to authenticated
  using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);

-- 3. GRANT eksplisit (wajib di proyek baru: tabel baru tidak otomatis
--    terbuka ke Data API). Hanya pengguna login yang diberi akses.
grant select, update on table public.profiles to authenticated;
grant select, insert, update, delete on table public.app_data to authenticated;
grant select, insert, update, delete on table public.profiles, public.app_data to service_role;

-- 4. Profil otomatis dibuat saat pengguna mendaftar
create function public.handle_new_user() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  insert into public.profiles (id, email, nama, hp, consent_at)
  values (new.id, new.email,
          new.raw_user_meta_data->>'nama',
          new.raw_user_meta_data->>'hp',
          case when (new.raw_user_meta_data->>'consent')::boolean then now() end);
  return new;
end $$;

-- fungsi ini hanya boleh dipanggil oleh trigger, bukan lewat API
revoke execute on function public.handle_new_user() from public, anon, authenticated;

create trigger on_auth_user_created after insert on auth.users
  for each row execute function public.handle_new_user();

-- 5. Query untuk admin (jalankan di SQL Editor, bukan di aplikasi)
-- select nama, email, hp, created_at from public.profiles order by created_at desc;
-- select count(*) as total_pengguna from public.profiles;
