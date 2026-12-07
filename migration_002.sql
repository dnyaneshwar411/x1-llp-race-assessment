-- ============================================================================
-- COMMUNITY LIBRARY — DATABASE MIGRATION
-- Part 2 of the assignment
-- ============================================================================


-- ----------------------------------------------------------------------------
-- 1. RESERVATIONS TABLE
-- ----------------------------------------------------------------------------

create table if not exists reservations (
  id           uuid primary key default gen_random_uuid(),
  book_id      uuid not null references books(id) on delete cascade,
  member_id    uuid not null references members(id) on delete cascade,
  status       text not null default 'active'
                 check (status in ('active', 'fulfilled', 'cancelled', 'expired')),
  reserved_at  timestamptz not null default now(),
  notified_at  timestamptz,
  check (notified_at is null or notified_at >= reserved_at)
);


-- ----------------------------------------------------------------------------
-- 2. PREVENT DUPLICATE OPEN RESERVATIONS & ADD INDEXES
-- ----------------------------------------------------------------------------
create unique index if not exists uq_reservations_active_member_book
  on reservations (member_id, book_id)
  where status = 'active';

create index if not exists idx_reservations_member on reservations (member_id);
create index if not exists idx_reservations_book_queue on reservations (book_id, status, reserved_at);


-- ----------------------------------------------------------------------------
-- 3. ROW LEVEL SECURITY
-- ----------------------------------------------------------------------------

alter table reservations enable row level security;

create policy reservations_select_own on reservations
  for select
  using (auth.uid() = member_id);

create policy reservations_insert_own on reservations
  for insert
  with check (auth.uid() = member_id);

create policy reservations_update_own on reservations
  for update
  using (auth.uid() = member_id)
  with check (auth.uid() = member_id);


-- ----------------------------------------------------------------------------
-- 4. VERIFICATION
-- ----------------------------------------------------------------------------

do $$
declare v_ok boolean;
begin
  select exists (
    select 1
      from information_schema.tables
     where table_schema = 'public'
       and table_name = 'reservations'
  ) into v_ok;
  raise notice '[1/3] reservations table created ... %', case when v_ok then 'PASS' else 'FAIL' end;

  select coalesce(c.relrowsecurity, false) into v_ok
    from pg_class c
    join pg_namespace n on n.oid = c.relnamespace
   where n.nspname = 'public'
     and c.relname = 'reservations';
  raise notice '[2/3] rls enabled on reservations .. %', case when v_ok then 'PASS' else 'FAIL' end;

  select exists (
    select 1
      from pg_indexes
     where schemaname = 'public'
       and tablename = 'reservations'
       and indexname = 'uq_reservations_active_member_book'
  ) into v_ok;
  raise notice '[3/3] open reservation guard set ... %', case when v_ok then 'PASS' else 'FAIL' end;
end$$;

-- END MIGRATION 002