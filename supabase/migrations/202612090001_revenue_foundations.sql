-- VEZQO commercial revenue foundations.
-- Additive only: does not alter existing voting, test, package, order or payment tables.
-- Secret values must never be stored in plaintext; API keys are stored as hashes.

create table if not exists public.creator_subscriptions (
  id uuid primary key default gen_random_uuid(),
  creator_id uuid not null references auth.users(id) on delete cascade,
  plan_code text not null check (plan_code in ('creator_monthly','creator_annual')),
  status text not null default 'pending' check (status in ('pending','active','past_due','cancelled','expired')),
  provider text not null default 'cashfree' check (provider in ('cashfree','manual')),
  provider_subscription_id text unique,
  current_period_start timestamptz,
  current_period_end timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index if not exists creator_subscriptions_creator_status_idx on public.creator_subscriptions(creator_id,status);
alter table public.creator_subscriptions enable row level security;
create policy "Creators can view their subscriptions" on public.creator_subscriptions
  for select to authenticated using (creator_id = (select auth.uid()));

create table if not exists public.featured_placements (
  id uuid primary key default gen_random_uuid(),
  creator_id uuid not null references auth.users(id) on delete cascade,
  test_id uuid not null references public.tests(id) on delete cascade,
  placement_type text not null check (placement_type in ('featured','category_spotlight')),
  status text not null default 'pending' check (status in ('pending','active','completed','cancelled','rejected')),
  starts_at timestamptz,
  ends_at timestamptz,
  amount_paise bigint not null check (amount_paise >= 0),
  currency text not null default 'INR' check (currency in ('INR','USD')),
  payment_reference text unique,
  is_sponsored boolean not null default true,
  created_at timestamptz not null default now(),
  check (ends_at is null or starts_at is null or ends_at > starts_at)
);
create index if not exists featured_placements_live_idx on public.featured_placements(status,starts_at,ends_at);
alter table public.featured_placements enable row level security;
create policy "Creators can view their placements" on public.featured_placements
  for select to authenticated using (creator_id = (select auth.uid()));

create table if not exists public.business_campaigns (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid references auth.users(id) on delete set null,
  company_name text not null,
  contact_email text not null,
  campaign_type text not null check (campaign_type in ('brand_validation','research','sponsored_challenge','enterprise','white_label')),
  status text not null default 'lead' check (status in ('lead','qualified','proposal','active','completed','declined')),
  brief text not null,
  budget_currency text not null default 'INR' check (budget_currency in ('INR','USD')),
  budget_minor bigint check (budget_minor is null or budget_minor >= 0),
  private_notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index if not exists business_campaigns_status_created_idx on public.business_campaigns(status,created_at desc);
alter table public.business_campaigns enable row level security;
create policy "Campaign owners can view their campaigns" on public.business_campaigns
  for select to authenticated using (owner_id = (select auth.uid()));

create table if not exists public.affiliate_conversions (
  id uuid primary key default gen_random_uuid(),
  affiliate_user_id uuid not null references auth.users(id) on delete cascade,
  click_id uuid references public.affiliate_clicks(id) on delete set null,
  external_order_reference text,
  commission_minor bigint not null default 0 check (commission_minor >= 0),
  currency text not null default 'INR' check (currency in ('INR','USD')),
  status text not null default 'pending' check (status in ('pending','approved','paid','reversed')),
  approved_at timestamptz,
  paid_at timestamptz,
  created_at timestamptz not null default now(),
  unique (affiliate_user_id, external_order_reference)
);
create index if not exists affiliate_conversions_user_status_idx on public.affiliate_conversions(affiliate_user_id,status);
alter table public.affiliate_conversions enable row level security;
create policy "Affiliates can view their conversions" on public.affiliate_conversions
  for select to authenticated using (affiliate_user_id = (select auth.uid()));

create table if not exists public.vezqo_api_keys (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  label text not null,
  key_prefix text not null,
  key_hash text not null unique,
  scopes text[] not null default array['votes:read']::text[],
  status text not null default 'active' check (status in ('active','revoked')),
  last_used_at timestamptz,
  expires_at timestamptz,
  created_at timestamptz not null default now(),
  revoked_at timestamptz
);
create index if not exists vezqo_api_keys_owner_status_idx on public.vezqo_api_keys(owner_id,status);
alter table public.vezqo_api_keys enable row level security;
create policy "Owners can view their API key metadata" on public.vezqo_api_keys
  for select to authenticated using (owner_id = (select auth.uid()));

create table if not exists public.advertiser_campaigns (
  id uuid primary key default gen_random_uuid(),
  advertiser_id uuid references auth.users(id) on delete set null,
  business_name text not null,
  contact_email text not null,
  campaign_name text not null,
  ad_format text not null check (ad_format in ('display','native','video','newsletter')),
  status text not null default 'pending_review' check (status in ('pending_review','approved','scheduled','active','paused','completed','rejected')),
  destination_url text not null,
  creative_url text,
  starts_at timestamptz,
  ends_at timestamptz,
  budget_minor bigint not null check (budget_minor >= 0),
  currency text not null default 'INR' check (currency in ('INR','USD')),
  disclosure_label text not null default 'Sponsored',
  moderation_notes text,
  created_at timestamptz not null default now(),
  check (ends_at is null or starts_at is null or ends_at > starts_at)
);
create index if not exists advertiser_campaigns_status_schedule_idx on public.advertiser_campaigns(status,starts_at,ends_at);
alter table public.advertiser_campaigns enable row level security;
create policy "Advertisers can view their campaigns" on public.advertiser_campaigns
  for select to authenticated using (advertiser_id = (select auth.uid()));

-- No public policies are granted for commercial, billing, API-key, or advertiser data.
-- Public sponsored inventory must be exposed through a separately reviewed, minimal view.
