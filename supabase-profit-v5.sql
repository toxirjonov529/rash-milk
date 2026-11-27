-- Rash-mik v5: zavodga sotish narxi va foyda hisobi
alter table public.settings add column if not exists sell_fat numeric;
alter table public.settings add column if not exists sell_skim numeric;
alter table public.closed add column if not exists sell_fat numeric;
alter table public.closed add column if not exists sell_skim numeric;
