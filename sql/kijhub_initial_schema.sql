create schema if not exists private;
revoke all on schema private from public, anon, authenticated;
create table if not exists public.profiles (
 id uuid primary key references auth.users(id) on delete cascade,
 email text, full_name text not null default '', student_id text unique, major text, phone text,
 role text not null default 'user' check(role in ('user','admin')),
 created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table if not exists public.activities (
 id uuid primary key default gen_random_uuid(), title text not null, description text not null default '',
 location text not null default '', starts_at timestamptz not null, ends_at timestamptz, image_url text,
 status text not null default 'published' check(status in ('draft','published','cancelled')),
 created_by uuid references auth.users(id) on delete set null,
 created_at timestamptz not null default now(), updated_at timestamptz not null default now(),
 constraint activity_dates_valid check(ends_at is null or ends_at >= starts_at)
);
create table if not exists public.activity_registrations (
 id uuid primary key default gen_random_uuid(), activity_id uuid not null references public.activities(id) on delete cascade,
 user_id uuid not null references auth.users(id) on delete cascade, registered_at timestamptz not null default now(),
 status text not null default 'registered' check(status in ('registered','cancelled','attended')),
 unique(activity_id,user_id)
);
create or replace function private.is_admin() returns boolean language sql stable security definer set search_path=''
as $$ select exists(select 1 from public.profiles p where p.id=(select auth.uid()) and p.role='admin'); $$;
revoke all on function private.is_admin() from public;
grant usage on schema private to authenticated;
grant execute on function private.is_admin() to authenticated;
create or replace function public.handle_new_user() returns trigger language plpgsql security definer set search_path=''
as $$ begin
 insert into public.profiles(id,email,full_name,student_id,major,phone)
 values(new.id,new.email,coalesce(new.raw_user_meta_data->>'full_name',''),nullif(new.raw_user_meta_data->>'student_id',''),nullif(new.raw_user_meta_data->>'major',''),nullif(new.raw_user_meta_data->>'phone',''))
 on conflict(id) do update set email=excluded.email;
 return new; end; $$;
revoke all on function public.handle_new_user() from public,anon,authenticated;
drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users for each row execute procedure public.handle_new_user();
create or replace function public.set_updated_at() returns trigger language plpgsql set search_path=''
as $$ begin new.updated_at=now(); return new; end; $$;
drop trigger if exists profiles_updated_at on public.profiles;
create trigger profiles_updated_at before update on public.profiles for each row execute procedure public.set_updated_at();
drop trigger if exists activities_updated_at on public.activities;
create trigger activities_updated_at before update on public.activities for each row execute procedure public.set_updated_at();
alter table public.profiles enable row level security;
alter table public.activities enable row level security;
alter table public.activity_registrations enable row level security;
drop policy if exists profiles_select_own_or_admin on public.profiles;
create policy profiles_select_own_or_admin on public.profiles for select to authenticated using(id=(select auth.uid()) or (select private.is_admin()));
drop policy if exists profiles_update_own_or_admin on public.profiles;
create policy profiles_update_own_or_admin on public.profiles for update to authenticated using(id=(select auth.uid()) or (select private.is_admin())) with check((id=(select auth.uid()) and role='user') or (select private.is_admin()));
drop policy if exists activities_read_published_or_admin on public.activities;
create policy activities_read_published_or_admin on public.activities for select to anon,authenticated using(status='published' or (select private.is_admin()));
drop policy if exists activities_admin_insert on public.activities;
create policy activities_admin_insert on public.activities for insert to authenticated with check((select private.is_admin()));
drop policy if exists activities_admin_update on public.activities;
create policy activities_admin_update on public.activities for update to authenticated using((select private.is_admin())) with check((select private.is_admin()));
drop policy if exists activities_admin_delete on public.activities;
create policy activities_admin_delete on public.activities for delete to authenticated using((select private.is_admin()));
drop policy if exists registrations_read_own_or_admin on public.activity_registrations;
create policy registrations_read_own_or_admin on public.activity_registrations for select to authenticated using(user_id=(select auth.uid()) or (select private.is_admin()));
drop policy if exists registrations_insert_own_published on public.activity_registrations;
create policy registrations_insert_own_published on public.activity_registrations for insert to authenticated with check(user_id=(select auth.uid()) and exists(select 1 from public.activities a where a.id=activity_id and a.status='published'));
drop policy if exists registrations_cancel_own_or_admin on public.activity_registrations;
create policy registrations_cancel_own_or_admin on public.activity_registrations for update to authenticated using(user_id=(select auth.uid()) or (select private.is_admin())) with check(user_id=(select auth.uid()) or (select private.is_admin()));
grant select,insert,update on public.profiles to authenticated;
grant select on public.activities to anon,authenticated;
grant insert,update,delete on public.activities to authenticated;
grant select,insert,update on public.activity_registrations to authenticated;
create index if not exists activities_starts_at_idx on public.activities(starts_at);
create index if not exists activities_status_idx on public.activities(status);
create index if not exists registrations_user_id_idx on public.activity_registrations(user_id);
create index if not exists registrations_activity_id_idx on public.activity_registrations(activity_id);
