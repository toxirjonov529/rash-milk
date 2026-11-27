-- Rash-mik v4: mijozlar jadvali (telefon raqami va ro'yxat uchun)
create table if not exists public.customers (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  name text not null,
  place text not null default '',
  phone text not null default '',
  created_at timestamptz not null default now()
);
create index if not exists customers_owner_id_idx on public.customers(owner_id);
alter table public.customers enable row level security;
drop policy if exists "users manage own customers" on public.customers;
create policy "users manage own customers" on public.customers for all to authenticated
  using (owner_id = auth.uid()) with check (owner_id = auth.uid());
grant select, insert, update, delete on public.customers to authenticated;
