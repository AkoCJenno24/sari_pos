-- Harden public.stores entitlements so authenticated clients cannot forge
-- trial dates or self-grant paid subscriptions (paid_expires_at).
-- Only service_role / billing webhooks may mutate paid_expires_at.

create or replace function public.preserve_store_trial_dates()
returns trigger
language plpgsql
security invoker
set search_path = ''
as $$
begin
  if tg_op = 'INSERT' then
    if current_user in ('authenticated', 'anon') then
      new.paid_expires_at := null;
      if new.setup_completed_at is not null then
        new.setup_completed_at := now();
        new.trial_starts_at := now();
        new.trial_ends_at := now() + interval '60 days';
      else
        new.trial_starts_at := null;
        new.trial_ends_at := null;
      end if;
    end if;
    new.updated_at := now();
    return new;
  end if;

  -- UPDATE: preserve immutable setup and trial timestamps once set.
  if old.setup_completed_at is not null then
    new.setup_completed_at := old.setup_completed_at;
  end if;
  if old.trial_starts_at is not null then
    new.trial_starts_at := old.trial_starts_at;
  end if;
  if old.trial_ends_at is not null then
    new.trial_ends_at := old.trial_ends_at;
  end if;

  if current_user in ('authenticated', 'anon') then
    -- Never allow clients to self-grant or extend paid subscriptions.
    new.paid_expires_at := old.paid_expires_at;

    -- Server-authoritatively stamp the 60-day trial when setup completes.
    if old.setup_completed_at is null and new.setup_completed_at is not null then
      new.setup_completed_at := now();
      new.trial_starts_at := now();
      new.trial_ends_at := now() + interval '60 days';
    elsif old.trial_starts_at is null then
      new.trial_starts_at := null;
      new.trial_ends_at := null;
    end if;
  end if;

  new.updated_at := now();
  return new;
end;
$$;

drop trigger if exists trg_preserve_store_trial_dates on public.stores;
create trigger trg_preserve_store_trial_dates
before insert or update on public.stores
for each row
execute function public.preserve_store_trial_dates();
