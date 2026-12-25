-- Cake and Joy database setup
-- Run this entire script in Supabase Dashboard > SQL Editor.
create extension if not exists pgcrypto;

create table if not exists public.admin_users (
  user_id uuid primary key references auth.users(id) on delete cascade,
  created_at timestamptz not null default now()
);

create table if not exists public.cakes (
  id uuid primary key default gen_random_uuid(),
  name text not null check (char_length(name) between 1 and 100),
  category text not null check (category in ('kids','anniversary','big','wedding','photo','classic')),
  price numeric(10,2) not null check (price > 0),
  description text not null default '',
  image_url text,
  is_available boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.admin_users enable row level security;
alter table public.cakes enable row level security;

-- An authenticated user may check only their own admin membership.
drop policy if exists "Users can check their own admin membership" on public.admin_users;
create policy "Users can check their own admin membership" on public.admin_users
for select to authenticated using (user_id = auth.uid());

-- Anyone can view available cake listings on the public website.
drop policy if exists "Public can view available cakes" on public.cakes;
create policy "Public can view available cakes" on public.cakes
for select to anon, authenticated using (is_available = true);

-- Signed-in admins can view all cakes, including hidden/unavailable listings.
drop policy if exists "Admins can view all cakes" on public.cakes;
create policy "Admins can view all cakes" on public.cakes
for select to authenticated using (
  exists (select 1 from public.admin_users a where a.user_id = auth.uid())
);

drop policy if exists "Admins can insert cakes" on public.cakes;
create policy "Admins can insert cakes" on public.cakes
for insert to authenticated with check (
  exists (select 1 from public.admin_users a where a.user_id = auth.uid())
);

drop policy if exists "Admins can update cakes" on public.cakes;
create policy "Admins can update cakes" on public.cakes
for update to authenticated using (
  exists (select 1 from public.admin_users a where a.user_id = auth.uid())
) with check (
  exists (select 1 from public.admin_users a where a.user_id = auth.uid())
);

drop policy if exists "Admins can delete cakes" on public.cakes;
create policy "Admins can delete cakes" on public.cakes
for delete to authenticated using (
  exists (select 1 from public.admin_users a where a.user_id = auth.uid())
);

-- Public image bucket: product images can be shown on the public website.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('cake-images', 'cake-images', true, 5242880, array['image/jpeg','image/png','image/webp'])
on conflict (id) do update set public = true, file_size_limit = 5242880,
allowed_mime_types = array['image/jpeg','image/png','image/webp'];

drop policy if exists "Public can view cake images" on storage.objects;
create policy "Public can view cake images" on storage.objects
for select to anon, authenticated using (bucket_id = 'cake-images');

drop policy if exists "Admins can upload cake images" on storage.objects;
create policy "Admins can upload cake images" on storage.objects
for insert to authenticated with check (
  bucket_id = 'cake-images' and exists (
    select 1 from public.admin_users a where a.user_id = auth.uid()
  )
);

drop policy if exists "Admins can update cake images" on storage.objects;
create policy "Admins can update cake images" on storage.objects
for update to authenticated using (
  bucket_id = 'cake-images' and exists (
    select 1 from public.admin_users a where a.user_id = auth.uid()
  )
) with check (
  bucket_id = 'cake-images' and exists (
    select 1 from public.admin_users a where a.user_id = auth.uid()
  )
);

drop policy if exists "Admins can delete cake images" on storage.objects;
create policy "Admins can delete cake images" on storage.objects
for delete to authenticated using (
  bucket_id = 'cake-images' and exists (
    select 1 from public.admin_users a where a.user_id = auth.uid()
  )
);
