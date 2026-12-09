-- Close direct-client write paths. All money/order state and activation changes are server-only.
revoke insert, update, delete on public.tests from anon, authenticated;
grant select, insert on public.tests to authenticated;
grant select on public.tests to anon;

drop policy if exists "Creators can update own drafts" on public.tests;
create policy "Creators may only update their own drafts"
on public.tests for update to authenticated
using (creator_id = (select auth.uid()) and status = 'draft')
with check (creator_id = (select auth.uid()) and status = 'draft');

revoke insert, update, delete on public.orders from anon, authenticated;
grant select on public.orders to authenticated;

revoke insert, update, delete on public.payments from anon, authenticated;
grant select on public.payments to authenticated;

revoke insert, update, delete on public.test_packages from anon, authenticated;
grant select on public.test_packages to authenticated;

revoke insert, update, delete on public.partnership_inquiries from anon, authenticated;
drop policy if exists "Users can submit partnership inquiries" on public.partnership_inquiries;
grant select on public.partnership_inquiries to authenticated;

revoke all on public.votes, public.affiliate_clicks, public.webhook_events from anon, authenticated;
drop policy if exists "Deny direct client access to votes" on public.votes;
drop policy if exists "Deny direct client access to affiliate clicks" on public.affiliate_clicks;
drop policy if exists "Deny direct client access to webhook events" on public.webhook_events;
create policy "Deny direct client access to votes"
on public.votes for all to anon, authenticated using (false) with check (false);
create policy "Deny direct client access to affiliate clicks"
on public.affiliate_clicks for all to anon, authenticated using (false) with check (false);
create policy "Deny direct client access to webhook events"
on public.webhook_events for all to anon, authenticated using (false) with check (false);

-- Service-role handlers bypass RLS and retain the grants needed for verified writes.
grant all on public.tests, public.orders, public.payments, public.test_packages,
  public.partnership_inquiries, public.votes, public.affiliate_clicks, public.webhook_events
to service_role;
