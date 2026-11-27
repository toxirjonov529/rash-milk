-- Rash-mik v3: har bir yozuvga sut narxi qo'shiladi
alter table public.entries add column if not exists price numeric;
grant select, insert, update, delete on public.entries to authenticated;
