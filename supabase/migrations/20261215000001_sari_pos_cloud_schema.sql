-- Sari POS Cloud Schema (Phase 5 & Phase 6: Registration, Manual & Automatic Backups, Trial & Plan State)

create table if not exists public.stores (
  id uuid primary key,
  owner_id uuid not null references auth.users(id) on delete cascade,
  store_name text not null check (length(trim(store_name)) > 0),
  registered_at timestamptz not null default now(),
  setup_completed_at timestamptz,
  trial_starts_at timestamptz,
  trial_ends_at timestamptz,
  paid_expires_at timestamptz,
  updated_at timestamptz not null default now()
);

create index if not exists idx_stores_owner_id on public.stores (owner_id);

-- Prevent trial_starts_at / trial_ends_at from ever being reset once initialized.
create or replace function public.preserve_store_trial_dates()
returns trigger
language plpgsql
security invoker
set search_path = ''
as $$
begin
  if old.trial_starts_at is not null then
    new.trial_starts_at := old.trial_starts_at;
  end if;
  if old.trial_ends_at is not null then
    new.trial_ends_at := old.trial_ends_at;
  end if;
  new.updated_at := now();
  return new;
end;
$$;

drop trigger if exists trg_preserve_store_trial_dates on public.stores;
create trigger trg_preserve_store_trial_dates
before update on public.stores
for each row
execute function public.preserve_store_trial_dates();

alter table public.stores enable row level security;

create policy "stores_select_own" on public.stores
  for select to authenticated
  using ((select auth.uid()) = owner_id);

create policy "stores_insert_own" on public.stores
  for insert to authenticated
  with check ((select auth.uid()) = owner_id);

create policy "stores_update_own" on public.stores
  for update to authenticated
  using ((select auth.uid()) = owner_id)
  with check ((select auth.uid()) = owner_id);

create policy "stores_delete_own" on public.stores
  for delete to authenticated
  using ((select auth.uid()) = owner_id);

create table if not exists public.store_backups (
  version_id uuid primary key,
  owner_id uuid not null references auth.users(id) on delete cascade,
  store_id uuid not null references public.stores(id) on delete cascade,
  backup_kind text not null check (backup_kind in ('free_latest', 'auto_latest', 'daily_point')),
  day_key text,
  through_seq bigint not null check (through_seq >= 0),
  schema_version integer not null check (schema_version >= 1),
  manifest_hash text not null,
  storage_path text not null,
  published_at timestamptz not null default now()
);

create index if not exists idx_store_backups_owner_store_published
  on public.store_backups (owner_id, store_id, published_at desc);

create index if not exists idx_store_backups_store_kind_day
  on public.store_backups (store_id, backup_kind, day_key);

alter table public.store_backups enable row level security;

create policy "store_backups_select_own" on public.store_backups
  for select to authenticated
  using ((select auth.uid()) = owner_id);

create policy "store_backups_insert_own" on public.store_backups
  for insert to authenticated
  with check ((select auth.uid()) = owner_id);

create policy "store_backups_update_own" on public.store_backups
  for update to authenticated
  using ((select auth.uid()) = owner_id)
  with check ((select auth.uid()) = owner_id);

create policy "store_backups_delete_own" on public.store_backups
  for delete to authenticated
  using ((select auth.uid()) = owner_id);

revoke all on public.stores from anon;
revoke all on public.store_backups from anon;
grant select, insert, update, delete on public.stores to authenticated;
grant select, insert, update, delete on public.store_backups to authenticated;

-- Private storage bucket for canonical JSON store snapshots
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('sari-pos-backups', 'sari-pos-backups', false, 10485760, array['application/json'])
on conflict (id) do nothing;

create policy "sari_pos_backups_select_own" on storage.objects
  for select to authenticated
  using (
    bucket_id = 'sari-pos-backups'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );

create policy "sari_pos_backups_insert_own" on storage.objects
  for insert to authenticated
  with check (
    bucket_id = 'sari-pos-backups'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );

create policy "sari_pos_backups_update_own" on storage.objects
  for update to authenticated
  using (
    bucket_id = 'sari-pos-backups'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  )
  with check (
    bucket_id = 'sari-pos-backups'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );

create policy "sari_pos_backups_delete_own" on storage.objects
  for delete to authenticated
  using (
    bucket_id = 'sari-pos-backups'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );
