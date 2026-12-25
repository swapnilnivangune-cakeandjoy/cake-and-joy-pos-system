-- Cake and Joy: customer enquiry management migration. Run once in Supabase SQL Editor.
create extension if not exists pgcrypto;
create sequence if not exists public.enquiry_number_seq;
create table if not exists public.enquiries (
 id uuid primary key default gen_random_uuid(), enquiry_number text unique,
 customer_name text not null check (char_length(trim(customer_name)) between 2 and 100),
 phone text not null check (char_length(regexp_replace(phone, '\D', '', 'g')) between 8 and 15),
 cake_id uuid references public.cakes(id) on delete set null, cake_name text not null default 'Custom cake',
 cake_category text, price_snapshot numeric(12,2) check (price_snapshot is null or price_snapshot >= 0),
 occasion text, flavour text, weight text, required_date date,
 details text check (details is null or char_length(details) <= 2000),
 source text not null default 'custom' check (source in ('custom','catalogue')),
 status text not null default 'new' check (status in ('new','contacted','confirmed','completed','cancelled')),
 created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create or replace function public.set_enquiry_number() returns trigger language plpgsql as $$ begin
 if new.enquiry_number is null then new.enquiry_number := 'CJ-' || to_char(now(),'YYMMDD') || '-' || lpad(nextval('public.enquiry_number_seq')::text,5,'0'); end if; return new; end; $$;
drop trigger if exists trg_set_enquiry_number on public.enquiries;
create trigger trg_set_enquiry_number before insert on public.enquiries for each row execute function public.set_enquiry_number();
alter table public.enquiries enable row level security;
drop policy if exists "Public can submit enquiries" on public.enquiries;
create policy "Public can submit enquiries" on public.enquiries for insert to anon, authenticated with check (status='new' and char_length(trim(customer_name)) between 2 and 100 and char_length(regexp_replace(phone, '\D', '', 'g')) between 8 and 15);
drop policy if exists "Admins can view enquiries" on public.enquiries;
create policy "Admins can view enquiries" on public.enquiries for select to authenticated using (exists(select 1 from public.admin_users a where a.user_id=auth.uid()));
drop policy if exists "Admins can update enquiries" on public.enquiries;
create policy "Admins can update enquiries" on public.enquiries for update to authenticated using (exists(select 1 from public.admin_users a where a.user_id=auth.uid())) with check (exists(select 1 from public.admin_users a where a.user_id=auth.uid()));
grant usage on schema public to anon, authenticated;
grant insert on public.enquiries to anon, authenticated;
grant select, update on public.enquiries to authenticated;
grant usage, select on sequence public.enquiry_number_seq to anon, authenticated;
grant select on public.admin_users to authenticated;
grant select, insert, update, delete on public.cakes to authenticated;
grant select on public.cakes to anon;
