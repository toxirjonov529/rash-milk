-- RASH-MIK: foydalanuvchilar ma'lumotini bir-biridan ajratish
-- 1) Avval Supabase -> SQL Editor'da jadvallaringiz backupini oling.
-- 2) YOUR_EMAIL_HERE o'rniga hozirgi Rash-mik egasining ro'yxatdan o'tgan emailini yozing.
-- 3) Shu faylni to'liq SQL Editor'da ishga tushiring.

begin;

alter table public.entries add column if not exists owner_id uuid references auth.users(id);
alter table public.settings add column if not exists owner_id uuid references auth.users(id);
alter table public.closed add column if not exists owner_id uuid references auth.users(id);

do $$
declare
  v_owner uuid;
  v_email text := 'toxirjonovbegzod12@gmail.com';
  v_pk text;
begin
  select id into v_owner
  from auth.users
  where lower(email) = lower(v_email)
  limit 1;

  if v_owner is null then
    raise exception 'Email topilmadi. toxirjonovbegzod12@gmail.com qiymatini Supabase Auth dagi egasining emailiga almashtiring.';
  end if;

  -- Avvalgi umumiy ma'lumotlar hozirgi egasining hisobiga biriktiriladi.
  update public.entries set owner_id = v_owner where owner_id is null;
  update public.settings set owner_id = v_owner where owner_id is null;
  update public.closed set owner_id = v_owner where owner_id is null;

  -- settings jadvalida id oldin yagona bo'lgan; endi har bir foydalanuvchida main bo'lishi mumkin.
  select conname into v_pk
  from pg_constraint
  where conrelid = 'public.settings'::regclass and contype = 'p'
  limit 1;
  if v_pk is not null then
    execute format('alter table public.settings drop constraint %I', v_pk);
  end if;
  alter table public.settings add constraint settings_pkey primary key (owner_id, id);

  -- closed jadvalida davr raqami har bir foydalanuvchi uchun alohida bo'ladi.
  select conname into v_pk
  from pg_constraint
  where conrelid = 'public.closed'::regclass and contype = 'p'
  limit 1;
  if v_pk is not null then
    execute format('alter table public.closed drop constraint %I', v_pk);
  end if;
  alter table public.closed add constraint closed_pkey primary key (owner_id, per);
end $$;

alter table public.entries alter column owner_id set not null;
alter table public.settings alter column owner_id set not null;
alter table public.closed alter column owner_id set not null;

create index if not exists entries_owner_id_idx on public.entries(owner_id);
create index if not exists closed_owner_id_idx on public.closed(owner_id);

-- Eski, keng ruxsat beruvchi policy'lar qolib ketmasligi uchun shu 3 jadval policy'larini yangilaymiz.
do $$
declare p record;
begin
  for p in
    select schemaname, tablename, policyname
    from pg_policies
    where schemaname = 'public'
      and tablename in ('entries', 'settings', 'closed')
  loop
    execute format('drop policy if exists %I on %I.%I', p.policyname, p.schemaname, p.tablename);
  end loop;
end $$;

alter table public.entries enable row level security;
alter table public.settings enable row level security;
alter table public.closed enable row level security;

create policy "users manage only their own entries"
on public.entries for all to authenticated
using (owner_id = auth.uid())
with check (owner_id = auth.uid());

create policy "users manage only their own settings"
on public.settings for all to authenticated
using (owner_id = auth.uid())
with check (owner_id = auth.uid());

create policy "users manage only their own closed periods"
on public.closed for all to authenticated
using (owner_id = auth.uid())
with check (owner_id = auth.uid());

grant select, insert, update, delete on public.entries to authenticated;
grant select, insert, update, delete on public.settings to authenticated;
grant select, insert, update, delete on public.closed to authenticated;

commit;
