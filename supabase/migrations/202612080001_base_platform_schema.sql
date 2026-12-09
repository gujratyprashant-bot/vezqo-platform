-- VEZQO base platform schema for the fresh vezqo-platform Supabase project.
-- Additive initialization. No existing user data is deleted or modified.
create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text,
  avatar_url text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.user_roles (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  role text not null check (role in ('admin','moderator')),
  created_at timestamptz not null default now(),
  unique(user_id, role)
);

create table if not exists public.categories (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  slug text not null unique,
  active boolean not null default true,
  sort integer not null default 0,
  created_at timestamptz not null default now()
);

create table if not exists public.packages (
  id uuid primary key default gen_random_uuid(),
  code text not null unique,
  name text not null,
  responses integer not null check (responses > 0),
  price_paise bigint not null check (price_paise >= 0),
  currency text not null default 'INR' check (currency in ('INR','USD')),
  active boolean not null default true,
  sort integer not null default 0,
  created_at timestamptz not null default now()
);

create table if not exists public.tests (
  id uuid primary key default gen_random_uuid(),
  creator_id uuid not null references auth.users(id) on delete cascade,
  category_id uuid not null references public.categories(id),
  slug text not null unique,
  title text not null check (char_length(title) between 3 and 120),
  description text not null check (char_length(description) between 10 and 600),
  status text not null default 'draft' check (status in ('draft','active','completed','suspended')),
  image_url text,
  official_url text,
  affiliate_url text,
  affiliate_network text check (affiliate_network is null or affiliate_network in ('cuelinks','impact','partnerstack','other')),
  category_details jsonb not null default '{}'::jsonb,
  want_count bigint not null default 0 check (want_count >= 0),
  kill_count bigint not null default 0 check (kill_count >= 0),
  target_responses integer,
  package_id uuid references public.packages(id),
  order_id uuid,
  payment_id uuid,
  activated_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index if not exists tests_creator_created_idx on public.tests(creator_id,created_at desc);
create index if not exists tests_status_votes_idx on public.tests(status,want_count desc,kill_count desc);
create index if not exists tests_category_status_idx on public.tests(category_id,status);

create table if not exists public.orders (
  id uuid primary key default gen_random_uuid(),
  test_id uuid not null references public.tests(id) on delete restrict,
  creator_id uuid not null references auth.users(id) on delete restrict,
  package_id uuid not null references public.packages(id),
  amount_paise bigint not null check (amount_paise >= 0),
  currency text not null default 'INR' check (currency in ('INR','USD')),
  cashfree_order_id text not null unique,
  payment_provider text not null default 'cashfree' check (payment_provider in ('cashfree')),
  status text not null default 'created' check (status in ('created','paid','failed','cancelled','refunded')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index if not exists orders_creator_created_idx on public.orders(creator_id,created_at desc);

create table if not exists public.payments (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references public.orders(id) on delete restrict,
  cashfree_payment_id text not null unique,
  amount_paise bigint not null check (amount_paise >= 0),
  status text not null,
  method text,
  verified_via text not null default 'cashfree_webhook',
  created_at timestamptz not null default now()
);
create index if not exists payments_order_idx on public.payments(order_id);

alter table public.tests
  add constraint tests_order_id_fkey foreign key (order_id) references public.orders(id) on delete set null,
  add constraint tests_payment_id_fkey foreign key (payment_id) references public.payments(id) on delete set null;

create table if not exists public.test_packages (
  id uuid primary key default gen_random_uuid(),
  test_id uuid not null references public.tests(id) on delete cascade,
  package_id uuid not null references public.packages(id),
  order_id uuid not null unique references public.orders(id) on delete cascade,
  responses integer not null check (responses > 0),
  price_paise bigint not null check (price_paise >= 0),
  created_at timestamptz not null default now()
);

create table if not exists public.votes (
  id uuid primary key default gen_random_uuid(),
  test_id uuid not null references public.tests(id) on delete cascade,
  verdict text not null check (verdict in ('want','kill')),
  voter_hash text not null,
  ip_hash text not null,
  created_at timestamptz not null default now(),
  unique(test_id,voter_hash)
);
create index if not exists votes_ip_created_idx on public.votes(ip_hash,created_at desc);

create table if not exists public.affiliate_clicks (
  id uuid primary key default gen_random_uuid(),
  test_id uuid not null references public.tests(id) on delete cascade,
  destination text not null check (destination in ('official','affiliate')),
  created_at timestamptz not null default now()
);
create index if not exists affiliate_clicks_test_created_idx on public.affiliate_clicks(test_id,created_at desc);

create table if not exists public.partnership_inquiries (
  id uuid primary key default gen_random_uuid(),
  contact_name text not null,
  email text not null,
  company text not null,
  inquiry_type text not null check (inquiry_type in ('brand_campaign','sponsored_listing','advertising','research','affiliate_partnership','other')),
  budget_range text,
  message text not null,
  status text not null default 'new' check (status in ('new','reviewing','contacted','qualified','closed','rejected')),
  created_at timestamptz not null default now()
);
create index if not exists partnership_inquiries_created_idx on public.partnership_inquiries(created_at desc);

create table if not exists public.webhook_events (
  id uuid primary key default gen_random_uuid(),
  provider text not null,
  event_id text not null,
  event_type text not null,
  payload jsonb not null,
  status text not null default 'received' check (status in ('received','processed','failed')),
  processed_at timestamptz,
  error text,
  created_at timestamptz not null default now(),
  unique(provider,event_id)
);

create or replace function public.handle_new_user()
returns trigger language plpgsql security invoker set search_path = public, pg_temp as $$
begin
  insert into public.profiles(id,display_name)
  values (new.id, coalesce(new.raw_user_meta_data->>'display_name', new.raw_user_meta_data->>'full_name'))
  on conflict (id) do nothing;
  return new;
end;
$$;
drop trigger if exists on_auth_user_created_profile on auth.users;
create trigger on_auth_user_created_profile after insert on auth.users
for each row execute function public.handle_new_user();

create or replace function public.cast_vote(
  _slug text, _verdict text, _voter_hash text, _ip_hash text
) returns jsonb
language plpgsql
security invoker
set search_path = public, pg_temp
as $$
declare
  v_test public.tests%rowtype;
  v_inserted uuid;
  v_count bigint;
begin
  if _verdict not in ('want','kill') or coalesce(_voter_hash,'') = '' or coalesce(_ip_hash,'') = '' then
    return jsonb_build_object('ok',false,'error','invalid_vote');
  end if;

  select * into v_test from public.tests where slug = _slug;
  if not found then return jsonb_build_object('ok',false,'error','not_found'); end if;
  if v_test.status <> 'active' then return jsonb_build_object('ok',false,'error','not_active'); end if;

  select count(*) into v_count from public.votes
    where ip_hash = _ip_hash and created_at > now() - interval '1 hour';
  if v_count >= 60 then return jsonb_build_object('ok',false,'error','rate_limited'); end if;

  insert into public.votes(test_id,verdict,voter_hash,ip_hash)
  values (v_test.id,_verdict,_voter_hash,_ip_hash)
  on conflict (test_id,voter_hash) do nothing
  returning id into v_inserted;

  if v_inserted is null then
    return jsonb_build_object('ok',false,'error','already_voted');
  end if;

  if _verdict = 'want' then
    update public.tests set want_count = want_count + 1, updated_at = now() where id = v_test.id;
  else
    update public.tests set kill_count = kill_count + 1, updated_at = now() where id = v_test.id;
  end if;
  return jsonb_build_object('ok',true);
end;
$$;

revoke all on function public.cast_vote(text,text,text,text) from public, anon, authenticated;
grant execute on function public.cast_vote(text,text,text,text) to service_role;

insert into public.categories(name,slug,active,sort) values
  ('Ideas','ideas',true,1),
  ('Products','products',true,2),
  ('Apps','apps',true,3),
  ('Websites','websites',true,4),
  ('Services','services',true,5)
on conflict (slug) do update set name=excluded.name,active=true,sort=excluded.sort;

insert into public.packages(code,name,responses,price_paise,currency,active,sort) values
  ('quick','Quick',100,19900,'INR',true,1),
  ('viral','Viral',500,49900,'INR',true,2),
  ('brand','Brand',2000,99900,'INR',true,3),
  ('pro_report','Pro Report',5000,299900,'INR',true,4)
on conflict (code) do update set name=excluded.name,responses=excluded.responses,
  price_paise=excluded.price_paise,currency=excluded.currency,active=true,sort=excluded.sort;

-- Explicit Data API grants are required on newer Supabase projects; RLS remains the row-level guard.
grant select on public.categories, public.packages to anon, authenticated;
grant select, insert, update, delete on public.profiles to authenticated;
grant select on public.user_roles to authenticated;
grant select, insert, update on public.tests to authenticated;
grant select on public.tests to anon;
grant select, insert, update on public.orders to authenticated;
grant select on public.payments to authenticated;
grant select on public.test_packages to authenticated;
grant select on public.affiliate_clicks to authenticated;
grant insert on public.partnership_inquiries to anon, authenticated;
grant select on public.partnership_inquiries to authenticated;
grant select, insert, update on public.votes to service_role;
grant select, insert on public.affiliate_clicks to service_role;
grant select, insert, update on public.webhook_events to service_role;
grant all on public.profiles,public.user_roles,public.categories,public.packages,public.tests,
  public.orders,public.payments,public.test_packages,public.votes,public.affiliate_clicks,
  public.partnership_inquiries,public.webhook_events to service_role;

alter table public.profiles enable row level security;
alter table public.user_roles enable row level security;
alter table public.categories enable row level security;
alter table public.packages enable row level security;
alter table public.tests enable row level security;
alter table public.orders enable row level security;
alter table public.payments enable row level security;
alter table public.test_packages enable row level security;
alter table public.votes enable row level security;
alter table public.affiliate_clicks enable row level security;
alter table public.partnership_inquiries enable row level security;
alter table public.webhook_events enable row level security;

create policy "Profiles are readable by owner" on public.profiles for select to authenticated using (id=(select auth.uid()));
create policy "Profiles can be created by owner" on public.profiles for insert to authenticated with check (id=(select auth.uid()));
create policy "Profiles can be updated by owner" on public.profiles for update to authenticated using (id=(select auth.uid())) with check (id=(select auth.uid()));
create policy "Users can view their own role rows" on public.user_roles for select to authenticated using (user_id=(select auth.uid()));
create policy "Categories are public" on public.categories for select to anon,authenticated using (active=true);
create policy "Packages are public" on public.packages for select to anon,authenticated using (active=true);
create policy "Owners can view their tests" on public.tests for select to authenticated using (creator_id=(select auth.uid()));
create policy "Public can view active tests" on public.tests for select to anon,authenticated using (status='active');
create policy "Creators can create own drafts" on public.tests for insert to authenticated with check (creator_id=(select auth.uid()) and status='draft');
create policy "Creators can update own drafts" on public.tests for update to authenticated using (creator_id=(select auth.uid()) and status='draft') with check (creator_id=(select auth.uid()) and status in ('draft','active'));
create policy "Creators can view their orders" on public.orders for select to authenticated using (creator_id=(select auth.uid()));
create policy "Creators can create their orders" on public.orders for insert to authenticated with check (creator_id=(select auth.uid()));
create policy "Creators can update their orders" on public.orders for update to authenticated using (creator_id=(select auth.uid())) with check (creator_id=(select auth.uid()));
create policy "Creators can view payments for their orders" on public.payments for select to authenticated using (exists(select 1 from public.orders o where o.id=order_id and o.creator_id=(select auth.uid())));
create policy "Creators can view their test packages" on public.test_packages for select to authenticated using (exists(select 1 from public.tests t where t.id=test_id and t.creator_id=(select auth.uid())));
create policy "Users can submit partnership inquiries" on public.partnership_inquiries for insert to anon,authenticated with check (true);
create policy "Admins can view partnership inquiries" on public.partnership_inquiries for select to authenticated using (exists(select 1 from public.user_roles r where r.user_id=(select auth.uid()) and r.role='admin'));

