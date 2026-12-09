-- Entitlements and metering for the next VEZQO revenue rollout.
-- All writes are server-only until a reviewed API flow is shipped.

create table if not exists public.creator_entitlements (
  id uuid primary key default gen_random_uuid(),
  creator_id uuid not null references auth.users(id) on delete cascade,
  test_id uuid references public.tests(id) on delete cascade,
  entitlement_type text not null check (entitlement_type in ('premium_report','extra_responses','business_research')),
  source_order_id uuid references public.orders(id) on delete set null,
  quantity_total bigint not null default 1 check (quantity_total >= 0),
  quantity_used bigint not null default 0 check (quantity_used >= 0 and quantity_used <= quantity_total),
  status text not null default 'active' check (status in ('pending','active','exhausted','expired','revoked')),
  expires_at timestamptz,
  created_at timestamptz not null default now(),
  check (test_id is not null or entitlement_type <> 'extra_responses')
);
create index if not exists creator_entitlements_owner_status_idx on public.creator_entitlements(creator_id,status,expires_at);
alter table public.creator_entitlements enable row level security;
create policy "Creators can view their entitlements" on public.creator_entitlements
  for select to authenticated using (creator_id = (select auth.uid()));

create table if not exists public.response_quota_ledger (
  id uuid primary key default gen_random_uuid(),
  creator_id uuid not null references auth.users(id) on delete cascade,
  test_id uuid not null references public.tests(id) on delete cascade,
  entitlement_id uuid references public.creator_entitlements(id) on delete set null,
  entry_type text not null check (entry_type in ('grant','consume','refund','adjustment')),
  quantity bigint not null check (quantity > 0),
  source_reference text,
  idempotency_key text not null unique,
  created_at timestamptz not null default now()
);
create index if not exists response_quota_ledger_test_created_idx on public.response_quota_ledger(test_id,created_at desc);
alter table public.response_quota_ledger enable row level security;
create policy "Creators can view their quota history" on public.response_quota_ledger
  for select to authenticated using (creator_id = (select auth.uid()));

create table if not exists public.api_usage_events (
  id uuid primary key default gen_random_uuid(),
  api_key_id uuid not null references public.vezqo_api_keys(id) on delete cascade,
  owner_id uuid not null references auth.users(id) on delete cascade,
  endpoint text not null,
  request_units integer not null default 1 check (request_units > 0),
  billable_units integer not null default 0 check (billable_units >= 0),
  status_code integer check (status_code between 100 and 599),
  occurred_at timestamptz not null default now()
);
create index if not exists api_usage_events_owner_time_idx on public.api_usage_events(owner_id,occurred_at desc);
create index if not exists api_usage_events_key_time_idx on public.api_usage_events(api_key_id,occurred_at desc);
alter table public.api_usage_events enable row level security;
create policy "API customers can view their usage" on public.api_usage_events
  for select to authenticated using (owner_id = (select auth.uid()));

-- No client insert/update/delete policies: only trusted server-side handlers may write these ledgers.
