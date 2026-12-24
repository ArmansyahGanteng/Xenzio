create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  email text,
  role text not null default 'user' check (role in ('user','admin')),
  created_at timestamptz not null default now()
);

create table if not exists public.proxy_nodes (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  location text not null,
  protocol text not null check (protocol in ('vless','vmess','trojan','shadowsocks','socks','hysteria2')),
  uri text not null,
  status text not null default 'offline' check (status in ('online','offline','maintenance')),
  created_at timestamptz not null default now()
);

create table if not exists public.access_keys (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid references auth.users(id) on delete set null,
  label text not null,
  token_hash text not null unique,
  status text not null default 'active' check (status in ('active','revoked','expired')),
  expires_at timestamptz,
  created_at timestamptz not null default now()
);

create table if not exists public.subscription_events (
  id bigint generated always as identity primary key,
  access_key_id uuid references public.access_keys(id) on delete set null,
  event_type text not null default 'fetch',
  created_at timestamptz not null default now()
);

create index if not exists access_keys_token_hash_idx on public.access_keys(token_hash);
create index if not exists proxy_nodes_status_idx on public.proxy_nodes(status);
create index if not exists subscription_events_key_idx on public.subscription_events(access_key_id,created_at desc);

create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path=public as $$
begin
  insert into public.profiles(id,email) values(new.id,new.email)
  on conflict(id) do update set email=excluded.email;
  return new;
end;
$$;
drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users
for each row execute procedure public.handle_new_user();

create or replace function public.is_admin()
returns boolean language sql stable security definer set search_path=public as $$
  select exists(select 1 from public.profiles where id=auth.uid() and role='admin');
$$;

alter table public.profiles enable row level security;
alter table public.proxy_nodes enable row level security;
alter table public.access_keys enable row level security;
alter table public.subscription_events enable row level security;

create policy "profile owner can read" on public.profiles for select to authenticated using(id=auth.uid() or public.is_admin());
create policy "admins manage profiles" on public.profiles for all to authenticated using(public.is_admin()) with check(public.is_admin());

create policy "authenticated users read online nodes" on public.proxy_nodes for select to authenticated using(status='online' or public.is_admin());
create policy "admins manage nodes" on public.proxy_nodes for all to authenticated using(public.is_admin()) with check(public.is_admin());

create policy "owners read own keys" on public.access_keys for select to authenticated using(owner_id=auth.uid() or public.is_admin());
create policy "admins manage keys" on public.access_keys for all to authenticated using(public.is_admin()) with check(public.is_admin());

create policy "admins read subscription events" on public.subscription_events for select to authenticated using(public.is_admin());

-- After registering your account, promote the first operator manually in Supabase SQL Editor:
-- update public.profiles set role='admin' where email='YOUR_ADMIN_EMAIL';
-- Then sign out and sign in again.
