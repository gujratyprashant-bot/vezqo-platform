-- Security and query-plan hardening for the initialized VEZQO schema.
revoke all on function public.rls_auto_enable() from public, anon, authenticated;

drop policy if exists "Owners can view their tests" on public.tests;
drop policy if exists "Public can view active tests" on public.tests;
create policy "Authenticated users can view active tests or their own tests"
on public.tests for select to authenticated
using (creator_id = (select auth.uid()) or status = 'active');
create policy "Anonymous users can view active tests"
on public.tests for select to anon
using (status = 'active');

create index if not exists advertiser_campaigns_advertiser_id_idx on public.advertiser_campaigns(advertiser_id);
create index if not exists affiliate_conversions_click_id_idx on public.affiliate_conversions(click_id);
create index if not exists business_campaigns_owner_id_idx on public.business_campaigns(owner_id);
create index if not exists creator_entitlements_source_order_id_idx on public.creator_entitlements(source_order_id);
create index if not exists creator_entitlements_test_id_idx on public.creator_entitlements(test_id);
create index if not exists featured_placements_creator_id_idx on public.featured_placements(creator_id);
create index if not exists featured_placements_test_id_idx on public.featured_placements(test_id);
create index if not exists orders_package_id_idx on public.orders(package_id);
create index if not exists orders_test_id_idx on public.orders(test_id);
create index if not exists response_quota_ledger_creator_id_idx on public.response_quota_ledger(creator_id);
create index if not exists response_quota_ledger_entitlement_id_idx on public.response_quota_ledger(entitlement_id);
create index if not exists test_packages_package_id_idx on public.test_packages(package_id);
create index if not exists test_packages_test_id_idx on public.test_packages(test_id);
create index if not exists tests_order_id_idx on public.tests(order_id);
create index if not exists tests_package_id_idx on public.tests(package_id);
create index if not exists tests_payment_id_idx on public.tests(payment_id);
