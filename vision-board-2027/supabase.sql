-- Run this once in Supabase Dashboard → SQL Editor.
create extension if not exists pgcrypto;

create table if not exists public.goals (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  category text not null default 'A vision',
  title text not null,
  description text not null default '',
  target_date date,
  cover_url text,
  created_at timestamptz not null default now()
);

create table if not exists public.milestones (
  id uuid primary key default gen_random_uuid(),
  goal_id uuid not null references public.goals(id) on delete cascade,
  owner_id uuid not null references auth.users(id) on delete cascade,
  title text not null,
  description text not null default '',
  completed boolean not null default false,
  image_url text,
  sort_order integer not null default 0,
  created_at timestamptz not null default now()
);

alter table public.goals enable row level security;
alter table public.milestones enable row level security;

-- Anyone can view the public vision board. Only the signed-in owner can change it.
drop policy if exists "Public can read goals" on public.goals;
create policy "Public can read goals" on public.goals for select using (true);
drop policy if exists "Owner can insert goals" on public.goals;
create policy "Owner can insert goals" on public.goals for insert to authenticated with check (owner_id = auth.uid());
drop policy if exists "Owner can update goals" on public.goals;
create policy "Owner can update goals" on public.goals for update to authenticated using (owner_id = auth.uid()) with check (owner_id = auth.uid());
drop policy if exists "Owner can delete goals" on public.goals;
create policy "Owner can delete goals" on public.goals for delete to authenticated using (owner_id = auth.uid());

drop policy if exists "Public can read milestones" on public.milestones;
create policy "Public can read milestones" on public.milestones for select using (true);
drop policy if exists "Owner can insert milestones" on public.milestones;
create policy "Owner can insert milestones" on public.milestones for insert to authenticated with check (owner_id = auth.uid() and exists (select 1 from public.goals g where g.id = goal_id and g.owner_id = auth.uid()));
drop policy if exists "Owner can update milestones" on public.milestones;
create policy "Owner can update milestones" on public.milestones for update to authenticated using (owner_id = auth.uid()) with check (owner_id = auth.uid());
drop policy if exists "Owner can delete milestones" on public.milestones;
create policy "Owner can delete milestones" on public.milestones for delete to authenticated using (owner_id = auth.uid());

-- Public image URLs are viewable on the board; uploads are restricted to the owner's folder.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('vision-photos', 'vision-photos', true, 10485760, array['image/jpeg','image/png','image/webp','image/gif'])
on conflict (id) do update set public = true, file_size_limit = 10485760,
  allowed_mime_types = array['image/jpeg','image/png','image/webp','image/gif'];

drop policy if exists "Public can view vision photos" on storage.objects;
create policy "Public can view vision photos" on storage.objects for select using (bucket_id = 'vision-photos');
drop policy if exists "Owner can upload vision photos" on storage.objects;
create policy "Owner can upload vision photos" on storage.objects for insert to authenticated
with check (bucket_id = 'vision-photos' and (storage.foldername(name))[1] = auth.uid()::text);
drop policy if exists "Owner can update vision photos" on storage.objects;
create policy "Owner can update vision photos" on storage.objects for update to authenticated
using (bucket_id = 'vision-photos' and (storage.foldername(name))[1] = auth.uid()::text)
with check (bucket_id = 'vision-photos' and (storage.foldername(name))[1] = auth.uid()::text);
drop policy if exists "Owner can delete vision photos" on storage.objects;
create policy "Owner can delete vision photos" on storage.objects for delete to authenticated
using (bucket_id = 'vision-photos' and (storage.foldername(name))[1] = auth.uid()::text);
